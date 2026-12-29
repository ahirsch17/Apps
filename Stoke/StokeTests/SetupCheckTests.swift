import XCTest
@testable import Stoke

/// The "Check my setup" screen's brain: does it catch every way a workout can fail to be recorded, and say what to do?
@MainActor
final class SetupCheckTests: XCTestCase {
    let health = FakeHealth()
    let now = Cal.date(2026, 1, 7, hour: 18)

    private func report() async -> SetupCheckReport {
        await SetupCheck.run(health: health, now: now)
    }

    private func item(_ id: String, in report: SetupCheckReport) -> SetupCheckItem? {
        report.items.first { $0.id == id }
    }

    // MARK: The static report

    func testAWatchThatJustRecordedAWorkoutIsAllGreen() async {
        health.addWorkout(start: now.addingTimeInterval(-30 * 60), minutes: 25, bpm: Effort.tempo)
        let r = await report()
        XCTAssertEqual(r.verdict, .good)
        XCTAssertEqual(item("health", in: r)?.status, .good)
        XCTAssertEqual(item("fresh", in: r)?.status, .good)
        XCTAssertEqual(item("recording", in: r)?.status, .good)
        XCTAssertTrue(r.items.allSatisfy { $0.steps.isEmpty })
    }

    func testNoDataAtAllIsAProblemWithSteps() async {
        let r = await report()
        XCTAssertEqual(r.verdict, .problem)
        let health = item("health", in: r)
        XCTAssertEqual(health?.status, .problem)
        XCTAssertGreaterThanOrEqual(health?.steps.count ?? 0, 3)
        XCTAssertTrue(health?.steps.joined().contains("Turn On All") ?? false)
    }

    func testAnOldSampleSaysTheWatchStoppedSendingAndGivesTheDate() async {
        health.olderSampleDate = Cal.date(2025, 10, 2, hour: 10, minute: 30)
        let r = await report()
        let fresh = item("fresh", in: r)
        XCTAssertEqual(fresh?.status, .problem)
        XCTAssertTrue(fresh?.detail.contains("Oct 2") ?? false)
        XCTAssertGreaterThanOrEqual(fresh?.steps.count ?? 0, 3)
        XCTAssertEqual(r.verdict, .problem)
    }

    func testOnlyOccasionalReadingsMeansTheWorkoutWasNotRecorded() async {
        // The exact failure that started this: passive spot readings, no workout.
        for minutes in [150, 100, 40, 12] {
            let t = now.addingTimeInterval(-Double(minutes) * 60)
            health.readings.append(HeartRateReading(bpm: 78, start: t, end: t))
        }
        let r = await report()
        let recording = item("recording", in: r)
        XCTAssertEqual(recording?.status, .warning)
        XCTAssertTrue(recording?.detail.contains("didn't record it") ?? false)
        XCTAssertTrue(recording?.steps.joined().contains("Traditional Strength Training") ?? false)
        XCTAssertEqual(r.verdict, .warning)
    }

    func testNothingRecentButAFreshEnoughSampleIsJustInformation() async {
        health.olderSampleDate = now.addingTimeInterval(-5 * 3600)
        let r = await report()
        XCTAssertEqual(item("recording", in: r)?.status, .info)
        XCTAssertEqual(item("fresh", in: r)?.status, .warning, "Five hours ago isn't broken, but isn't proof either.")
        XCTAssertNotEqual(r.verdict, .problem)
    }

    func testAnUnreadableHealthStoreIsReportedAsThatNotAsNoData() async {
        health.readError = FakeHealth.Boom()
        let r = await report()
        XCTAssertEqual(r.items.count, 1)
        XCTAssertEqual(r.items.first?.title, "Can't read Apple Health")
        XCTAssertEqual(r.verdict, .problem)
    }

    func testWorkoutAccessOffIsAWarningNotAProblem() async {
        health.addWorkout(start: now.addingTimeInterval(-30 * 60), minutes: 25, bpm: Effort.tempo)
        health.strengthError = FakeHealth.Boom()
        let r = await report()
        XCTAssertEqual(item("workouts", in: r)?.status, .warning)
        XCTAssertEqual(r.verdict, .warning)
    }

    func testFoundLiftsAreCounted() async {
        health.addWorkout(start: now.addingTimeInterval(-30 * 60), minutes: 25, bpm: Effort.tempo)
        health.addLift(start: now.addingTimeInterval(-3 * 86_400), minutes: 40, bpm: nil)
        let r = await report()
        XCTAssertEqual(item("workouts", in: r)?.status, .good)
        XCTAssertTrue(item("workouts", in: r)?.detail.contains("1 strength workout") ?? false)
    }

