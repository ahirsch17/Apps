import SwiftData
import XCTest
@testable import Stoke

/// What happens when the real world is messy: Health errors out, the phone is locked, permission vanishes,
/// the app is killed halfway through closing a week, or two refreshes land at once.
@MainActor
final class ResilienceTests: XCTestCase {
    var world: World!

    override func setUp() async throws {
        world = World(start: Cal.date(2026, 1, 7))
    }

    override func tearDown() async throws {
        world.tearDown()
        world = nil
    }

    /// Wed 30-min tempo (60 pts, meets the week-one goal), app opened that evening.
    private func playWednesdayAndSeeIt() async {
        world.health.addWorkout(start: Cal.date(2026, 1, 7, hour: 7), minutes: 30, bpm: Effort.tempo)
        world.moveClock(to: Cal.date(2026, 1, 7, hour: 20))
        await world.openApp()
        XCTAssertEqual(world.store.weekPoints, 60, accuracy: 0.01)
    }

    // MARK: Heart Rate switched off

    func testNoHeartRateAnywhereShowsTheFixAndTheLiftCountsOnceAccessIsOn() async {
        // The Heart Rate switch was left off: Health answers, with nothing, for every day.
        world.health.returnsNothing = true
        world.moveClock(to: Cal.date(2026, 1, 7, hour: 20))
        await world.openApp()
        XCTAssertTrue(world.store.healthLooksDisconnected)

        // The morning lift was in Health all along. Turning the switch on makes it count.
        world.health.addWorkout(start: Cal.date(2026, 1, 7, hour: 7), minutes: 30, bpm: Effort.tempo)
        world.health.returnsNothing = false
        await world.openApp()
        XCTAssertFalse(world.store.healthLooksDisconnected)
        XCTAssertEqual(world.store.todayPoints, 60, accuracy: 0.01)
    }

    func testAWatchThatStoppedSyncingIsNamedAsSuch() async {
        // Health has old Watch heart rate (access is fine) but nothing since.
        let old = Cal.date(2025, 10, 2)
        world.health.olderSampleDate = old
        await world.openApp()
        XCTAssertEqual(world.store.healthProblem, .stale(lastSample: old))
    }

    func testNothingAtAllIsReportedAsNothingAtAll() async {
        await world.openApp()
        XCTAssertEqual(world.store.healthProblem, .nothingAtAll)
    }

    func testHealthErrorsAreNotMistakenForSwitchedOffAccess() async {
        world.health.readError = FakeHealth.Boom()
        await world.openApp()
        XCTAssertFalse(world.store.healthLooksDisconnected)
    }

    // MARK: Health goes quiet

    func testHealthComingBackEmptyNeverWipesAScoredDay() async {
        await playWednesdayAndSeeIt()

        // Permission revoked, or the Watch is mid-sync: Health answers "no samples".
        world.health.returnsNothing = true
        await world.openApp()

        XCTAssertEqual(world.store.weekPoints, 60, accuracy: 0.01, "The saved 60 points must survive an empty read.")
        XCTAssertEqual(world.store.todayPoints, 60, accuracy: 0.01)
    }

    func testClosingAWeekWhileHealthIsEmptyKeepsTheSavedScore() async {
        await playWednesdayAndSeeIt()
        world.health.returnsNothing = true
        world.moveClock(to: Cal.date(2026, 1, 11, hour: 9)) // Sunday
        await world.openApp()

        let week = try! XCTUnwrap(world.history().first)
        XCTAssertEqual(week.pointsEarned, 60, accuracy: 0.01)
        XCTAssertTrue(week.metTarget)
    }

    func testHealthErroringKeepsShowingTheLastSavedPoints() async {
        await playWednesdayAndSeeIt()
        world.health.readError = FakeHealth.Boom()
        await world.openApp()

        XCTAssertEqual(world.store.weekPoints, 60, accuracy: 0.01)
        XCTAssertNotNil(world.store.refreshError, "The user is told Health couldn't be read.")
    }

    func testFirstLaunchAfterUpdateShowsSavedPointsBeforeHealthAnswers() async {
        await playWednesdayAndSeeIt()
        world.relaunch()
        XCTAssertEqual(world.store.weekPoints, 0, "Fresh process: nothing in memory yet.")

        world.health.readError = FakeHealth.Boom()
        await world.openApp()
        XCTAssertEqual(world.store.weekPoints, 60, accuracy: 0.01, "Saved points load even if Health never answers.")
    }

