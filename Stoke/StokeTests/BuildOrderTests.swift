import UIKit
import XCTest
@testable import Stoke

/// Players choose what goes up next. A choice changes what's built, never how much, and never what already stands.
@MainActor
final class BuildOrderTests: XCTestCase {
    private let founders: [HarborFounder?] = [nil] + HarborFounder.allCases
    private var weeks: [HarborWeek] { (1...60).map { HarborWeek(points: 165, met: $0 % 5 != 0, key: $0, target: 150) } }

    private func island(_ count: Int, now: Double = 0, order: HarborBuildOrder) -> HarborState {
        HarborState.compute(closedWeeks: Array(weeks.prefix(count)), currentWeekPoints: now, currentWeekMet: false, currentWeekKey: count + 1,
                            founder: order.founder, playerID: "p", currentWeekTarget: 150, order: order)
    }

    /// Someone who changes their mind at every single build.
    private func random(_ seed: String, founder: HarborFounder?, builds: Int) -> HarborBuildOrder {
        var rng = HarborRandom(seed: seed), order = HarborBuildOrder(founder: founder)
        for index in 0..<builds {
            let places = order.placeOptions(at: index)
            if !places.isEmpty { order = order.choosing(places[rng.pick(below: places.count)], at: index) }
            let options = order.options(at: index)
            order = order.choosing(options[rng.pick(below: options.count)].code, at: index)
        }
        return order
    }

    func testWithoutChoicesTheOrderIsTheUsualOne() {
        for founder in founders {
            let order = HarborBuildOrder(founder: founder)
            for index in 0..<300 {
                XCTAssertEqual(order.project(at: index), HarborState.project(at: index, founder: founder))
                XCTAssertEqual(order.options(at: index).first?.project, order.project(at: index), "The usual build is offered first.")
                XCTAssertEqual(order.code(at: index), order.options(at: index).first?.code)
            }
        }
    }

    func testChoosingNeverEarnsOrLosesAPlank() {
        for founder in founders { for seed in 0..<6 {
            let picked = random("planks\(seed)", founder: founder, builds: 90), usual = HarborBuildOrder(founder: founder)
            for count in stride(from: 1, through: 60, by: 7) {
                let a = island(count, now: 70, order: picked), b = island(count, now: 70, order: usual)
                XCTAssertEqual(a.planksLaid, b.planksLaid)
                XCTAssertEqual(a.completedProjects.count, b.completedProjects.count)
                XCTAssertEqual(a.currentProject.planks, b.currentProject.planks)
                XCTAssertEqual(a.currentPlanks, b.currentPlanks)
                XCTAssertEqual(a.fortress, b.fortress)
                XCTAssertEqual(a.landmarks, b.landmarks)
            }
        } }
    }

    func testEveryPlaceStillGetsEverythingOnceAndNamesNeverRepeat() {
        for founder in founders { for seed in 0..<8 {
            let count = HarborState.repairCount + 13 * HarborChapter.buildsEach
            let order = random("all\(seed)", founder: founder, builds: count), usual = HarborBuildOrder(founder: founder)
            let builds = (0..<count).map(order.project(at:))
            XCTAssertEqual(Set(builds.map(\.name)).count, count)
            XCTAssertEqual(Set(builds.prefix(HarborState.repairCount).map(\.name)), Set((0..<HarborState.repairCount).map { usual.project(at: $0).name }))
            XCTAssertEqual(builds[0].kind, .pier)
            for place in 0..<13 {
                let here = builds.dropFirst(HarborState.repairCount + place * HarborChapter.buildsEach).prefix(HarborChapter.buildsEach)
                XCTAssertEqual(Set(here.compactMap(\.feature)), Set(order.chapter(place: place).features))
                XCTAssertEqual([here.filter(\.isHome).count, here.filter(\.isBoat).count, here.filter { $0.kind == .homeUpgrade }.count], [3, 3, 2])
            }
            XCTAssertEqual(Set((0..<12).map { order.chapter(place: $0).index }).count, 12, "Each place once before any comes round again.")
            for build in builds {
                guard let home = build.upgrades else { continue }
                XCTAssertLessThan(home, build.index, "Only a house that stands can be upgraded.")
                XCTAssertTrue(builds[home].isHome)
            }
        } }
    }

    func testChangingTheNextBuildLeavesEverythingStandingWhereItIs() {
        for founder in founders { for count in [0, 1, 2, 4, 9, 16, 24, 40, 60] {
            let state = island(count, now: 45, order: random("still", founder: founder, builds: 14))
            func standing(_ state: HarborState) -> [String: HarborLayout.Placement] {
                Dictionary(uniqueKeysWithValues: HarborLayout.make(state).placements.filter { $0.id.hasPrefix("project-") || $0.id.hasPrefix("landmark-") || $0.id.hasPrefix("wonder-") }.map { ($0.id, $0) })
            }
            let before = standing(state)
            for option in state.buildOptions {
                let after = island(count, now: 45, order: state.order.choosing(option.code, at: state.currentProject.index))
                XCTAssertEqual(after.completedProjects, state.completedProjects)
                XCTAssertEqual(after.villagers, state.villagers)
                XCTAssertEqual(after.fish, state.fish)
                XCTAssertEqual(after.currentProject, option.project, "What's shown is what's built.")
                XCTAssertEqual(standing(after), before)
            }
        } }
    }

