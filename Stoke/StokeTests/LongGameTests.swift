import RealityKit
import XCTest
@testable import Stoke

/// The island has to stay worth coming back to for a year and more: new places, wonders, animals and seasons.
@MainActor
final class LongGameTests: XCTestCase {
    private func island(weeks: Int, points: Double = 165, founder: HarborFounder? = .fisher, raft: Bool = true) -> HarborState {
        HarborState.compute(
            closedWeeks: (0..<weeks).map { HarborWeek(points: points, met: true, key: 20270000 + $0, target: 134) },
            currentWeekPoints: 0, currentWeekMet: false, currentWeekKey: 20270000 + weeks,
            founder: founder, playerID: "p", shipwreck: raft, currentWeekTarget: 134
        )
    }

    /// The whole point: at an ordinary pace, no month of the first year goes by without a building never seen before.
    func testEveryMonthOfAYearBringsSomethingNew() {
        var seen = Set<HarborFeature>(), wonders = Set<HarborWonder>()
        for month in 1...13 {
            let state = island(weeks: month * 4)
            let features = Set(state.completedProjects.compactMap(\.feature)), finished = Set(state.landmarks.filter { $0.part == HarborWonder.parts }.compactMap(\.wonder))
            if month > 1 { XCTAssertGreaterThan(features.count, seen.count, "Nothing new was built in month \(month)") }
            if month > 3 { XCTAssertGreaterThan(finished.count, wonders.count, "No wonder was finished in month \(month)") }
            seen = features
            wonders = finished
        }
        XCTAssertGreaterThanOrEqual(HarborFeature.allCases.count - seen.count, 1, "A year in, there's still something to come")
    }

    func testEveryPlaceHasItsOwnBuildings() {
        let features = HarborChapter.all.flatMap(\.features)
        XCTAssertEqual(Set(features).count, HarborFeature.allCases.count)
        XCTAssertEqual(features.count, HarborFeature.allCases.count)
        XCTAssertEqual(HarborChapter.order.count, HarborChapter.buildsEach)
        XCTAssertEqual(Set(HarborChapter.all.map(\.name)).count, HarborChapter.all.count)
        XCTAssertEqual(Set(HarborChapter.boatNames).count, HarborChapter.boatNames.count)
    }

    func testBuildNamesNeverRepeat() {
        for founder in [nil, HarborFounder.fisher, .builder, .ranger] {
            let names = (0..<400).map { HarborState.project(at: $0, founder: founder).name }
            XCTAssertEqual(Set(names).count, names.count)
        }
    }

    /// Costs only ever rise. An update that changes them keeps whatever the island already showed.
    func testCostsAddUpAndNeverFall() {
        var total = 0
        for index in 0..<600 {
            XCTAssertEqual(HarborState.projectsCompleted(planks: total), index)
            if total > 0 { XCTAssertEqual(HarborState.projectsCompleted(planks: total - 1), index - 1) }
            let cost = HarborState.plankCost(at: index)
            if index > HarborState.repairCount { XCTAssertGreaterThanOrEqual(cost, HarborState.plankCost(at: index - 1)) }
            total += cost
        }
    }

    func testAWonderGrowsInOnePlace() {
        for raft in [true, false] {
            var spots: [String: SIMD3<Float>] = [:]
            for weeks in 10...26 {
                let state = island(weeks: weeks, raft: raft)
                let wonders = HarborLayout.make(state).placements.filter { if case .wonder = $0.item { true } else { false } }
                let goals = state.landmarks.filter { $0.wonder != nil }.count
                XCTAssertEqual(wonders.count, (goals + HarborWonder.parts - 1) / HarborWonder.parts)
                for wonder in wonders {
                    if let before = spots[wonder.id] { XCTAssertEqual(before.x, wonder.position.x); XCTAssertEqual(before.z, wonder.position.z) }
                    spots[wonder.id] = wonder.position
                }
                if let last = state.landmarks.last, last.wonder != nil {
                    XCTAssertTrue(wonders.contains { $0.id == HarborLayout.placementID(for: last) }, "The reveal has something to fly to")
                }
            }
        }
    }

    func testEveryModelDraws() {
        func triangles(_ entity: Entity) -> Int {
            let own = (entity as? ModelEntity)?.model?.mesh.contents.models.reduce(0) { $0 + $1.parts.reduce(0) { $0 + $1.positions.count } } ?? 0
            return own + entity.children.reduce(0) { $0 + triangles($1) }
        }
        let site = HarborModels.Site(seed: "test", ground: { _ in 0 })
        for feature in HarborFeature.allCases {
            let count = triangles(HarborModels.feature(feature, site: site))
            XCTAssertGreaterThan(count, 100, "\(feature)")
            XCTAssertLessThan(count, 30_000, "\(feature) is too heavy to have around")
        }
        for wonder in HarborWonder.allCases {
            var last = 0
            for part in 1...HarborWonder.parts {
                let size = HarborModels.wonder(wonder, part: part, site: site).visualBounds(relativeTo: nil).extents
                XCTAssertLessThan(max(size.x, size.z), 1.25, "\(wonder) \(part) would run into its neighbors")
                let count = triangles(HarborModels.wonder(wonder, part: part, site: site))
                XCTAssertGreaterThan(count, last / 2)
                last = count
            }
            XCTAssertLessThan(last, 40_000, "\(wonder)")
        }
    }

