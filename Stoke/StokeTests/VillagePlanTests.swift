import RealityKit
import simd
import XCTest
@testable import Stoke

/// The street plan: one island, square rings, a plot for everything, and nothing that moves once it's up.
@MainActor
final class VillagePlanTests: XCTestCase {
    private func week(_ n: Int, points: Double = 160) -> HarborWeek { HarborWeek(points: points, met: true, key: 20_260_100 + n, target: 130) }

    private func layout(weeks: Int, current: Double = 40, founder: HarborFounder? = .fisher) -> HarborLayout {
        HarborLayout.make(HarborState.compute(closedWeeks: (0..<weeks).map { week($0) }, currentWeekPoints: current, currentWeekMet: false, founder: founder, playerID: "p"))
    }

    // MARK: The plan

    func testPlotsNeverOverlapOrTouchAWallAStreetOrTheFortress() {
        let plots = HarborPlan.plots
        for (i, a) in plots.enumerated() {
            let half = HarborPlan.half(a), out = max(abs(a.spot.x), abs(a.spot.y))
            for b in plots[(i + 1)...] where abs(a.ring - b.ring) <= 1 {
                let gap = simd_abs(a.spot - b.spot), need = half + HarborPlan.half(b)
                XCTAssertTrue(gap.x > need - 0.001 || gap.y > need - 0.001, "\(a) and \(b) overlap")
            }
            XCTAssertLessThan(out + half, HarborPlan.wall(ring: a.ring), "\(a) is through its own wall")
            XCTAssertGreaterThan(out - half, a.ring == 1 ? HarborPlan.plazaHalf : HarborPlan.wall(ring: a.ring - 1), "\(a) is through the wall inside it")
            XCTAssertGreaterThanOrEqual(min(max(abs(a.spot.x), 0), max(abs(a.spot.y), 0)) - half, HarborPlan.avenueHalf - 0.001, "\(a) blocks an avenue")
        }
    }

    func testEveryRingThatIsOpenHasLandUnderAllOfIt() {
        for stage in 0...HarborLand.stages {
            for plot in HarborPlan.plots where plot.ring <= HarborPlan.openRings(stage: stage) {
                let half = HarborPlan.half(plot)
                for x in [-half, half] { for z in [-half, half] {
                    XCTAssertEqual(HarborLand.ground(plot.spot.x + x, plot.spot.y + z, stage: stage), HarborLand.grassHeight, "\(plot) hangs off the grass at stage \(stage)")
                } }
            }
            for ring in 1...HarborPlan.walls(stage: stage) {
                let w = HarborPlan.wall(ring: ring)
                for p: SIMD2<Float> in [[w, w], [-w, w], [w, -w], [-w, -w], [w, 0.5], [0.5, -w]] {
                    XCTAssertEqual(HarborLand.ground(p.x, p.y, stage: stage), HarborLand.grassHeight, "Wall \(ring) runs into the sea at stage \(stage)")
                }
            }
        }
    }

    func testTheIslandOnlyGrowsAndTheBoatsAlwaysHaveWater() {
        for stage in 0...HarborLand.stages {
            if stage > 0 {
                XCTAssertGreaterThan(HarborLand.half(stage: stage), HarborLand.half(stage: stage - 1))
                XCTAssertGreaterThanOrEqual(HarborPlan.openRings(stage: stage), HarborPlan.openRings(stage: stage - 1))
                XCTAssertGreaterThanOrEqual(HarborPlan.walls(stage: stage), HarborPlan.walls(stage: stage - 1))
            }
            for index in 0..<8 {
                let p = HarborLayout.mooring(index, stage: stage)
                XCTAssertEqual(HarborLayout.groundHeight(x: p.x, z: p.z, stage: stage), 0, "Mooring \(index) is on dry land at stage \(stage)")
            }
            for branch in HarborBranch.allCases {
                let c = HarborLand.isletCenter(branch, stage: stage)
                XCTAssertNil(HarborLand.ground(c.x, c.y, stage: stage), "\(branch) is part of the main island at stage \(stage)")
            }
        }
    }

    // MARK: Filling it

    func testNothingStandingEverMovesSideways() {
        for founder in HarborFounder.allCases {
            var before: [String: SIMD2<Float>] = [:]
            for weeks in stride(from: 0, through: 60, by: 1) {
                for current in [10.0, 80] {
                    let now = layout(weeks: weeks, current: current, founder: founder)
                    var spots: [String: SIMD2<Float>] = [:]
                    for p in now.placements where ["project-", "landmark-", "wonder-", "keepsake-", "fortress"].contains(where: p.id.hasPrefix) {
                        // The pier follows the shore out.
                        if case .project(.pier) = p.item { continue }
                        spots[p.id] = [p.position.x, p.position.z]
                    }
                    for (id, spot) in before {
                        XCTAssertNotNil(spots[id], "\(id) disappeared in week \(weeks)")
                        if let new = spots[id] { XCTAssertLessThan(simd_distance(new, spot), 0.001, "\(id) moved in week \(weeks)") }
                    }
                    before = spots
                }
            }
        }
    }

