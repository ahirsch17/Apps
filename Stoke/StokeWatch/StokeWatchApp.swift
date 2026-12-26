import HealthKit
import SwiftUI
import WatchKit

final class StokeWatchDelegate: NSObject, WKApplicationDelegate {
    /// The iPhone's "Start on Watch" button lands here via `HKHealthStore.startWatchApp`.
    func handle(_ workoutConfiguration: HKWorkoutConfiguration) {
        Task { @MainActor in
            await LiveSessionManager.shared.start(configuration: workoutConfiguration)
        }
    }
}

@main
struct StokeWatchApp: App {
    @WKApplicationDelegateAdaptor(StokeWatchDelegate.self) private var delegate

    var body: some Scene {
        WindowGroup {
            LiveSessionView()
                .environment(LiveSessionManager.shared)
        }
    }
}
