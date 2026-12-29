import Foundation
import Observation
import WatchConnectivity

/// One line of the "Check my setup" report.
struct SetupCheckItem: Identifiable, Equatable {
    enum Status: Equatable {
        case good, info, warning, problem
    }

    let id: String
    let title: String
    let detail: String
    let status: Status
    /// What to do about it. Empty when nothing is wrong.
    let steps: [String]
}

struct SetupCheckReport: Equatable {
    let items: [SetupCheckItem]
    /// What recorded the newest heart rate, if Health could say.
    var device: HealthDevice?

    var verdict: SetupCheckItem.Status {
        if items.contains(where: { $0.status == .problem }) { return .problem }
        if items.contains(where: { $0.status == .warning }) { return .warning }
        return .good
    }

    var summary: String {
        switch verdict {
        case .problem: return "Something is stopping your workouts from counting."
        case .warning: return "Mostly working, with something to look at."
        case .good, .info: return "Everything Stoke needs is arriving."
        }
    }
}

/// Answers "will my workout actually count?" before (and after) you rely on it. Pure logic over `HealthDataSource`,
/// so the exact same checks run on a phone and in the simulated tests.
@MainActor
enum SetupCheck {
    /// Readings in the last few hours: this many means a real workout was recorded, fewer means spot checks.
    static let workoutLikeReadings = 20
    static let recentWindow: TimeInterval = 3 * 3600
    static let liveWindow: TimeInterval = 30 * 60

    /// A paired Watch without the Stoke app. Health can still record a workout.
    static func watchAppItem(paired: Bool, installed: Bool) -> SetupCheckItem? {
        guard paired else { return nil }
        if installed {
            return SetupCheckItem(
                id: "watchApp", title: "Stoke is on your Watch",
                detail: "Start workout can open the Stoke Watch app.",
                status: .good, steps: []
            )
        }
        return SetupCheckItem(
            id: "watchApp", title: "Stoke isn't on your Watch",
            detail: "Your Watch is paired, and the Stoke Watch app is not installed. Workouts can still count from Apple Health.",
            status: .warning,
            steps: watchInstallSteps
        )
    }

    /// What to try when the Watch app cannot install Stoke.
    static let watchInstallSteps = [
        "Open the Watch app on this iPhone, find Stoke under Available Apps, and tap Install",
        "If it says the app cannot be installed at this time, update the Watch first: on the Watch, open Settings, then General, then Software Update",
        "If the Watch is already updated, keep it nearby and unlocked, turn Bluetooth off and back on for the iPhone and the Watch, then tap Install again",
    ]

    static func run(health: any HealthDataSource, now: Date) async -> SetupCheckReport {
        var items: [SetupCheckItem] = []

        var latest: Date?
        var readFailed = false
        do { latest = try await health.latestHeartRateSampleDate() } catch { readFailed = true }

        if readFailed {
            items.append(SetupCheckItem(
                id: "health", title: "Can't read Apple Health",
                detail: "Stoke couldn't get an answer from Health. This usually means the phone is locked or Health is busy.",
                status: .problem,
                steps: ["Unlock your iPhone and keep Stoke open", "Open the Health app once, then come back", "Tap Check again"]
            ))
            return SetupCheckReport(items: items)
        }

        let stepsDate = try? await health.latestStepSampleDate()
        let stepsFresh = stepsDate.map { now.timeIntervalSince($0) <= HealthProblem.stepsFreshLimit } ?? false

        guard let latest else {
            if stepsFresh, let stepsDate {
                items.append(SetupCheckItem(
                    id: "health", title: "Watch heart rate is paused",
                    detail: "No heart rate in Health, but steps are still arriving from your Watch. Background heart rate measuring is off — not a Stoke permission issue.",
                    status: .problem,
                    steps: Self.watchHeartRateFixSteps
                ))
                items.append(SetupCheckItem(
                    id: "fresh", title: "Steps are flowing",
                    detail: "Newest steps: \(ago(now.timeIntervalSince(stepsDate))).",
                    status: .good, steps: []
                ))
            } else {
                items.append(SetupCheckItem(
                    id: "health", title: "No heart rate in Health",
                    detail: "Stoke can't see any heart rate. Either access is off, or your Watch or band has never sent any.",
                    status: .problem,
                    steps: [
                        "Open Health, tap your picture, then Apps, then Stoke, then Turn On All",
                        "Apple Watch: check it's connected in the Watch app, then open Heart Rate on it once",
                        "Garmin, Whoop, Hume or another band: turn on Apple Health in its app, then open that app so it syncs",
                    ]
                ))
            }
            items.append(await workoutItem(health: health, now: now))
            return SetupCheckReport(items: items)
        }

        items.append(SetupCheckItem(
            id: "health", title: "Stoke can read your heart rate",
            detail: "Apple Health is connected.", status: .good, steps: []
        ))
        let device = await health.latestHeartRateDevice()
        if let device, device != .appleWatch {
            items.append(bandItem(device, latest: latest, now: now))
        } else {
            items.append(freshnessItem(latest: latest, now: now, stepsDate: stepsDate))
            items.append(await recordingItem(health: health, now: now))
        }
        items.append(await workoutItem(health: health, now: now))
        return SetupCheckReport(items: items, device: device)
    }

