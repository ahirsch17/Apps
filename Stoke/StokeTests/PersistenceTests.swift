import SwiftData
import XCTest
@testable import Stoke

/// "If I update the app, nobody loses their data." These tests are the proof, and the guard for future updates.
@MainActor
final class PersistenceTests: XCTestCase {

    // MARK: Relaunch

    func testEverythingSurvivesForceQuitAndRelaunch() async {
        let world = World(start: Cal.date(2026, 1, 7))
        defer { world.tearDown() }

        world.store.updateDisplayName("Sam")
        await world.playDay(.tempo(30))
        for _ in 0..<4 { await world.playDay() }                 // closes week 1
        await world.playDay(.easy(45)); await world.playDay(.tempo(30))
        world.health.resting = [60, 62, 64]
        await world.openApp()

        let before = world.snapshot()
        XCTAssertFalse(before.weeks.isEmpty)
        let weekPoints = world.store.weekPoints

        world.relaunch()

        XCTAssertEqual(world.snapshot(), before, "History, goal, streaks, badges, and the camp are all saved on disk.")
        XCTAssertEqual(world.store.displayName, "Sam")
        XCTAssertTrue(world.store.onboardingComplete)
        XCTAssertEqual(world.store.restingHeartRateBpm, 62)

        // And a refresh after relaunch changes nothing that was already settled.
        await world.openApp()
        XCTAssertEqual(world.snapshot().weeks, before.weeks)
        XCTAssertEqual(world.store.weekPoints, weekPoints, accuracy: 0.01)
    }

    func testRelaunchingAtEveryStepOfALongStoryChangesNothing() async {
        let straight = World(start: Cal.date(2026, 1, 7))
        let restarting = World(start: Cal.date(2026, 1, 7))
        defer { straight.tearDown(); restarting.tearDown() }

        for day in 0..<60 {
            let session: Session? = day % 3 == 0 ? .tempo(30) : (day % 5 == 0 ? .easy(40) : nil)
            await straight.playDay(session)
            restarting.relaunch()
            await restarting.playDay(session)
        }
        XCTAssertEqual(restarting.snapshot(), straight.snapshot())
    }

    // MARK: Updating from an older version

    func testAnInstallFromBeforeVersioningKeepsEverythingAfterAnUpdate() {
        let suite = "stoke.tests.upgrade.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }

        // Exactly what an older build wrote. These key names are the contract: renaming one loses user data,
        // so this test fails loudly if anyone does.
        let onboarded = Date(timeIntervalSince1970: 1_735_000_000)
        defaults.set(true, forKey: "onboardingComplete")
        defaults.set(41, forKey: "age")
        defaults.set("man", forKey: "gender")
        defaults.set("light", forKey: "activityLevel")
        defaults.set(onboarded, forKey: "onboardingDate")
        defaults.set(5, forKey: "weekNumber")
        defaults.set(120, forKey: "weeklyTarget")
        defaults.set(3, forKey: "badgeTilesCompleted")
        defaults.set(5, forKey: "badgeTilesRequired")
        defaults.set(1, forKey: "badgesEarned")
        defaults.set(4, forKey: "unlockedTileActivities")
        defaults.set("Sam", forKey: "displayName")
        defaults.set(3, forKey: "consecutiveWeeksMet")
        defaults.set(4, forKey: "bestWeekStreak")
        defaults.set(58.0, forKey: "restingHeartRateBpm")
        // (No "stokeDataVersion": versioning didn't exist yet.)

        let store = ProgramStore(defaults: defaults, health: FakeHealth(), sendsPaceNudges: false)

        XCTAssertTrue(store.onboardingComplete)
        XCTAssertEqual(store.age, 41)
        XCTAssertEqual(store.gender, .man)
        XCTAssertEqual(store.activityLevel, .light)
        XCTAssertEqual(store.onboardingDate, onboarded)
        XCTAssertEqual(store.weekNumber, 5)
        XCTAssertEqual(store.weeklyTarget, 120)
        XCTAssertEqual(store.badgeTilesCompleted, 3)
        XCTAssertEqual(store.badgeTilesRequired, 5)
        XCTAssertEqual(store.badgesEarned, 1)
        XCTAssertEqual(store.unlockedTileActivities, 4)
        XCTAssertEqual(store.displayName, "Sam")
        XCTAssertEqual(store.consecutiveWeeksMet, 3)
        XCTAssertEqual(store.bestWeekStreak, 4)
        XCTAssertEqual(store.restingHeartRateBpm, 58)
        XCTAssertEqual(defaults.integer(forKey: "stokeDataVersion"), ProgramStore.currentDataVersion)

        // Opening it again (every launch) changes nothing.
        let again = ProgramStore(defaults: defaults, health: FakeHealth(), sendsPaceNudges: false)
        XCTAssertEqual(again.weekNumber, 5)
        XCTAssertEqual(again.consecutiveWeeksMet, 3)
    }