    // MARK: Closing a week safely

    func testWeekWaitsForHealthInsteadOfClosingOnStaleNumbers() async {
        // The app saw Wednesday (0 points that day), then a 30-min Saturday workout happened while the app
        // was closed. On Sunday Health fails. Closing now would lock in a miss that really was a win.
        world.moveClock(to: Cal.date(2026, 1, 7, hour: 20))
        await world.openApp()
        world.health.addWorkout(start: Cal.date(2026, 1, 10, hour: 7), minutes: 30, bpm: Effort.tempo)

        world.moveClock(to: Cal.date(2026, 1, 11, hour: 9))
        world.health.readError = FakeHealth.Boom()
        await world.openApp()
        XCTAssertTrue(world.history().isEmpty, "Don't archive a week on numbers that predate Saturday's workout.")
        XCTAssertEqual(world.store.consecutiveWeeksMet, 0)

        world.health.readError = nil
        await world.openApp()
        let week = try! XCTUnwrap(world.history().first)
        XCTAssertEqual(week.pointsEarned, 60, accuracy: 0.01)
        XCTAssertTrue(week.metTarget, "Once Health answers, the win is counted.")
        XCTAssertEqual(world.store.consecutiveWeeksMet, 1)
    }

    func testWeekNeverClosesAsAMissWhenHealthWasUnreachableForTheWholeWeek() async {
        // Phone was off / Health never answered all week, and the app was never opened. When it finally opens
        // right after the week ended and Health is still returning nothing, wait rather than record an empty week.
        world.health.addWorkout(start: Cal.date(2026, 1, 8, hour: 7), minutes: 40, bpm: Effort.tempo)
        world.health.returnsNothing = true
        world.moveClock(to: Cal.date(2026, 1, 11, hour: 9))
        await world.openApp()
        XCTAssertTrue(world.history().isEmpty, "An all-empty week right after it ended might just be a Health hiccup.")

        world.health.returnsNothing = false
        await world.openApp()
        let week = try! XCTUnwrap(world.history().first)
        XCTAssertEqual(week.pointsEarned, 80, accuracy: 0.01)
        XCTAssertTrue(week.metTarget)
    }

    func testAWeekWithNoHeartRateAtAllIsPausedAfterTheGracePeriodNotCountedAsMissed() async {
        world.moveClock(to: Cal.date(2026, 1, 16, hour: 9)) // five days after the week ended
        await world.openApp()
        XCTAssertTrue(world.history().isEmpty, "A silent week is paused, so it isn't written as a miss.")
        XCTAssertEqual(world.store.silentWeeksInARow, 1)
        XCTAssertEqual(world.store.consecutiveWeeksMet, 0)
    }

    func testLockedPhoneDoesNotCloseTheWeekThenItDoesWhenUnlocked() async {
        await playWednesdayAndSeeIt()
        world.phoneUnlocked = false
        world.moveClock(to: Cal.date(2026, 1, 11, hour: 0, minute: 5))
        await world.openApp()
        XCTAssertTrue(world.history().isEmpty, "While locked, Health data can't be read, so the week must not close.")

        world.phoneUnlocked = true
        world.moveClock(to: Cal.date(2026, 1, 11, hour: 8))
        await world.openApp()
        XCTAssertEqual(world.history().count, 1)
        XCTAssertEqual(world.history().first?.pointsEarned ?? 0, 60, accuracy: 0.01)
    }

    func testPermissionPromptFailingDoesNotStopTheRestOfTheRefresh() async {
        world.health.authError = FakeHealth.Boom()
        world.health.addWorkout(start: Cal.date(2026, 1, 7, hour: 7), minutes: 30, bpm: Effort.tempo)
        world.moveClock(to: Cal.date(2026, 1, 7, hour: 20))
        await world.openApp()
        XCTAssertEqual(world.store.weekPoints, 60, accuracy: 0.01)
    }

