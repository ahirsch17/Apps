import XCTest
@testable import Stoke

/// Real people don't produce clean data. These are the awkward starts and stops: nothing in Health on day one,
/// a Watch that quits recording after weeks of use, and someone who just takes time off.
@MainActor
final class DormancyAndStartTests: XCTestCase {
    var world: World!

    override func tearDown() async throws {
        world?.tearDown()
        world = nil
    }

    // Sunday so every week is seven days.
    private let sunday = Cal.date(2026, 1, 4)

    /// Four goal weeks in a row (3 tempo days a week).
    private func fourGoodWeeks(goal: Int = 100) async {
        for _ in 0..<4 {
            for day in 0..<7 { await world.playDay([1, 3, 5].contains(day) ? .tempo(40) : nil) }
        }
    }

    /// Health goes completely quiet: no workouts and no background readings either.
    private func silentWeeks(_ weeks: Int) async {
        for _ in 0..<(weeks * 7) {
            world.moveClock(to: Cal.at(hour: 20, on: world.clock.now))
            await world.openApp()
            world.moveClock(to: Cal.at(hour: 7, on: Cal.addDays(1, to: world.clock.now)))
        }
    }

    // MARK: A Watch that stops recording after weeks of use

    func testAWatchThatStopsRecordingNeverBreaksTheStreakOrWipesTheCamp() async {
        world = World(start: sunday, weeklyTarget: 100)
        await fourGoodWeeks()
        await world.openApp()
        let before = world.snapshot()
        XCTAssertGreaterThanOrEqual(before.weeks.count, 3)

        await silentWeeks(6)
        world.moveClock(to: Cal.at(hour: 9, on: Cal.addDays(2, to: world.clock.now)))
        await world.openApp()
        let after = world.snapshot()

        XCTAssertEqual(after.weeks.count, before.weeks.count, "Silent weeks are not written as history.")
        XCTAssertEqual(after.streak, before.streak, "The streak is frozen, not broken.")
        XCTAssertEqual(after.weekNumber, before.weekNumber)
        XCTAssertEqual(after.landmarks, before.landmarks, "No free landmarks for a silent stretch either.")
        XCTAssertEqual(after.planks, before.planks)
        XCTAssertEqual(after.sharks, before.sharks, "A paused week isn't a missed week, so no sharks.")
        XCTAssertEqual(after.badgesEarned, before.badgesEarned)
        // The sixth week is still inside its short grace period (a Watch can sync late), so five have been paused.
        XCTAssertEqual(world.store.silentWeeksInARow, 5)
    }

    func testALongSilenceEasesTheGoalOnceNotEveryWeek() async {
        world = World(start: sunday, weeklyTarget: 100)
        await fourGoodWeeks()
        await world.openApp()
        let goalBefore = world.store.weeklyTarget

        await silentWeeks(8)
        world.moveClock(to: Cal.at(hour: 9, on: Cal.addDays(2, to: world.clock.now)))
        await world.openApp()

        XCTAssertEqual(world.store.weeklyTarget, LapsePolicy.easedTarget(current: goalBefore), "Eased once, by 15 percent.")
        XCTAssertEqual(world.store.comebackNoticeTarget, world.store.weeklyTarget)
    }

    func testOneSilentWeekIsForgivenWithoutChangingTheGoal() async {
        world = World(start: sunday, weeklyTarget: 100)
        await fourGoodWeeks()
        await world.openApp()
        let goalBefore = world.store.weeklyTarget

        await silentWeeks(1)
        world.moveClock(to: Cal.at(hour: 9, on: Cal.addDays(5, to: world.clock.now)))
        await world.openApp()

        XCTAssertEqual(world.store.weeklyTarget, goalBefore)
        XCTAssertNil(world.store.comebackNoticeTarget)
        XCTAssertEqual(world.store.silentWeeksInARow, 1)
    }

