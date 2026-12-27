import SwiftUI
import WatchConnectivity

/// Holds the plan, saves every change, and keeps the watch's copy the same.
@MainActor
final class PlanStore: NSObject, ObservableObject {
    @Published var plan: RacePlan? {
        didSet {
            guard let plan, plan != oldValue else { return }
            plan.save()
            sendSoon()
        }
    }
    @Published private(set) var watchHasApp = false
    @Published private(set) var watchKnown = false

    private var sending: Task<Void, Never>?

    override init() {
        plan = RacePlan.saved()
        super.init()
        #if DEBUG
        let env = ProcessInfo.processInfo.environment
        if env["HYROX_NEW"] != nil { plan = nil }
        if env["HYROX_EXAMPLE"] != nil { plan = .example }
        #endif
    }

    func start() {
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    /// Waits for a drag to settle instead of sending every step of it.
    private func sendSoon() {
        sending?.cancel()
        sending = Task {
            try? await Task.sleep(for: .milliseconds(400))
            if !Task.isCancelled { send() }
        }
    }

    private func send() {
        let session = WCSession.default
        guard session.activationState == .activated, session.isWatchAppInstalled, let plan else { return }
        try? session.updateApplicationContext(["plan": plan.encoded])
    }

    private func refresh() {
        let session = WCSession.default
        watchHasApp = session.isPaired && session.isWatchAppInstalled
        watchKnown = true
        send()
    }
}

extension PlanStore: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?) {
        Task { @MainActor in self.refresh() }
    }

    nonisolated func sessionWatchStateDidChange(_ session: WCSession) {
        Task { @MainActor in self.refresh() }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}
    nonisolated func sessionDidDeactivate(_ session: WCSession) { session.activate() }
}
