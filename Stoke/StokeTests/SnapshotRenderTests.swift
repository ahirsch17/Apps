import SwiftUI
import XCTest
@testable import Stoke

/// Renders key screens to PNG files in the temp folder (and checks they render at all), so design changes
/// can be looked at without running the app. Output: /tmp/stoke-snapshots/
@MainActor
final class SnapshotRenderTests: XCTestCase {
    private func render<V: View>(_ name: String, width: CGFloat = 390, dark: Bool = false, @ViewBuilder _ view: () -> V) throws {
        let framed = view()
            .frame(width: width)
            .padding(.vertical, 16)
            .background(Logbook.paper)
            .environment(\.colorScheme, .light)
        let renderer = ImageRenderer(content: framed)
        renderer.scale = 2
        let image = try XCTUnwrap(renderer.uiImage, "\(name) failed to render")
        let dir = URL(fileURLWithPath: "/tmp/stoke-snapshots", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try XCTUnwrap(image.pngData()).write(to: dir.appendingPathComponent("\(name).png"))
        print("SNAPSHOT \(dir.path)/\(name).png")
    }

    /// For screens that scroll, which `ImageRenderer` leaves blank.
    private func renderScreen<V: View>(_ name: String, size: CGSize = CGSize(width: 393, height: 852), _ view: V) throws {
        // A window without a scene draws nothing.
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(origin: .zero, size: size)
        window.rootViewController = UIHostingController(rootView: view)
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.6))
        let image = UIGraphicsImageRenderer(size: size).image { _ in window.drawHierarchy(in: window.bounds, afterScreenUpdates: true) }
        let dir = URL(fileURLWithPath: "/tmp/stoke-snapshots", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try XCTUnwrap(image.pngData()).write(to: dir.appendingPathComponent("\(name).png"))
        window.isHidden = true
    }

    func testRenderBandScreens() throws {
        let garmin = SimBand("Forerunner 265"), whoop = SimBand("WHOOP 4C0123456")
        let world = BandWorld(garmin, whoop)
        defer { world.tearDown() }
        try renderScreen("band-picker-empty", BandPickerSheet(monitor: world.monitor))
        world.pair(garmin)
        garmin.broadcasting = false
        world.pass(40)
        world.monitor.startScanning()
        world.pass(3)
        try renderScreen("band-picker-silent", BandPickerSheet(monitor: world.monitor))
        try render("no-watch-start") {
            VStack(spacing: 24) {
                GoLiveCard(starting: false, bandName: nil, hasWatch: false, message: nil, onWatch: {}, onBand: {})
                GoLiveCard(starting: false, bandName: "Forerunner 265", hasWatch: false, message: nil, onWatch: {}, onBand: {})
                HealthWarningBanner(problem: .stale(lastSample: Date()), device: .garmin) {}
            }
            .padding(.horizontal, 20)
        }
        try renderScreen("health-help-garmin", HealthHelpSheet(problem: .stale(lastSample: Date().addingTimeInterval(-3 * 86_400)), device: .garmin, onStartWatch: nil, onFullCheck: {}))
    }

    private var week: [Date] {
        // Sun-Sat of the current calendar week.
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let sunday = WeekPeriod.startOfWeekSunday(containing: today, calendar: cal)
        return (0..<7).map { cal.date(byAdding: .day, value: $0, to: sunday)! }
    }


    func testRenderHomeCardsIdle() throws {
        let harbor = HarborState.compute(closedWeeks: [HarborWeek(points: 120, met: true)], currentWeekPoints: 64, currentWeekMet: false)
        try render("home-cards-idle", dark: true) {
            VStack(spacing: 16) {
                HealthWarningBanner(problem: .watchHeartRatePaused(lastSample: nil, latestSteps: Date())) {}
                WeekProgressRingView(actualFraction: 0.62, paceDisplayFraction: 0.5, weekPoints: 64, periodTarget: 104)
                    .frame(width: 230, height: 230)
                SessionRecapCard(minutes: 32, points: 48, remaining: 27, nextLandmark: "windmill", onDone: {})
                GoLiveCard(starting: false, bandName: nil, message: nil, onWatch: {}, onBand: {})
                HarborCard(harbor: harbor, showsScene: false) {}
            }
            .padding(.horizontal, 20)
        }
    }

    func testRenderLiveCard() throws {
        let summary = LiveSessionSummary(bpm: 142, band: .tempo, pointsPerMinute: 2, sessionMinutes: 23, sessionPoints: 41)
        try render("home-live-card", dark: true) {
            LiveSessionCard(summary: summary, sourceLabel: "Apple Watch", weekPoints: 153, periodTarget: 180, nextPointFraction: 0.4, waiting: false)
                .padding(.horizontal, 20)
        }
    }

    func testRenderHealthHelpSheet() throws {
        try render("health-help-sheet", dark: true) {
            HealthHelpSheet(problem: .watchHeartRatePaused(lastSample: nil, latestSteps: Date()), onStartWatch: {}, onFullCheck: {})
                .frame(height: 760)
        }
    }

    func testRenderFounderPick() throws {
        try render("founder-pick", dark: true) {
            FounderPickView(isExistingPlayer: false, scrolls: false) { _ in }
                .frame(height: 844)
        }
    }

    func testRenderChestOpening() throws {
        let chest = HarborChest.make(.weeklyGoal, 0, 20_261_212, "snapshot")
        try render("chest-opening", dark: true) {
            ChestOpenView(chests: [chest], allChests: [chest], startOpen: true, onOpened: { _ in }, onDone: {})
                .frame(height: 844)
        }
        let closed = HarborChest.make(.zone, 0, 20_261_212, "snapshot")
        try render("chest-closed", dark: true) {
            ChestOpenView(chests: [closed, chest], allChests: [closed, chest], onOpened: { _ in }, onDone: {})
                .frame(height: 844)
        }
    }

