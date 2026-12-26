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

    /// watchOS relaunches the app here if it was killed during a workout.
    func handleActiveWorkoutRecovery() {
        Task { @MainActor in await LiveSessionManager.shared.recover() }
    }
}

@main
struct StokeWatchApp: App {
    @WKApplicationDelegateAdaptor(StokeWatchDelegate.self) private var delegate

    var body: some Scene {
        WindowGroup {
            LiveSessionView()
                .environment(LiveSessionManager.shared)
                #if DEBUG
                .task {
                    if CommandLine.arguments.contains("-demoLive") { await LiveSessionManager.shared.runDemo() }
                }
                #endif
        }
    }
}
