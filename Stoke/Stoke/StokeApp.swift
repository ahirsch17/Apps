import SwiftData
import SwiftUI
import UIKit

final class StokeAppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        OrientationLock.mask
    }
}

@main
struct StokeApp: App {
    @UIApplicationDelegateAdaptor(StokeAppDelegate.self) private var appDelegate
    private let container: ModelContainer
    @State private var programStore: ProgramStore

    init() {
        PickerContrast.applyUIPickerLabels()

        #if DEBUG
        if DemoMode.isActive {
            let (store, container) = DemoMode.makeStore()
            self.container = container
            _programStore = State(initialValue: store)
            if DemoMode.streamsLive {
                HealthKitSyncCoordinator.shared.bind(programStore: store, modelContext: container.mainContext)
                HealthKitSyncCoordinator.shared.startLiveStream()
            }
            return
        }
        #endif

        let container = StokePersistence.makeContainer()
        let store = ProgramStore()
        self.container = container
        _programStore = State(initialValue: store)

        // Health background delivery can launch the app without ever showing a view. Observers must be
        // registered at launch (not from `RootView.task`) or those wake-ups are missed.
        HealthKitSyncCoordinator.shared.bind(programStore: store, modelContext: container.mainContext)
        HealthKitSyncCoordinator.shared.startObserversIfPossible()
        HealthKitSyncCoordinator.shared.startLiveStream()
        WatchLiveLink.shared.activate()
        BluetoothHeartRateMonitor.shared.resumeIfRemembered()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(programStore)
                .preferredColorScheme(.light)
                .onOpenURL { _ in
                    // Family board / invite links are parked until we have a real backend.
                }
                .task {
                    #if DEBUG
                    DemoMode.startLiveStream()
                    #endif
                    if CommandLine.arguments.contains("-stokeDiag") {
                        print("STOKE-DIAG\n" + (await HealthKitService.shared.diagnose()))
                    }
                }
        }
        .modelContainer(container)
    }
}
