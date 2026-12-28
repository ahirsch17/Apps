import Foundation
import HealthKit
import Observation
import WatchConnectivity

/// The iPhone end of the Stoke Watch app.
///
/// The Watch runs a workout session, which keeps its heart-rate sensor reading every few seconds, and streams each
/// reading here two ways: workout mirroring (iOS 17+, which also wakes Stoke in the background) and
/// WatchConnectivity messages while the phone app is reachable. Both carry the same timestamped samples, and the hub
/// keeps only the first copy of each.
@Observable
@MainActor
final class WatchLiveLink: NSObject {
    static let shared = WatchLiveLink(hub: .shared)

    enum StartResult: Equatable {
        case started
        case watchAppMissing
        case failed(String)
    }

    /// iOS takes a moment after launch to say, so it starts from last time's answer and the start button doesn't change
    /// under anyone's thumb.
    private(set) var isPaired = UserDefaults.standard.object(forKey: WatchLiveLink.pairedKey) as? Bool ?? true
    private static let pairedKey = "live.watchPaired"
    private(set) var isWatchAppInstalled = false
    private(set) var lastStartError: String?

    private let hub: LiveHeartRateHub
    private let healthStore = HKHealthStore()
    private var mirroredSession: HKWorkoutSession?
    private var lastProfile: WatchProfile?

    init(hub: LiveHeartRateHub) {
        self.hub = hub
        super.init()
    }

    /// Call at launch. Mirroring can start the app in the background, and the handler must already be set.
    func activate() {
        if HKHealthStore.isHealthDataAvailable() {
            healthStore.workoutSessionMirroringStartHandler = { [weak self] session in
                Task { @MainActor in self?.adopt(session) }
            }
        }
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    /// Opens the Stoke Watch app straight into a live session. The Watch must be nearby and unlocked.
    func startWatchSession() async -> StartResult {
        refreshPairing()
        guard isWatchAppInstalled else { return .watchAppMissing }
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .mixedCardio
        configuration.locationType = .indoor
        do {
            try await healthStore.startWatchApp(toHandle: configuration)
            lastStartError = nil
            return .started
        } catch {
            lastStartError = error.localizedDescription
            return .failed(error.localizedDescription)
        }
    }

    func stopWatchSession() {
        let stop = LiveHeartRateMessage.ended(at: Date())
        if let mirroredSession, let data = stop.encoded() {
            Task { try? await mirroredSession.sendToRemoteWorkoutSession(data: data) }
        }
        if WCSession.isSupported(), WCSession.default.activationState == .activated {
            if WCSession.default.isReachable {
                WCSession.default.sendMessage(stop.dictionary, replyHandler: nil)
            } else if isWatchAppInstalled {
                // Delivered when the Watch is next in range. It carries its own time, so it can't stop a later session.
                WCSession.default.transferUserInfo(stop.dictionary)
            }
        }
        hub.endSession()
    }

    /// Gives the Watch what it needs to show zones and points. Sent only when something on it changed.
    func sendProfile(from store: ProgramStore) {
        guard store.onboardingComplete, WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated, session.isWatchAppInstalled else { return }
        let profile = WatchProfile(
            age: store.age,
            gender: store.gender,
            restingHeartRate: store.restingHeartRateBpm,
            weekPoints: Int(store.weekPoints.rounded(.down)),
            weekTarget: store.periodTarget,
            weekEnds: Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: store.currentPeriod.end)) ?? store.currentPeriod.end,
            milestones: store.milestones()
        )
        guard profile != lastProfile else { return }
        do {
            try session.updateApplicationContext(profile.dictionary)
            lastProfile = profile
        } catch {
            // Tried again on the next refresh.
        }
    }

    /// Ends any session and tells the Watch to forget the profile it was given.
    func eraseProfile() {
        if hub.sessionStartedAt != nil || mirroredSession != nil { stopWatchSession() }
        lastProfile = nil
        lastStartError = nil
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated, session.isWatchAppInstalled else { return }
        try? session.updateApplicationContext(WatchProfile.erased)
    }

    private func refreshPairing() {
        guard WCSession.isSupported(), WCSession.default.activationState == .activated else { return }
        isPaired = WCSession.default.isPaired
        UserDefaults.standard.set(isPaired, forKey: Self.pairedKey)
        isWatchAppInstalled = WCSession.default.isWatchAppInstalled
    }

    private func adopt(_ session: HKWorkoutSession) {
        mirroredSession = session
        session.delegate = self
        hub.handle(.started(at: session.startDate ?? Date()))
    }

    fileprivate func receive(_ data: [Data]) {
        for chunk in data {
            if let message = LiveHeartRateMessage.decode(chunk) { hub.handle(message) }
        }
    }
}

extension WatchLiveLink: HKWorkoutSessionDelegate {
    nonisolated func workoutSession(
        _ workoutSession: HKWorkoutSession,
        didChangeTo toState: HKWorkoutSessionState,
        from fromState: HKWorkoutSessionState,
        date: Date
    ) {
        guard toState == .ended || toState == .stopped else { return }
        Task { @MainActor in
            self.hub.handle(.ended(at: date))
            self.mirroredSession = nil
        }
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        Task { @MainActor in self.mirroredSession = nil }
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didReceiveDataFromRemoteWorkoutSession data: [Data]) {
        Task { @MainActor in self.receive(data) }
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didDisconnectFromRemoteDeviceWithError error: Error?) {
        Task { @MainActor in self.mirroredSession = nil }
    }
}

extension WatchLiveLink: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        Task { @MainActor in
            self.refreshPairing()
            // Deleted before the link was up: finish telling the Watch.
            if !UserDefaults.standard.bool(forKey: "onboardingComplete"), WatchProfile(dictionary: WCSession.default.applicationContext) != nil {
                self.eraseProfile()
            }
        }
    }

    nonisolated func sessionWatchStateDidChange(_ session: WCSession) {
        Task { @MainActor in self.refreshPairing() }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        guard let decoded = LiveHeartRateMessage(dictionary: message) else { return }
        Task { @MainActor in self.hub.handle(decoded) }
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        guard let decoded = LiveHeartRateMessage(dictionary: userInfo) else { return }
        Task { @MainActor in self.hub.handle(decoded) }
    }
}
