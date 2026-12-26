import XCTest
@testable import Stoke

/// "Is the Watch actually getting its heart rate to this iPhone?" Stoke can only score what Health holds, so when
/// that dries up the app has to say so quickly, say why, and recover by itself when it comes back.
@MainActor
final class WatchSyncTests: XCTestCase {
    var world: World!

    override func setUp() async throws {
        world = World(start: Cal.date(2026, 1, 7))
    }

    override func tearDown() async throws {
        world.tearDown()
        world = nil
    }

    private func open(at date: Date) async {
        world.moveClock(to: date)
        await world.openApp()
    }

    func testHeartRateFlowingNormallyShowsNoWarning() async {
        world.health.addWorkout(start: Cal.date(2026, 1, 7, hour: 7), minutes: 30, bpm: Effort.tempo)
        await open(at: Cal.date(2026, 1, 7, hour: 20))
        XCTAssertNil(world.store.healthProblem)
        XCTAssertEqual(world.store.lastHeartRateSample, Cal.date(2026, 1, 7, hour: 7, minute: 30))
    }

    func testARestDayWithPassiveReadingsShowsNoWarning() async {
        // A Watch that is worn and syncing records heart rate all day, even with no workout.
        world.health.addWorkout(start: Cal.date(2026, 1, 7, hour: 9), minutes: 1, bpm: 70)
        await open(at: Cal.date(2026, 1, 7, hour: 21))
        XCTAssertNil(world.store.healthProblem)
        XCTAssertEqual(world.store.weekPoints, 0, accuracy: 0.01, "Resting heart rate earns nothing, but it proves the link works.")
    }

    func testTheWarningArrivesWithinAboutADayAndAHalf() async {
        world.health.addWorkout(start: Cal.date(2026, 1, 7, hour: 18), minutes: 30, bpm: Effort.tempo)
        let lastSample = Cal.date(2026, 1, 7, hour: 18, minute: 30)

        await open(at: Cal.date(2026, 1, 8, hour: 20))          // 25 hours quiet: not alarming yet
        XCTAssertNil(world.store.healthProblem)

        await open(at: Cal.date(2026, 1, 9, hour: 8))           // 38 hours quiet: something is wrong
        XCTAssertEqual(world.store.healthProblem, .stale(lastSample: lastSample))
    }

    func testTheWarningClearsByItselfWhenTheWatchStartsSyncingAgain() async {
        world.health.addWorkout(start: Cal.date(2026, 1, 7, hour: 18), minutes: 30, bpm: Effort.tempo)
        await open(at: Cal.date(2026, 1, 10, hour: 9))
        XCTAssertNotNil(world.store.healthProblem)

        // The Watch reconnects and delivers three days of backlog, including a lift.
        world.health.addWorkout(start: Cal.date(2026, 1, 9, hour: 7), minutes: 30, bpm: Effort.tempo)
        await open(at: Cal.date(2026, 1, 10, hour: 9, minute: 5))
        XCTAssertNil(world.store.healthProblem)
        XCTAssertEqual(world.store.weekPoints, 120, accuracy: 0.01, "Both lifts count once they arrive.")
    }

    func testNothingInHealthAtAllIsReportedDifferentlyFromAStaleWatch() async {
        await open(at: Cal.date(2026, 1, 7, hour: 20))
        XCTAssertEqual(world.store.healthProblem, .nothingAtAll)
    }

    func testAnUnreadableHealthStoreNeverRaisesAFalseAlarm() async {
        world.health.addWorkout(start: Cal.date(2026, 1, 7, hour: 7), minutes: 30, bpm: Effort.tempo)
        world.health.readError = FakeHealth.Boom()
        await open(at: Cal.date(2026, 1, 12, hour: 9))
        XCTAssertNil(world.store.healthProblem, "A read error says nothing about the Watch.")
    }

    func testTheRealPhoneCaseHealthHasOnlyAnOldSample() async {
        // What the iPhone actually reported: access works, but the newest sample is two months old.
        let old = Cal.date(2025, 10, 2, hour: 10, minute: 30)
        world.health.olderSampleDate = old
        await open(at: Cal.date(2026, 1, 7, hour: 20))
        XCTAssertEqual(world.store.healthProblem, .stale(lastSample: old))
        XCTAssertEqual(world.store.weekPoints, 0)
    }