    func testAppKilledBetweenSavingTheWeekAndMarkingItClosedDoesNotDoubleCount() async {
        await playWednesdayAndSeeIt()
        world.moveClock(to: Cal.date(2026, 1, 11, hour: 9))
        await world.openApp()
        XCTAssertEqual(world.history().count, 1)
        XCTAssertEqual(world.store.consecutiveWeeksMet, 1)

        // Pretend the process died right before the "closed" marker was written, then relaunch.
        world.defaults.removeObject(forKey: "lastRolloverPeriodEnd")
        world.relaunch()
        await world.openApp()

        XCTAssertEqual(world.history().count, 1, "No second record for the same week.")
        XCTAssertEqual(world.recaps().count, 1)
        XCTAssertEqual(world.store.consecutiveWeeksMet, 1, "The streak step isn't counted twice.")
        XCTAssertEqual(world.store.weekNumber, 2)
        XCTAssertEqual(world.store.harbor.landmarks.count, 1)
        XCTAssertEqual(world.store.harbor.planksLaid, 60)
    }

    func testManyRefreshesAtOnceBehaveLikeOne() async {
        await playWednesdayAndSeeIt()
        world.moveClock(to: Cal.date(2026, 1, 11, hour: 9))

        let store = world.store!
        let context = world.context
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<8 {
                group.addTask { @MainActor in await store.refresh(modelContext: context) }
            }
        }
        XCTAssertEqual(world.history().count, 1)
        XCTAssertEqual(world.store.consecutiveWeeksMet, 1)
        XCTAssertEqual(world.store.harbor.landmarks.count, 1)
    }

    func testHealthReadingFewerPointsLaterNeverTearsPlanksUp() async {
        // A deleted workout or a Watch re-sync can lower a day's number. The harbor keeps what was built.
        await playWednesdayAndSeeIt()
        XCTAssertEqual(world.store.harbor.planksLaid, 60)

        world.health.readings.removeAll()
        await world.openApp()
        XCTAssertEqual(world.store.harbor.planksLaid, 60)
    }

    // MARK: Resting heart rate

    func testRestingHeartRateIsLearnedFromHealthAndSurvivesHealthGoingAway() async {
        world.health.resting = [58, 60, 62, 64, 66]
        await world.openApp()
        XCTAssertEqual(world.store.restingHeartRateBpm, 62)

        world.health.readError = FakeHealth.Boom()
        world.relaunch()
        await world.openApp()
        XCTAssertEqual(world.store.restingHeartRateBpm, 62, "The last known resting rate keeps zones stable.")
    }

    func testNoLandmarkIsRaisedAgainstAnOutOfDateGoalWhileAnEarlierWeekIsStillWaiting() async {
        // Week 1 is a goal week (60 points), which will raise the goal from 100 to 104 when it closes.
        await playWednesdayAndSeeIt()

        // Health can't be read for week 1 yet, but this week reads fine. The ring still shows the old goal (100).
        world.health.failReadsStartingBefore = Cal.date(2026, 1, 11, hour: 0)
        world.health.addWorkout(start: Cal.date(2026, 1, 12, hour: 7), minutes: 51, bpm: Effort.tempo) // 102 points
        world.moveClock(to: Cal.date(2026, 1, 13, hour: 9))
        await world.openApp()

        XCTAssertTrue(world.history().isEmpty, "Week 1 is still waiting for a good read.")
        XCTAssertEqual(world.store.weekPoints, 102, accuracy: 0.01)
        XCTAssertEqual(world.store.harbor.landmarks.count, 0, "102 beats the old goal (100) but not the real one (103), and week 1's landmark waits for it to close.")
        let whileWaiting = world.store.harbor.planksLaid
        XCTAssertEqual(world.store.harbor.planksFromEffort, 162, "Planks from the waiting week still stand: the harbor never shrinks while a week waits.")

        // Health recovers. Week 1 closes (raising the goal to 103), and 102 correctly does not earn week 2's build.
        world.health.failReadsStartingBefore = nil
        await world.openApp()
        XCTAssertEqual(world.store.weeklyTarget, 103)
        XCTAssertEqual(world.history().count, 1)
        XCTAssertEqual(world.store.harbor.landmarks.count, 1, "Only week 1's landmark; week 2 earned none.")
        XCTAssertGreaterThanOrEqual(world.store.harbor.planksLaid, whileWaiting, "Closing a week never takes planks back.")
        XCTAssertEqual(world.store.harbor.planksFromEffort, 162, "Closing the week moves its planks into history without counting them twice.")
    }
}