    // MARK: Animals

    func testNobodyArrivesTwiceUntilEveryoneHas() {
        for player in ["a", "b", ""] {
            let all = (0..<HarborAnimal.total).map { HarborAnimal.arrival($0, playerID: player) }
            XCTAssertEqual(Set(all.map(\.name)).count, HarborAnimal.total)
            for animal in all { XCTAssertNotNil(UIImage(named: animal.picture), animal.name) }
        }
        XCTAssertNotEqual((0..<24).map { HarborAnimal.arrival($0, playerID: "a").name }, (0..<24).map { HarborAnimal.arrival($0, playerID: "b").name })
    }

    func testAnimalsStandOnLandClearOfOneAnother() {
        XCTAssertGreaterThanOrEqual(HarborLayout.animalSpots.count, 10)
        for spot in HarborLayout.animalSpots + [HarborLayout.visitorSpot] { XCTAssertGreaterThan(HarborLayout.groundHeight(x: spot.x, z: spot.y), 0.02) }
        var state = island(weeks: 5)
        state.animals = (0..<40).map { HarborAnimal.arrival($0, playerID: "p") }
        state.visitor = HarborAnimal.arrival(40, playerID: "p")
        let shown = HarborLayout.make(state).placements.filter { if case .animal = $0.item { true } else { false } }
        XCTAssertEqual(shown.count, HarborLayout.animalSpots.count + 1)
        XCTAssertEqual(Set(shown.map(\.id)).count, shown.count)
    }

    func testAnActiveDayMovesOneInAndRestDaysCostNothing() async throws {
        let calendar = Calendar.current
        let start = calendar.date(from: DateComponents(year: 2027, month: 1, day: 3))!
        let suite = "long-game-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(true, forKey: "onboardingComplete")
        defaults.set(30, forKey: "age")
        defaults.set(start, forKey: "onboardingDate")
        let monday = calendar.date(byAdding: .day, value: 1, to: start)!
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(suite)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let container = StokePersistence.makeContainer(storeURL: folder.appendingPathComponent("t.store"), backupsRoot: folder)
        var now = calendar.date(byAdding: .hour, value: 7, to: monday)!
        let end = calendar.date(byAdding: .day, value: 5, to: monday)!
        let source = DemoHealthSource(sessions: [(calendar.date(byAdding: .hour, value: 8, to: monday)!, 140, 30)], now: end)
        let store = ProgramStore(defaults: defaults, health: source, clock: { now }, sendsPaceNudges: false)

        await store.refresh(modelContext: container.mainContext)
        let first = try XCTUnwrap(store.harbor.visitor)
        XCTAssertEqual(store.harbor.animals.count, 0)

        now = calendar.date(byAdding: .hour, value: 9, to: monday)!
        await store.refresh(modelContext: container.mainContext)
        XCTAssertEqual(store.harbor.animals, [first])
        XCTAssertNil(store.harbor.visitor)

        // Three days off: the next one turned up on Tuesday and is still there on Thursday.
        now = calendar.date(byAdding: .day, value: 1, to: now)!
        await store.refresh(modelContext: container.mainContext)
        let next = try XCTUnwrap(store.harbor.visitor)
        now = calendar.date(byAdding: .day, value: 2, to: now)!
        await store.refresh(modelContext: container.mainContext)
        XCTAssertEqual(store.harbor.visitor, next)
        XCTAssertEqual(store.harbor.animals, [first])

        // A fresh launch knows them before Health answers.
        XCTAssertEqual(ProgramStore(defaults: defaults, health: source, clock: { now }, sendsPaceNudges: false).harbor.animals, [first])
    }

    // MARK: Seasons

    func testSeasonsFollowTheDateAndTheHemisphere() {
        func day(_ month: Int) -> Date { Calendar.current.date(from: DateComponents(year: 2027, month: month, day: 15))! }
        XCTAssertEqual([1, 4, 7, 10, 12].map { IslandSeason.on(day($0), region: "US") }, [.winter, .spring, .summer, .autumn, .winter])
        XCTAssertEqual([1, 4, 7, 10, 12].map { IslandSeason.on(day($0), region: "AU") }, [.summer, .autumn, .winter, .spring, .summer])
    }
}