    func testTheWarningTextNamesTheDateAndGivesSteps() {
        let problem = HealthProblem.stale(lastSample: Cal.date(2025, 10, 2))
        let card = HealthAccessHelpCard(problem: problem)
        XCTAssertTrue(card.message.contains("Oct 2"))
        XCTAssertGreaterThanOrEqual(card.steps.count, 3)
        XCTAssertNotEqual(card.title, HealthAccessHelpCard(problem: .nothingAtAll).title)
    }

    func testARecentLiftDoesNotScareWithFourDayStaleHeartRate() async {
        // HR last landed days ago, but a strength session is in Health from today.
        let oldHR = Cal.date(2026, 1, 3, hour: 10)
        world.health.olderSampleDate = oldHR
        world.health.addLift(start: Cal.date(2026, 1, 7, hour: 12), minutes: 40, bpm: nil)
        await open(at: Cal.date(2026, 1, 7, hour: 20))
        XCTAssertEqual(world.store.weekPoints, 40, accuracy: 0.01, "Lift still credits with no HR samples.")
        guard case .heartRateQuiet(let sample, let workout)? = world.store.healthProblem else {
            return XCTFail("Expected quiet-HR nudge, got \(String(describing: world.store.healthProblem))")
        }
        XCTAssertEqual(sample, oldHR)
        XCTAssertEqual(workout, Cal.date(2026, 1, 7, hour: 12, minute: 40))
        XCTAssertTrue(HealthAccessHelpCard(problem: world.store.healthProblem!).title.contains("still count"))
    }

    func testFreshRestingHeartRateMeansTheWatchIsSyncing() async {
        world.health.olderSampleDate = Cal.date(2026, 1, 3, hour: 10)
        world.health.restingSampleDate = Cal.date(2026, 1, 7, hour: 8)
        await open(at: Cal.date(2026, 1, 7, hour: 20))
        // Steps trump resting for the paused-sensor diagnosis when both exist; here only resting is set.
        guard case .heartRateQuiet? = world.store.healthProblem else {
            return XCTFail("Expected quiet-HR (resting proves sync), got \(String(describing: world.store.healthProblem))")
        }
    }

    func testFreshStepsWithStaleHeartRateMeansWatchSensorPaused() async {
        world.health.olderSampleDate = Cal.date(2025, 12, 3, hour: 10)
        world.health.latestStepsDate = Cal.date(2026, 1, 7, hour: 18)
        world.health.stepsByDay[Cal.cal.startOfDay(for: Cal.date(2026, 1, 7))] = 8_500
        await open(at: Cal.date(2026, 1, 7, hour: 20))
        guard case .watchHeartRatePaused(let hr, let steps)? = world.store.healthProblem else {
            return XCTFail("Expected watchHeartRatePaused, got \(String(describing: world.store.healthProblem))")
        }
        XCTAssertEqual(hr, Cal.date(2025, 12, 3, hour: 10))
        XCTAssertEqual(steps, Cal.date(2026, 1, 7, hour: 18))
        // Steps don't score: the week ring and the harbor move on heart rate and lifts only.
        XCTAssertEqual(world.store.weekPoints, 0, accuracy: 0.01)
        XCTAssertEqual(world.store.harbor.planksLaid, 0)
        let card = HealthAccessHelpCard(problem: world.store.healthProblem!)
        XCTAssertTrue(card.title.contains("stopped measuring"))
        XCTAssertTrue(card.steps.joined().lowercased().contains("low power"))
    }

    func testMovementHaulIsVillageOnlyAndStairsPayStone() {
        let haul = MovementCredit.haul(steps: 8_000, flights: 10, exerciseMinutes: 20)
        XCTAssertEqual(haul.wood, min(MovementCredit.woodFromStepsCap, 8 * MovementCredit.woodPerThousandSteps) + min(MovementCredit.exerciseWoodCap, 20 * MovementCredit.woodPerExerciseMinute), accuracy: 0.01)
        XCTAssertEqual(haul.stone, min(MovementCredit.stoneFromStairsCap, 10 * MovementCredit.stonePerFlight) + min(MovementCredit.exerciseStoneCap, 20 * MovementCredit.stonePerExerciseMinute), accuracy: 0.01)
        let huge = MovementCredit.haul(steps: 100_000, flights: 100, exerciseMinutes: 200)
        XCTAssertLessThanOrEqual(huge.wood, MovementCredit.woodFromStepsCap + MovementCredit.exerciseWoodCap)
        XCTAssertLessThanOrEqual(huge.stone, MovementCredit.stoneFromStairsCap + MovementCredit.exerciseStoneCap)
    }
}