    func testEveryProblemOrWarningComesWithSomethingToDo() async {
        // Run a handful of broken worlds; any problem/warning must tell the person what to try.
        let worlds: [(FakeHealth) -> Void] = [
            { _ in },
            { $0.olderSampleDate = Cal.date(2025, 10, 2) },
            { $0.readError = FakeHealth.Boom() },
            { $0.readings = [HeartRateReading(bpm: 70, start: Cal.date(2026, 1, 7, hour: 17), end: Cal.date(2026, 1, 7, hour: 17))] },
            { $0.strengthError = FakeHealth.Boom(); $0.olderSampleDate = Cal.date(2026, 1, 7, hour: 17, minute: 50) },
        ]
        for configure in worlds {
            let fake = FakeHealth()
            configure(fake)
            let r = await SetupCheck.run(health: fake, now: now)
            for item in r.items where item.status == .problem || item.status == .warning {
                if item.id == "fresh", item.status == .warning { continue } // points at the live test instead
                XCTAssertFalse(item.steps.isEmpty, "\(item.title) gave no steps.")
            }
        }
    }

    // MARK: The live test

    func testLiveTestSucceedsWhenAReadingShowsUpAfterAWhile() async {
        var clockNow = now
        var polls = 0
        let reading = await SetupCheck.waitForReading(
            health: health, since: now, timeout: 120, pollEvery: 3,
            now: { clockNow },
            sleep: { seconds in
                polls += 1
                clockNow = clockNow.addingTimeInterval(seconds)
                if clockNow >= self.now.addingTimeInterval(20) && self.health.readings.isEmpty {
                    self.health.readings.append(HeartRateReading(bpm: 74, start: clockNow, end: clockNow))
                }
            }
        )
        XCTAssertEqual(reading?.bpm, 74)
        XCTAssertLessThan(polls, 12, "Found within a few polls of the reading arriving.")
    }

    func testLiveTestIgnoresReadingsFromBeforeItStarted() async {
        health.readings.append(HeartRateReading(bpm: 90, start: now.addingTimeInterval(-600), end: now.addingTimeInterval(-600)))
        var clockNow = now
        let reading = await SetupCheck.waitForReading(
            health: health, since: now, timeout: 30, pollEvery: 3,
            now: { clockNow }, sleep: { clockNow = clockNow.addingTimeInterval($0) }
        )
        XCTAssertNil(reading, "An old reading isn't proof that the Watch is recording now.")
    }

    func testLiveTestGivesUpAndDoesNotPollForever() async {
        var clockNow = now
        var polls = 0
        let reading = await SetupCheck.waitForReading(
            health: health, since: now, timeout: 120, pollEvery: 3,
            now: { clockNow }, sleep: { polls += 1; clockNow = clockNow.addingTimeInterval($0) }
        )
        XCTAssertNil(reading)
        XCTAssertEqual(polls, 40)
    }

    func testLiveTestModelReportsSuccessAndFailure() async {
        var clockNow = now
        let model = SetupCheckModel(
            health: health, clock: { clockNow },
            sleep: { seconds in
                clockNow = clockNow.addingTimeInterval(seconds)
                if self.health.readings.isEmpty, clockNow >= self.now.addingTimeInterval(9) {
                    self.health.readings.append(HeartRateReading(bpm: 71, start: clockNow, end: clockNow))
                }
            }
        )
        await model.runLiveTest(timeout: 60)
        if case .success(let bpm, _) = model.liveTest { XCTAssertEqual(bpm, 71) } else { XCTFail("Expected success, got \(model.liveTest)") }

        let silent = FakeHealth()
        var silentNow = now
        let failing = SetupCheckModel(health: silent, clock: { silentNow }, sleep: { silentNow = silentNow.addingTimeInterval($0) })
        await failing.runLiveTest(timeout: 30)
        XCTAssertEqual(failing.liveTest, .failed)
    }

    func testAMissingWatchAppTellsYouHowToInstallIt() {
        let item = SetupCheck.watchAppItem(paired: true, installed: false)
        XCTAssertEqual(item?.status, .warning)
        let steps = item?.steps.joined(separator: " ") ?? ""
        XCTAssertTrue(steps.contains("Install"))
        XCTAssertTrue(steps.contains("Software Update"))
        XCTAssertTrue(steps.contains("Bluetooth"))
        XCTAssertFalse(steps.contains("Developer Mode"))
        XCTAssertFalse(item?.detail.contains("26.5") ?? true)
    }

    func testAnInstalledWatchAppIsFineAndAnUnpairedPhoneSkipsTheCheck() {
        let installed = SetupCheck.watchAppItem(paired: true, installed: true)
        XCTAssertEqual(installed?.status, .good)
        XCTAssertEqual(installed?.steps, [])
        XCTAssertNil(SetupCheck.watchAppItem(paired: false, installed: false))
    }

    func testReadingErrorsDuringTheLiveTestDontCrashIt() async {
        health.readError = FakeHealth.Boom()
        var clockNow = now
        let reading = await SetupCheck.waitForReading(
            health: health, since: now, timeout: 15, pollEvery: 3,
            now: { clockNow }, sleep: { clockNow = clockNow.addingTimeInterval($0) }
        )
        XCTAssertNil(reading)
    }
}