    func testRenderQuestsAndCollection() throws {
        let weeks = (0..<6).map { HarborWeek(points: 120, met: true, key: 20_261_000 + $0, activity: HarborActivity(zoneMinutes: 150)) }
        let harbor = HarborState.compute(
            closedWeeks: weeks, currentWeekPoints: 40, currentWeekMet: false, currentWeekKey: 20_261_212,
            currentActivity: HarborActivity(zoneMinutes: 70, intervalSessions: 2, longEasySessions: 1, strengthSessions: 0),
            founder: .builder, playerID: "snapshot"
        )
        try render("home-chests-quests", dark: true) {
            VStack(spacing: 16) {
                ChestsCard(pending: 3, collection: harbor.collection, onOpen: {}, onCollection: {})
                SideQuestsCard(quests: harbor.quests)
            }
            .padding(.horizontal, 20)
        }
        try render("collection", dark: true) {
            CollectionView(collection: harbor.collection).frame(height: 1400)
        }
    }

    func testRenderLandmarkReveal() throws {
        let harbor = HarborState.compute(closedWeeks: [], currentWeekPoints: 120, currentWeekMet: true)
        try render("landmark-reveal", dark: true) {
            LandmarkRevealView(landmark: harbor.landmarks[0], harbor: harbor) {}
                .frame(height: 520)
        }
    }

    func testRenderIntro() throws {
        for beat in 0..<StokeIntroView.beatCount {
            try render("intro-\(beat)") {
                StokeIntroView(startBeat: beat) {}.frame(height: 700)
            }
        }
    }

    func testRenderEmberRow() throws {
        let cal = Calendar.current
        let days = week
        let today = cal.startOfDay(for: Date())
        var points: [Date: Double] = [:]
        // Varied day sizes so the snapshot shows small / medium / blowout flames.
        for (i, d) in days.enumerated() {
            let start = cal.startOfDay(for: d)
            guard start <= today else { continue }
            switch i {
            case 0: points[start] = 8
            case 1: break // orange, no flame
            case 2: points[start] = 22
            case 3: points[start] = 55
            default: points[start] = 12
            }
        }
        try render("ember-row") {
            EmberWeekView(dates: days, pointsByDay: points, periodTarget: 70).padding(.horizontal, 24)
        }
    }

    func testRenderRing() throws {
        try render("ring") {
            WeekProgressRingView(
                actualFraction: 0.62, paceDisplayFraction: 0.5,
                weekPoints: 64, periodTarget: 104
            )
        }
    }

    func testRenderRingGoalMetLooksComplete() throws {
        try render("ring-goal-met") {
            WeekProgressRingView(
                actualFraction: 95.0 / 70.0, paceDisplayFraction: 0.4,
                weekPoints: 95, periodTarget: 70
            )
        }
    }

    func testRenderRingOverGoal() throws {
        try render("ring-over-goal", dark: true) {
            WeekProgressRingView(
                actualFraction: 1.38, paceDisplayFraction: 0.71,
                weekPoints: 143, periodTarget: 104
            )
        }
    }

    func testRenderRingEmptyStart() throws {
        try render("ring-empty") {
            WeekProgressRingView(actualFraction: 0, paceDisplayFraction: 0.14, weekPoints: 0, periodTarget: 104)
        }
    }

    func testRenderShareCard() throws {
        let payload = StokeSharePayload(
            displayName: "Alex", weekNumber: 6, earned: 118, target: 104, percent: 113, streak: 5,
            dateRange: "Nov 23 - Nov 29", periodEndDay: Date(), issuedAt: Date(),
            harborBuilds: 5, harborLandmarks: 3, litDays: [true, true, false, true, true, true, false],
            dayLetters: ["S", "M", "T", "W", "T", "F", "S"], earnedFraction: 118.0 / 104.0
        )
        try render("share-card") { StokeShareCardView(payload: payload) }
    }

    func testRenderFamilySheet() throws {
        let defaults = UserDefaults(suiteName: "stoke.tests.render.\(UUID().uuidString)")!
        let store = ProgramStore(defaults: defaults, health: FakeHealth(), sendsPaceNudges: false)
        store.completeOnboarding(age: 30, gender: .woman, activity: .sedentary, weeklyTarget: 100, displayName: "Alex")
        let end = Calendar.current.startOfDay(for: store.currentPeriod.end).timeIntervalSince1970
        func friend(_ id: String, _ name: String, _ pct: Int, streak: Int, lit: Int, b: Int, sent: Double) -> FamilySnapshot {
            FamilySnapshot(id: id, name: name, percent: pct, earned: pct, target: 100, streak: streak, weekNumber: 9,
                           weekEnd: end, litDays: lit, days: 7, buildings: b, sentAt: sent)
        }
        let now = Date().timeIntervalSince1970
        store.family.add(friend("m", "Maya", 112, streak: 6, lit: 6, b: 8, sent: now - 3600))
        store.family.add(friend("d", "Dad", 64, streak: 0, lit: 3, b: 3, sent: now - 86400))
        store.family.add(FamilySnapshot(id: "g", name: "Grandma", percent: 100, earned: 100, target: 100, streak: 2, weekNumber: 3,
                                        weekEnd: end - 7 * 86400, litDays: 5, days: 7, buildings: 2, sentAt: now - 6 * 86400))
        try render("family-sheet", width: 390) {
            FamilyBoardContent().padding(.horizontal, 20).environment(store)
        }
    }
}