    private static let watchHeartRateFixSteps = [
        "Watch Control Center → turn OFF Low Power Mode",
        "Watch app → Passcode → Wrist Detection ON",
        "Watch app → Privacy → Heart Rate and Fitness Tracking ON",
        "Open Heart Rate on the Watch once to wake the sensor, then wear it normally",
    ]

    // MARK: Pieces

    /// Bands reach Health in batches, when their app syncs, so hours of quiet is normal and a steady stream isn't expected.
    private static func bandItem(_ device: HealthDevice, latest: Date, now: Date) -> SetupCheckItem {
        let age = now.timeIntervalSince(latest)
        guard age > HealthProblem.quietLimit else {
            return SetupCheckItem(
                id: "fresh", title: "Your \(device.name) is reaching Stoke",
                detail: "Newest reading: \(ago(age)). If you just worked out, open \(device.appName) so it syncs.",
                status: .good, steps: []
            )
        }
        return SetupCheckItem(
            id: "fresh", title: "Your \(device.name) hasn't synced lately",
            detail: "The newest heart rate in Health is from \(latest.formatted(.dateTime.month(.abbreviated).day())).",
            status: .problem, steps: device.syncSteps
        )
    }

    private static func freshnessItem(latest: Date, now: Date, stepsDate: Date?) -> SetupCheckItem {
        let age = now.timeIntervalSince(latest)
        if age <= liveWindow {
            return SetupCheckItem(
                id: "fresh", title: "Your Watch is sending heart rate",
                detail: "Newest reading: \(ago(age)).", status: .good, steps: []
            )
        }
        if age <= HealthProblem.quietLimit {
            return SetupCheckItem(
                id: "fresh", title: "Newest reading: \(ago(age))",
                detail: "That's normal if you haven't been wearing your Watch. Run the live test to be sure it's recording right now.",
                status: .warning, steps: []
            )
        }
        let date = latest.formatted(.dateTime.month(.abbreviated).day())
        if let stepsDate, now.timeIntervalSince(stepsDate) <= HealthProblem.stepsFreshLimit {
            return SetupCheckItem(
                id: "fresh", title: "Watch heart rate is paused",
                detail: "Newest heart rate is from \(date), but steps are still arriving — the Watch is connected. Background heart rate measuring is off (usually Low Power Mode).",
                status: .problem,
                steps: watchHeartRateFixSteps
            )
        }
        return SetupCheckItem(
            id: "fresh", title: "Your Watch isn't sending heart rate",
            detail: "The newest heart rate in Health is from \(date). Nothing newer has reached this iPhone.",
            status: .problem,
            steps: [
                "Open the Watch app and check your Watch shows as connected",
                "On the Watch, turn OFF Low Power Mode, then open Heart Rate once",
                "Watch app → Privacy → Heart Rate and Fitness Tracking ON",
            ]
        )
    }

    private static func recordingItem(health: any HealthDataSource, now: Date) async -> SetupCheckItem {
        let readings = (try? await health.heartRateReadings(from: now.addingTimeInterval(-recentWindow), to: now)) ?? []
        if readings.count >= workoutLikeReadings {
            return SetupCheckItem(
                id: "recording", title: "Recording like a workout",
                detail: "\(readings.count) readings in the last 3 hours, the steady stream a real workout makes.",
                status: .good, steps: []
            )
        }
        if readings.isEmpty {
            return SetupCheckItem(
                id: "recording", title: "Nothing in the last 3 hours",
                detail: "Normal if you haven't been wearing your Watch. If you just trained, it didn't record it.",
                status: .info, steps: []
            )
        }
        return SetupCheckItem(
            id: "recording", title: "Only occasional readings",
            detail: "\(readings.count) spot reading\(readings.count == 1 ? "" : "s") in the last 3 hours. A workout records every few seconds, so if you just trained, the Watch didn't record it.",
            status: .warning,
            steps: [
                "Start a workout on the Watch before you begin (for weights, Traditional Strength Training) and end it when you finish",
                "Wear the Watch snug, a finger-width above your wrist bone",
                "In the Watch app, make sure Privacy shows Heart Rate and Fitness Tracking on",
            ]
        )
    }

