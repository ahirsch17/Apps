import HealthKit
import SwiftData
import UIKit
import XCTest
@testable import Stoke

/// What a first-time player and an App Reviewer meet: the legal pages, the age gate, deleting everything, and no Health data.
@MainActor
final class ReleaseReadinessTests: XCTestCase {
    private let sunday = Cal.date(2026, 1, 4)

    // MARK: Legal

    func testLegalDocumentsAreBundledAndFinished() throws {
        for document in LegalDocument.allCases {
            let text = try XCTUnwrap(document.text(), "\(document.title) must be readable offline.")
            XCTAssertTrue(text.contains("Hirsch Engineering, LLC"))
            XCTAssertTrue(text.contains(StokeLegal.contactEmail))
            XCTAssertTrue(text.contains("December 28, 2026"))
            XCTAssertTrue(text.contains("18"))
            XCTAssertFalse(text.contains("["), "No bracketed placeholders.")
            XCTAssertFalse(text.contains("DRAFT"))
            let blocks = LegalDocument.blocks(text)
            XCTAssertEqual(blocks.first, .title("Stoke \(document.title)"))
            XCTAssertGreaterThan(blocks.count, 20)
        }
        XCTAssertTrue(try XCTUnwrap(LegalDocument.terms.text()).contains("Virginia"))
        let privacy = try XCTUnwrap(LegalDocument.privacy.text())
        XCTAssertTrue(privacy.contains("Delete all Stoke data"))
        XCTAssertTrue(privacy.contains("recovery copies"))
    }