    func testTheHarborIsRebuiltIdenticallyFromHistoryAfterARelaunch() async {
        let world = World(start: Cal.date(2026, 1, 7))
        defer { world.tearDown() }
        await world.playDay(.tempo(30))
        for _ in 0..<4 { await world.playDay() }
        await world.playDay(.easy(20))
        let before = world.store.harbor
        XCTAssertEqual(before.landmarks.count, 1)
        XCTAssertEqual(before.planksFromEffort, 80)
        world.store.markLandmarksRevealed()

        world.relaunch()
        await world.openApp()
        XCTAssertEqual(world.store.harbor, before, "Nothing about the harbor is stored apart from the week log.")
        XCTAssertNil(world.store.pendingLandmarkReveal, "The reveal counter survives a relaunch.")
    }

    // MARK: A damaged store

    func testACorruptedHistoryFileIsKeptAsideAndTheAppStillOpens() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("stoke.corrupt.\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let storeURL = dir.appendingPathComponent("Stoke.store")
        try Data("this is not a database".utf8).write(to: storeURL)

        let container = StokePersistence.makeContainer(storeURL: storeURL, backupsRoot: dir)

        // The app gets a working, empty store instead of crashing at launch...
        container.mainContext.insert(
            WeekHistoryRecord(weekNumber: 1, fullWeekTarget: 100, periodTarget: 60, pointsEarned: 60,
                              startDate: Date(), endDate: Date(), dayCount: 4, metTarget: true)
        )
        try container.mainContext.save()
        XCTAssertEqual(try container.mainContext.fetchCount(FetchDescriptor<WeekHistoryRecord>()), 1)

        // ...and the unreadable file was copied aside, not deleted.
        let backups = try FileManager.default.contentsOfDirectory(at: dir.appendingPathComponent("StoreBackups"), includingPropertiesForKeys: nil)
        XCTAssertEqual(backups.count, 1)
        let saved = try FileManager.default.contentsOfDirectory(at: backups[0], includingPropertiesForKeys: nil)
        XCTAssertTrue(saved.contains { $0.lastPathComponent == "Stoke.store" })
    }

    func testLosingTheHistoryFileDoesNotLoseThisWeeksPointsBecauseHealthRebuildsThem() async {
        let world = World(start: Cal.date(2026, 1, 7))
        defer { world.tearDown() }
        await world.playDay(.tempo(30))
        for _ in 0..<4 { await world.playDay() }
        let streak = world.store.consecutiveWeeksMet

        // Wipe the SwiftData store entirely (worst case).
        try? world.context.delete(model: WeekHistoryRecord.self)
        try? world.context.delete(model: DayPointsRecord.self)
        try? world.context.delete(model: WeekRecapRecord.self)
        try? world.context.save()
        world.relaunch()
        await world.openApp()

        XCTAssertEqual(world.store.consecutiveWeeksMet, streak, "Streak lives in settings, separate from the history file.")
        XCTAssertEqual(world.store.weeklyTarget, 103)
    }

    // MARK: Deleting

    func testDeleteAllDataLeavesNothingBehind() async {
        let world = World(start: Cal.date(2026, 1, 7))
        defer { world.tearDown() }
        world.store.updateDisplayName("Sam")
        await world.playDay(.tempo(30))
        for _ in 0..<4 { await world.playDay() }
        XCTAssertFalse(world.history().isEmpty)

        world.store.deleteAllLocalData(modelContext: world.context)

        XCTAssertTrue(world.history().isEmpty)
        XCTAssertTrue(world.recaps().isEmpty)
        XCTAssertTrue(world.dayRecords().isEmpty)
        XCTAssertFalse(world.store.onboardingComplete)
        XCTAssertEqual(world.store.harbor.landmarks.count, 0)
        XCTAssertEqual(world.store.harbor.planksLaid, 0)
        XCTAssertEqual(world.store.consecutiveWeeksMet, 0)

        world.relaunch()
        XCTAssertFalse(world.store.onboardingComplete, "Still gone after the app restarts.")
        XCTAssertEqual(world.store.displayName, "")
        XCTAssertEqual(world.store.harbor.completedProjects, [])
    }
}