    func testBuildingsNeverShareAPlotOrMoveWhateverTheOrder() {
        for founder in founders { for seed in 0..<4 {
            let order = random("plots\(seed)", founder: founder, builds: 120)
            var spots: [String: SIMD3<Float>] = [:]
            for count in 0...60 {
                let layout = HarborLayout.make(island(count, now: 60, order: order))
                let onLand = layout.placements.filter { p in ["project-", "ruin-", "scaffold-", "landmark-", "wonder-", "fortress"].contains { p.id.hasPrefix($0) } }
                var used = Set<SIMD2<Float>>()
                for p in onLand {
                    if case .scaffold(.homeUpgrade, _) = p.item { continue }
                    if case .ruin(let kind) = p.item, HarborPicture.boats.contains(kind) { continue }
                    XCTAssertTrue(used.insert([p.position.x, p.position.z]).inserted, "\(p.id) shares a plot, week \(count)")
                    guard p.id.hasPrefix("project-"), p.item != .project(.pier) else { continue }
                    if let was = spots[p.id] { XCTAssertEqual(SIMD2(was.x, was.z), SIMD2(p.position.x, p.position.z), "\(p.id) moved") }
                    spots[p.id] = p.position
                }
            }
        } }
    }

    func testEveryRepairRisesWhereItsRuinLay() {
        for founder in founders { for seed in 0..<10 {
            let order = random("ruins\(seed)", founder: founder, builds: 11)
            let ruins = Dictionary(uniqueKeysWithValues: HarborLayout.make(island(0, order: order)).placements.filter { $0.id.hasPrefix("ruin-") }.map { ($0.id, $0.position) })
            let done = HarborLayout.make(island(10, order: order))
            for index in 1..<11 where !order.project(at: index).isBoat {
                let built = done.placements.first { $0.id == "project-\(index)" }
                let ruin = ruins["ruin-\(order.repair(at: index))"]
                XCTAssertEqual(built.map { SIMD2($0.position.x, $0.position.z) }, ruin.map { SIMD2($0.x, $0.z) }, order.project(at: index).name)
            }
        } }
    }

    func testAChosenPlaceBringsItsOwnGroundAndRoofs() {
        let index = HarborState.repairCount
        let usual = HarborBuildOrder(founder: .fisher), hill = usual.placeOptions(at: index)[2]
        XCTAssertEqual(usual.placeOptions(at: index).count, 3)
        XCTAssertTrue(usual.placeOptions(at: index + 1).isEmpty, "Settled once something stands there.")
        let order = usual.choosing(hill, at: index)
        XCTAssertEqual(order.project(at: index).feature, hill.features[0])
        XCTAssertEqual(order.placeOptions(at: index + 12).first?.index, 0, "The place passed over is still to come.")
        let layout = HarborLayout.make(island(30, order: order))
        XCTAssertEqual(layout.places.first, hill.index)
        XCTAssertTrue(layout.placements.contains { if case .home(_, hill.roof) = $0.item { true } else { false } })
    }

    func testChoicesThatMakeNoSenseAreSkipped() {
        for founder in founders {
            let junk = HarborBuildOrder(founder: founder, builds: [0: 9, 3: 99, 11: -4, 12: 77, 500: 3, 700: 1234], places: [0: 40, 1: -1, 9: 9])
            for index in 0..<720 { XCTAssertFalse(junk.project(at: index).name.isEmpty) }
            XCTAssertEqual(junk.project(at: 0).kind, .pier, "Everything starts at the water.")
        }
    }

    func testEverythingYouCanChooseHasAPictureAndAReason() {
        for picture in HarborPicture.all { XCTAssertNotNil(UIImage(named: picture.name), picture.name) }
        for founder in founders {
            let order = random("pictures", founder: founder, builds: 160), state = island(20, order: order)
            for index in 0..<160 { for option in order.options(at: index) {
                XCTAssertTrue(HarborPicture.all.contains(order.picture(of: option.project)), option.project.name)
                XCTAssertFalse(state.benefit(of: option.project).isEmpty)
            } }
        }
    }

    func testAChoiceIsKeptAcrossLaunchesAndForgottenWithEverythingElse() async throws {
        let world = World(start: Cal.date(2026, 1, 7), weeklyTarget: 90)
        defer { world.tearDown() }
        world.store.chooseFounder(.builder)
        world.health.addWorkout(start: Cal.date(2026, 1, 7, hour: 7), minutes: 15, bpm: Effort.tempo)
        world.clock.now = Cal.date(2026, 1, 7, hour: 9)
        await world.openApp()
        let options = world.store.harbor.buildOptions
        let pick = try XCTUnwrap(options.last)
        XCTAssertGreaterThan(options.count, 1)
        XCTAssertFalse(world.store.hasPickedBuild)
        world.store.build(pick)
        XCTAssertEqual(world.store.harbor.currentProject, pick.project)
        XCTAssertTrue(world.store.hasPickedBuild)
        XCTAssertTrue(world.store.milestones().contains { $0.name == pick.project.name }, "The Watch counts down to it too.")

        world.relaunch()
        await world.openApp()
        XCTAssertEqual(world.store.harbor.currentProject, pick.project)

        world.store.build(HarborBuildOrder.Option(code: 0, project: HarborState.project(at: 0, founder: .builder)))
        XCTAssertEqual(world.store.harbor.currentProject, pick.project, "What's finished can't be chosen again.")

        world.store.deleteAllLocalData(modelContext: world.context)
        XCTAssertEqual(world.store.buildOrder, HarborBuildOrder())
    }
}