    func testComingBackAfterALapseGetsAWinnableGoalAndThenProgressionResumes() async {
        world = World(start: sunday, weeklyTarget: 100)
        await fourGoodWeeks()
        await world.openApp()
        await silentWeeks(4)

        // Watch fixed: three tempo days in a week again.
        world.moveClock(to: Cal.at(hour: 7, on: Cal.addDays(1, to: world.clock.now)))
        let eased = world.store.weeklyTarget
        for day in 0..<14 {
            let session: Session? = [1, 3, 5].contains(day % 7) ? .tempo(40) : nil
            await world.playDay(session)
        }
        XCTAssertEqual(world.store.silentWeeksInARow, 0, "A real week resets the silence counter.")
        XCTAssertGreaterThan(world.store.weeklyTarget, eased, "Normal goal weeks raise the goal again.")
        XCTAssertGreaterThan(world.store.consecutiveWeeksMet, 0)
    }

    func testTheWelcomeBackNoteGoesAwayWhenRead() async {
        world = World(start: sunday, weeklyTarget: 100)
        await fourGoodWeeks()
        await silentWeeks(3)
        world.moveClock(to: Cal.at(hour: 9, on: Cal.addDays(2, to: world.clock.now)))
        await world.openApp()
        XCTAssertNotNil(world.store.comebackNoticeTarget)
        world.store.dismissComebackNotice()
        XCTAssertNil(world.store.comebackNoticeTarget)
        world.relaunch()
        XCTAssertNil(world.store.comebackNoticeTarget, "Dismissal is remembered across launches.")
    }

    func testTheLapseStateSurvivesAnAppRestart() async {
        world = World(start: sunday, weeklyTarget: 100)
        await fourGoodWeeks()
        await silentWeeks(3)
        world.moveClock(to: Cal.at(hour: 9, on: Cal.addDays(2, to: world.clock.now)))
        await world.openApp()
        let snapshot = world.snapshot()
        let silent = world.store.silentWeeksInARow
        world.relaunch()
        XCTAssertEqual(world.snapshot(), snapshot)
        XCTAssertEqual(world.store.silentWeeksInARow, silent)
    }

    func testTheGoalNeverDropsBelowTheFloorEvenAfterALongLapse() async {
        world = World(start: sunday, weeklyTarget: WeekProgression.minimumTarget)
        await silentWeeks(10)
        world.moveClock(to: Cal.at(hour: 9, on: Cal.addDays(2, to: world.clock.now)))
        await world.openApp()
        XCTAssertGreaterThanOrEqual(world.store.weeklyTarget, WeekProgression.minimumTarget)
    }

    func testSomeoneWhoWearsTheWatchButJustStopsWorkingOutStillCountsMissedWeeks() async {
        world = World(start: sunday, weeklyTarget: 100)
        await fourGoodWeeks()
        let streak = world.store.consecutiveWeeksMet
        XCTAssertGreaterThan(streak, 0)
        // Background readings keep arriving (Watch worn), but no workouts: a real miss, not a pause.
        for _ in 0..<14 { await world.playDay(nil) }
        world.moveClock(to: Cal.at(hour: 9, on: Cal.addDays(1, to: world.clock.now)))
        await world.openApp()
        XCTAssertEqual(world.store.consecutiveWeeksMet, 0, "A worn-but-unused Watch is honest data: the streak resets.")
        XCTAssertEqual(world.store.silentWeeksInARow, 0)
    }

    func testWeeksWithoutDataNeverGrantLandmarksOrBadges() async {
        world = World(start: sunday, weeklyTarget: 100)
        await silentWeeks(12)
        world.moveClock(to: Cal.at(hour: 9, on: Cal.addDays(2, to: world.clock.now)))
        await world.openApp()
        let end = world.snapshot()
        XCTAssertEqual(end.landmarks, 0)
        XCTAssertEqual(end.sharks, 0)
        XCTAssertEqual(end.badgesEarned, 0)
        XCTAssertTrue(end.weeks.isEmpty)
    }