    func testBundledDocumentsMatchTheDocsFolder() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        for document in LegalDocument.allCases {
            let source = try String(contentsOf: root.appendingPathComponent("docs/\(document.rawValue).md"), encoding: .utf8)
            XCTAssertEqual(document.text(), source)
        }
    }

    func testHealthDisclosureAndCredits() {
        for text in [MedicalDisclaimer.short, MedicalDisclaimer.text] {
            XCTAssertTrue(text.contains("not medical advice"))
            XCTAssertTrue(text.contains("Check with a doctor before starting a new exercise program"))
        }
        XCTAssertTrue(StokeLegal.healthKitNote.contains("HealthKit"))
        XCTAssertTrue(StokeLegal.trademarkNote.contains("not affiliated"))
        XCTAssertNotNil(Bundle.main.url(forResource: "Rubik-OFL", withExtension: "txt"))
        XCTAssertNotNil(Bundle.main.url(forResource: "LilitaOne-OFL", withExtension: "txt"))
        Logbook.register()
        XCTAssertNotNil(UIFont(name: Logbook.displayFace, size: 20))
        XCTAssertTrue(LegalDocument.terms.text()?.contains("Lilita One") == true)
        XCTAssertEqual(StokeLegal.privacyURL.scheme, "https")
        XCTAssertEqual(StokeLegal.supportURL.scheme, "https")
    }

    // MARK: Age gate

    func testZoneRangesInSettingsHaveNoGaps() {
        for resting in [nil, 60.0] {
            let ranges = HeartRateZones.compute(age: 35, gender: .woman, restingHeartRate: resting).zoneDescriptions
                .map { $0.range.split(separator: "-").compactMap { Int($0) } }
            for (lower, upper) in zip(ranges, ranges.dropFirst()) {
                XCTAssertEqual(lower.last, upper.first)
            }
        }
    }

    func testOnlyAdultsCanFinishOnboarding() {
        let world = World(start: sunday, onboard: false)
        defer { world.tearDown() }
        XCTAssertFalse(StokeLegal.allows(age: 17))
        XCTAssertTrue(StokeLegal.allows(age: 18))
        world.store.completeOnboarding(age: 17, gender: .woman, activity: .sedentary, weeklyTarget: 80)
        XCTAssertFalse(world.store.onboardingComplete)
        world.store.completeOnboarding(age: 18, gender: .woman, activity: .sedentary, weeklyTarget: 80)
        XCTAssertTrue(world.store.onboardingComplete)
    }

    // MARK: Release configuration

    func testReleaseConfiguration() throws {
        let info = try XCTUnwrap(Bundle.main.infoDictionary)
        XCTAssertEqual(info["CFBundleShortVersionString"] as? String, "1.0")
        XCTAssertGreaterThan(Int(info["CFBundleVersion"] as? String ?? "") ?? 0, 2)
        XCTAssertEqual(info["ITSAppUsesNonExemptEncryption"] as? Bool, false)
        XCTAssertEqual(info["UIBackgroundModes"] as? [String], ["bluetooth-central"])
        XCTAssertNil(info["CFBundleURLTypes"])

        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let manifest = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        XCTAssertEqual(manifest["NSPrivacyTracking"] as? Bool, false)
        XCTAssertEqual((manifest["NSPrivacyCollectedDataTypes"] as? [Any])?.count, 0)
        let apis = try XCTUnwrap(manifest["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        XCTAssertEqual(apis.compactMap { $0["NSPrivacyAccessedAPIType"] as? String }, ["NSPrivacyAccessedAPICategoryUserDefaults"])
    }

    func testOnlyUsedHealthTypesAreRequested() {
        XCTAssertEqual(HealthKitService.allReadableTypes, [
            HKQuantityType(.heartRate), HKQuantityType(.restingHeartRate), HKQuantityType(.stepCount), HKObjectType.workoutType(),
        ])
    }

    // MARK: Deleting

    func testDeleteAllRemovesEveryRecoveryCopyAndLiveReading() async throws {
        let world = World(start: sunday)
        defer { world.tearDown() }
        world.store.chooseFounder(.fisher)
        for _ in 0..<9 { await world.playDay(.tempo(30)) }
        world.appBuild = "1.0-2"
        world.relaunch()
        await world.playDay(.tempo(20))
        await world.streamLive(minutes: 2, bpm: Effort.tempo)
        world.live.persist()

        let saves = world.directory.appendingPathComponent("Saves")
        let copies = Set(try FileManager.default.contentsOfDirectory(atPath: saves.path))
        XCTAssertTrue(copies.isSuperset(of: ["latest.json", "previous.json", "before-update.json", "island.json"]), "\(copies)")
        let broken = world.directory.appendingPathComponent("StoreBackups/old")
        try FileManager.default.createDirectory(at: broken, withIntermediateDirectories: true)
        try Data("old".utf8).write(to: broken.appendingPathComponent("default.store"))
        world.defaults.set(Data("x".utf8), forKey: "harbor.activityLedger.unreadable")

        world.store.deleteAllLocalData(modelContext: world.context)

        XCTAssertFalse(FileManager.default.fileExists(atPath: saves.path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: world.directory.appendingPathComponent("StoreBackups").path))
        XCTAssertNil(world.defaults.object(forKey: "harbor.activityLedger.unreadable"))
        XCTAssertTrue(world.live.samples.isEmpty)
        XCTAssertNil(world.live.sessionStartedAt)
        XCTAssertFalse(FileManager.default.fileExists(atPath: world.directory.appendingPathComponent("Live.json").path))

        // Nothing that was still scheduled writes it back.
        await world.openApp()
        await world.store.refreshLive(modelContext: world.context)
        world.store.saveEverything(modelContext: world.context)
        XCTAssertTrue(world.dayRecords().isEmpty)
        XCTAssertFalse(FileManager.default.fileExists(atPath: saves.path))

        world.relaunch()
        XCTAssertFalse(world.store.onboardingComplete)
        XCTAssertTrue(world.live.samples.isEmpty)
        XCTAssertTrue(world.history().isEmpty)
    }

    func testDeletingDuringARefreshStaysDeleted() async {
        let world = World(start: sunday)
        defer { world.tearDown() }
        await world.playDay(.tempo(30))
        world.health.resting = [60]
        world.health.stall = true
        let refresh = Task { await world.openApp() }
        while !world.health.isStalled { await Task.yield() }
        world.store.deleteAllLocalData(modelContext: world.context)
        world.health.release()
        await refresh.value

        XCTAssertFalse(world.store.onboardingComplete)
        XCTAssertTrue(world.dayRecords().isEmpty)
        XCTAssertNil(world.defaults.object(forKey: "restingHeartRateBpm"))
        XCTAssertNil(world.defaults.object(forKey: "harbor.cache"))
        XCTAssertFalse(FileManager.default.fileExists(atPath: world.directory.appendingPathComponent("Saves").path))
    }

    func testWatchErasureIsNotMistakenForAProfile() {
        XCTAssertTrue(WatchProfile.isErased(WatchProfile.erased))
        XCTAssertNil(WatchProfile(dictionary: WatchProfile.erased))
        let profile = WatchProfile(age: 30, gender: .man, restingHeartRate: nil, weekPoints: 0, weekTarget: 80, weekEnds: sunday)
        XCTAssertFalse(WatchProfile.isErased(profile.dictionary))
    }

    // MARK: No Health data

    func testANewPlayerWithNoHealthDataGetsAWorkingIsland() async {
        let world = World(start: sunday, onboard: false)
        defer { world.tearDown() }
        world.health.returnsNothing = true

        let assessment = HealthDataAssessment.analyze(dailyPoints: [sunday: 0], daysQueried: 14)
        XCTAssertNotNil(assessment.onboardingNotice)
        let goal = OnboardingCalibrator.suggestedWeeklyTarget(age: 35, activityLevel: .sedentary, healthDailyAverages: [0], healthDataReliable: assessment.isReliable)
        XCTAssertEqual(goal, OnboardingCalibrator.startingTarget(age: 35, activityLevel: .sedentary))
        let problem = await world.health.heartRateProblem(now: sunday)
        XCTAssertEqual(problem, .nothingAtAll)

        world.store.completeOnboarding(age: 35, gender: .woman, activity: .sedentary, weeklyTarget: goal)
        world.store.chooseFounder(.builder, freshStart: true)
        await world.openApp()

        XCTAssertEqual(world.store.healthProblem, .nothingAtAll)
        XCTAssertNil(world.store.refreshError)
        XCTAssertNotNil(world.store.lastRefreshed)
        XCTAssertEqual(world.store.weekPoints, 0)
        XCTAssertGreaterThan(world.store.periodTarget, 0)
        XCTAssertTrue(world.store.harbor.isCampStage)
        XCTAssertFalse(world.store.harbor.story.line.isEmpty)
        XCTAssertFalse(world.store.milestones().isEmpty)
        XCTAssertNotNil(world.store.harbor.visitor)

        // Weeks without any data are paused, never missed.
        world.moveClock(to: Cal.addDays(15, to: sunday))
        await world.openApp()
        XCTAssertTrue(world.history().isEmpty)
        XCTAssertEqual(world.store.harbor.sharks, 0)
        XCTAssertEqual(world.store.weekNumber, 1)
    }

    func testDeniedHealthPermissionStillOpensAndExplains() async {
        let world = World(start: sunday)
        defer { world.tearDown() }
        world.health.authError = HealthKitError.unavailable
        world.health.readError = HealthKitError.unavailable
        world.store.chooseFounder(.ranger, freshStart: true)
        await world.openApp()

        XCTAssertEqual(world.store.healthProblem, .nothingAtAll)
        XCTAssertNotNil(world.store.lastRefreshed)
        XCTAssertTrue(world.store.harbor.isCampStage)
        XCTAssertFalse(HealthHelpSheet.explanation(.nothingAtAll).isEmpty)
        XCTAssertFalse(HealthAccessHelpCard(problem: .nothingAtAll).steps.isEmpty)
        let report = await SetupCheck.run(health: world.health, now: sunday)
        XCTAssertEqual(report.verdict, .problem)
    }

    func testABandStillEarnsPointsWhenHealthIsDenied() async {
        let world = World(start: sunday)
        defer { world.tearDown() }
        world.health.returnsNothing = true
        world.store.chooseFounder(.fisher, freshStart: true)
        await world.openApp()
        await world.streamLive(minutes: 10, bpm: Effort.tempo, source: .bluetooth(name: "Strap"))
        XCTAssertGreaterThan(world.store.weekPoints, 10)
        await world.openApp()
        XCTAssertNil(world.store.healthProblem)
    }
}
