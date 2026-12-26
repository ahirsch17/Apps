import XCTest
@testable import Stoke

/// The harbor loop end to end: effort lays planks right away, finished builds stack up, a goal week raises
/// a landmark, and a missed week brings sharks that cost fish until the next goal week.
@MainActor
final class RetentionLoopTests: XCTestCase {
    var world: World!

    override func setUp() async throws {
        world = World(start: Cal.date(2026, 1, 7), weeklyTarget: 100, onboard: true)
    }

    override func tearDown() async throws {
        world.tearDown()
        world = nil
    }

    func testALiftLaysPlanksTheSameDay() async {
        world.health.addLift(start: Cal.date(2026, 1, 7, hour: 12), minutes: 40, bpm: Effort.lifting)
        world.moveClock(to: Cal.date(2026, 1, 7, hour: 20))
        await world.openApp()
        XCTAssertEqual(world.store.weekPoints, 40, accuracy: 0.01)
        let harbor = world.store.harbor
        XCTAssertEqual(harbor.planksLaid, 40)
        // Pier (12) and net rack (16) done; 12 planks into the first hut.
        XCTAssertEqual(harbor.completedProjects.map(\.name), ["Fishing pier", "Net rack"])
        XCTAssertEqual(harbor.currentProject.name, "First hut")
        XCTAssertEqual(harbor.currentPlanks, 12)
    }

    func testAMissedWeekBringsASharkThatHalvesTheCatchUntilTheNextGoalWeek() async {
        // Week 1 (Wed-Sat, goal 60): met with 60.
        await world.playDay(.tempo(30))
        for _ in 0..<4 { await world.playDay() }
        XCTAssertEqual(world.store.harbor.sharks, 0)

        // Week 2: nothing. A shark arrives when it closes.
        for _ in 0..<7 { await world.playDay() }
        XCTAssertEqual(world.store.harbor.sharks, 1)

        // 30 tempo minutes this week = 60 points. The shark takes its share, cut by the lookout the first 60 points built.
        await world.playDay(.tempo(30))
        XCTAssertEqual(world.store.harbor.defenses.tier, 1, "60 points so far is enough for the lookout post.")
        let rate = HarborState.fishRate(boats: world.store.harbor.economy.fishers, sharks: 1, defenses: 1)
        XCTAssertEqual(world.store.harbor.fishRate, rate)
        let unharmed = HarborState.fishRate(boats: world.store.harbor.economy.fishers, sharks: 0)
        XCTAssertEqual(rate, unharmed * 0.65, accuracy: 0.001, "The shark takes 35% with the lookout up, instead of half.")
        XCTAssertGreaterThan(world.store.harbor.economy.caught, 0)
        XCTAssertLessThanOrEqual(world.store.harbor.economy.caught, 60 * rate + 0.001)

        // Finish the goal: the shark leaves the moment the goal is met.
        await world.playDay(.tempo(30))
        XCTAssertTrue(world.store.goalMetThisWeek)
        XCTAssertEqual(world.store.harbor.sharks, 0)
        XCTAssertEqual(world.store.harbor.landmarks.count, 2)
    }
}