    func testEverythingIsOnItsOwnSpotAndOnLandForThreeYears() {
        for founder in HarborFounder.allCases {
            for weeks in [0, 1, 2, 4, 8, 11, 20, 40, 80, 156] {
                let now = layout(weeks: weeks, founder: founder)
                XCTAssertEqual(Set(now.placements.map(\.id)).count, now.placements.count, "Ids repeat in week \(weeks)")
                var taken: [SIMD2<Float>: String] = [:]
                for p in now.placements {
                    switch p.item {
                    case .project, .home, .feature, .landmark, .wonder, .scaffold, .ruin, .ruinedLandmark, .plot, .fortress, .keepsake:
                        if p.id.contains("boat") { continue }
                        let spot = SIMD2(p.position.x, p.position.z)
                        if case .project(let kind) = p.item, kind == .pier { continue }
                        if case .scaffold(let kind, _) = p.item, [.pier, .rowboat, .fishingBoat, .sailboat, .homeUpgrade].contains(kind) { continue }
                        if case .ruin(let kind) = p.item, [.pier, .rowboat, .fishingBoat, .sailboat].contains(kind) { continue }
                        XCTAssertGreaterThan(p.position.y, 0.05, "\(p.id) is in the sea in week \(weeks)")
                        XCTAssertNil(taken[spot], "\(p.id) is on top of \(taken[spot] ?? "") in week \(weeks)")
                        taken[spot] = p.id
                    default: break
                    }
                }
            }
        }
    }

    func testPeopleOnlyWalkWhereThereIsStreetOrBeach() {
        for weeks in [0, 3, 11, 40] {
            let now = layout(weeks: weeks)
            for p in now.walkSpots { XCTAssertTrue(HarborPlan.isStreet([p.x, p.z], stage: now.landStage), "\(p) in week \(weeks)") }
            for worker in now.workers where worker.stops.count == 2 {
                let a = SIMD2(worker.stops[0].x, worker.stops[0].z), b = SIMD2(worker.stops[1].x, worker.stops[1].z)
                for k in 0...20 { XCTAssertTrue(HarborPlan.isStreet(a + (b - a) * Float(k) / 20, stage: now.landStage), "A hauler walks through something in week \(weeks)") }
            }
        }
    }

    // MARK: Houses

    /// Every house is scaled to fill its plot, so an upgrade that only got wider would come out smaller.
    func testABetterHouseIsAlwaysBiggerOnItsPlotAndNeverOutgrowsTheCitadel() {
        let citadel = HarborModels.fortress(level: 5, site: .init(seed: "fortress")).visualBounds(relativeTo: nil).max.y * HarborLayout.fortressScale
        for founder in HarborFounder.allCases {
            for seed in ["a", "b", "c", "d", "e"] {
                let heights = (1...HarborState.maxHomeLevel).map { level -> Float in
                    let box = HarborModels.home(level: level, founder: founder, site: .init(seed: seed)).visualBounds(relativeTo: nil)
                    let width = HarborSceneView.Coordinator.width(.home(level: level, roof: nil)) ?? 0
                    return box.max.y * min(max(width / max(box.extents.x, box.extents.z), 0.6), 1.5)
                }
                for (a, b) in zip(heights, heights.dropFirst()) { XCTAssertGreaterThan(b, a * 1.12, "\(founder) \(seed): \(heights)") }
                XCTAssertLessThan(heights.last!, citadel, "\(founder) \(seed)")
            }
        }
    }

    // MARK: Watching it move

    /// Puts the player back on the plan from before streets, as an update would find them.
    private func putOnOldPlan(_ world: World) {
        world.defaults.removeObject(forKey: "harbor.villagePlan")
        world.relaunch()
    }

    func testAVillageFromBeforeTheStreetsMovesOnceAndNeverAgain() async {
        let world = World(start: Cal.date(2026, 1, 7))
        defer { world.tearDown() }
        for _ in 0..<3 { await world.playWeek([.tempo(40), nil, .easy(30), nil, .tempo(40), nil, nil]) }
        await world.openApp()
        XCTAssertFalse(world.store.villageMovePending, "New players start on the streets.")
        let built = world.store.harbor

        putOnOldPlan(world)
        await world.openApp()
        XCTAssertTrue(world.store.villageMovePending)
        XCTAssertEqual(world.store.harbor, built, "Moving changes where things stand, not what's been earned.")

        world.relaunch()
        await world.openApp()
        XCTAssertTrue(world.store.villageMovePending, "Closing the app before watching doesn't lose it.")

        world.store.markVillageMoved()
        XCTAssertFalse(world.store.villageMovePending)
        world.relaunch()
        await world.openApp()
        XCTAssertFalse(world.store.villageMovePending)
    }

    func testSomeoneWithNothingBuiltIsNeverToldTheirVillageMoved() async {
        let world = World(start: Cal.date(2026, 1, 7))
        defer { world.tearDown() }
        await world.openApp()
        putOnOldPlan(world)
        await world.openApp()
        XCTAssertFalse(world.store.villageMovePending)
        for _ in 0..<2 { await world.playWeek([.tempo(40), nil, .easy(30), nil, .tempo(40), nil, nil]) }
        await world.openApp()
        XCTAssertFalse(world.store.harbor.completedProjects.isEmpty)
        XCTAssertFalse(world.store.villageMovePending)
    }
}