    // MARK: Starting with nothing in Health

    func testAnUnfitStartWithNoHealthDataGetsAGentleGoalAndIsToldWhy() async {
        let goal = OnboardingCalibrator.suggestedWeeklyTarget(age: 55, activityLevel: .veryLow, healthDailyAverages: [], healthDataReliable: false)
        XCTAssertLessThanOrEqual(goal, 50, "Just getting started at 55 should start low.")
        XCTAssertGreaterThanOrEqual(goal, 40)

        world = World(start: sunday, weeklyTarget: goal)
        await world.openApp()
        XCTAssertEqual(world.store.healthProblem, .nothingAtAll, "No data: the app says so instead of showing a mystery zero.")
    }

    func testAVeryFitStartWithNoHealthDataGetsAHigherGoalThanAnUnfitOne() {
        let fit = OnboardingCalibrator.suggestedWeeklyTarget(age: 24, activityLevel: .athletic, healthDailyAverages: [], healthDataReliable: false)
        let unfit = OnboardingCalibrator.suggestedWeeklyTarget(age: 24, activityLevel: .veryLow, healthDailyAverages: [], healthDataReliable: false)
        XCTAssertGreaterThan(fit, unfit + 50)
        XCTAssertLessThanOrEqual(fit, 240)
    }

    func testABlowoutWeekNudgesTheGoalButNeverJumpsToWhatTheyEarned() async {
        let guess = OnboardingCalibrator.suggestedWeeklyTarget(age: 24, activityLevel: .athletic, healthDailyAverages: [], healthDataReliable: false)
        world = World(start: sunday, weeklyTarget: guess)
        // A week of serious training: 5 x 50 minutes of tempo = 500 points.
        for day in 0..<7 { await world.playDay([0, 1, 3, 4, 5].contains(day) ? .tempo(50) : nil) }
        world.moveClock(to: Cal.at(hour: 9, on: Cal.addDays(1, to: world.clock.now)))
        await world.openApp()
        XCTAssertGreaterThan(world.store.weeklyTarget, guess, "Week 1 was clearly too low, so nudge once.")
        XCTAssertLessThan(world.store.weeklyTarget, guess + 30, "A blowout is a reward for the harbor, not a new expectation.")
        XCTAssertLessThan(world.store.weeklyTarget, 250, "Never leap toward the 500 they just earned.")
        XCTAssertEqual(world.store.consecutiveWeeksMet, 1)
        XCTAssertEqual(world.store.harbor.planksFromEffort, 500, "The reward is planks: every point of the blowout is built.")
    }

    func testAnUnfitPersonWhoStartedTooHighEasesAfterTwoRealMisses() async {
        world = World(start: sunday, weeklyTarget: 100)
        // Watch worn (so it's honest data) but only a short walk once a week.
        for _ in 0..<3 {
            for day in 0..<7 { await world.playDay(day == 3 ? .easy(15) : nil) }
        }
        world.moveClock(to: Cal.at(hour: 9, on: Cal.addDays(1, to: world.clock.now)))
        await world.openApp()
        XCTAssertLessThan(world.store.weeklyTarget, 100, "Two real misses in a row ease the goal.")
        XCTAssertGreaterThanOrEqual(world.store.weeklyTarget, WeekProgression.minimumTarget)
    }

    func testWorkoutsThatLandAfterAGapOfNoDataAreStillCounted() async {
        world = World(start: sunday, weeklyTarget: 100)
        await silentWeeks(1)
        // Watch comes back and delivers a whole day's worth.
        let today = Cal.cal.startOfDay(for: world.clock.now)
        world.health.addWorkout(start: Cal.at(hour: 8, on: today), minutes: 40, bpm: Effort.tempo)
        world.moveClock(to: Cal.at(hour: 20, on: today))
        await world.openApp()
        XCTAssertEqual(world.store.todayPoints, 80, accuracy: 0.01)
    }
}
