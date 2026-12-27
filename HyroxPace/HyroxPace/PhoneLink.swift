import Foundation
import WatchConnectivity

/// Picks up the plan from the iPhone. The latest one is waiting even if the watch app was closed when it was sent.
final class PhoneLink: NSObject, WCSessionDelegate {
    var onPlan: (@MainActor (RacePlan) -> Void)?

    func start() {
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    private func read(_ context: [String: Any]) {
        guard let data = context["plan"] as? Data, let plan = RacePlan(data: data) else { return }
        let onPlan = onPlan
        Task { @MainActor in onPlan?(plan) }
    }

    func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?) {
        read(session.receivedApplicationContext)
    }

    func session(_ session: WCSession, didReceiveApplicationContext context: [String: Any]) { read(context) }
}