    private static func workoutItem(health: any HealthDataSource, now: Date) async -> SetupCheckItem {
        let start = now.addingTimeInterval(-30 * 86_400)
        do {
            let lifts = try await health.strengthSessions(from: start, to: now)
            if lifts.isEmpty {
                return SetupCheckItem(
                    id: "workouts", title: "Lifting credit is ready",
                    detail: "No strength workouts in the last 30 days. If you've lifted and see none, turn on Workouts for Stoke in Health, Apps.",
                    status: .info, steps: []
                )
            }
            return SetupCheckItem(
                id: "workouts", title: "Lifting credit works",
                detail: "Found \(lifts.count) strength workout\(lifts.count == 1 ? "" : "s") in the last 30 days.",
                status: .good, steps: []
            )
        } catch {
            return SetupCheckItem(
                id: "workouts", title: "Lifting credit is off",
                detail: "Stoke can't read your workouts, so lifting counts only through heart rate.",
                status: .warning,
                steps: ["Open Health, tap your picture, then Apps, then Stoke, and turn on Workouts"]
            )
        }
    }

    // MARK: Live test

    /// Waits for a heart-rate reading newer than `start`: the "take a reading on your Watch" test.
    /// Polls instead of waiting on a notification, so it also works if the app isn't woken by Health.
    static func waitForReading(
        health: any HealthDataSource,
        since start: Date,
        timeout: TimeInterval = 120,
        pollEvery: TimeInterval = 3,
        now: () -> Date,
        sleep: (TimeInterval) async -> Void,
        onTick: ((TimeInterval) -> Void)? = nil
    ) async -> HeartRateReading? {
        while now().timeIntervalSince(start) < timeout {
            onTick?(max(timeout - now().timeIntervalSince(start), 0))
            if let readings = try? await health.heartRateReadings(from: start, to: now()),
               let newest = readings.filter({ $0.end >= start }).max(by: { $0.start < $1.start }) {
                return newest
            }
            await sleep(pollEvery)
        }
        return nil
    }

    static func ago(_ seconds: TimeInterval) -> String {
        let s = max(Int(seconds), 0)
        if s < 90 { return "just now" }
        if s < 3600 { return "\(s / 60) min ago" }
        if s < 86_400 { return "\(s / 3600) hr ago" }
        return "\(s / 86_400) days ago"
    }
}

/// Drives the setup-check screen.
@Observable
@MainActor
final class SetupCheckModel {
    enum LiveTest: Equatable {
        case idle
        case waiting(secondsLeft: Int)
        case success(bpm: Int, age: String)
        case failed
    }

    private(set) var report: SetupCheckReport?
    private(set) var isChecking = false
    private(set) var liveTest: LiveTest = .idle

    private let health: any HealthDataSource
    /// A band connected on Home counts for the live test, though Health hasn't heard from it yet.
    private let liveHealth: any HealthDataSource
    private let clock: () -> Date
    private let sleep: (TimeInterval) async -> Void

    init(
        health: (any HealthDataSource)? = nil,
        clock: @escaping () -> Date = { Date() },
        sleep: @escaping (TimeInterval) async -> Void = { try? await Task.sleep(for: .seconds($0)) }
    ) {
        self.health = health ?? HealthKitService.shared
        self.liveHealth = health ?? LiveMergedHealthSource(health: HealthKitService.shared, live: .shared)
        self.clock = clock
        self.sleep = sleep
    }

    func runCheck() async {
        isChecking = true
        defer { isChecking = false }
        var report = await SetupCheck.run(health: health, now: clock())
        if let item = await watchAppItem() {
            report = SetupCheckReport(items: report.items + [item], device: report.device)
        }
        self.report = report
    }

    /// Nil when this iPhone has no paired Watch, or Watch Connectivity has not answered yet.
    private func watchAppItem() async -> SetupCheckItem? {
        guard WCSession.isSupported() else { return nil }
        let session = WCSession.default
        if session.activationState != .activated {
            session.activate()
            for _ in 0..<15 where session.activationState != .activated {
                await sleep(0.2)
            }
        }
        guard session.activationState == .activated else { return nil }
        return SetupCheck.watchAppItem(
            paired: session.isPaired,
            installed: session.isWatchAppInstalled
        )
    }

    func runLiveTest(timeout: TimeInterval = 120) async {
        let start = clock()
        liveTest = .waiting(secondsLeft: Int(timeout))
        let reading = await SetupCheck.waitForReading(
            health: liveHealth, since: start, timeout: timeout,
            now: clock, sleep: sleep,
            onTick: { [weak self] left in self?.liveTest = .waiting(secondsLeft: Int(left.rounded(.up))) }
        )
        if let reading {
            liveTest = .success(bpm: Int(reading.bpm.rounded()), age: SetupCheck.ago(clock().timeIntervalSince(reading.end)))
        } else {
            liveTest = .failed
        }
    }

    func cancelLiveTest() { liveTest = .idle }
}
