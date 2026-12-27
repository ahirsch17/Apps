import SwiftUI

struct RootView: View {
    @Environment(ProgramStore.self) private var programStore
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase

    #if DEBUG
    @MainActor private static var gallery: ModelGallery? { DemoMode.gallery.map(ModelGallery.init) }
    #else
    private static var gallery: EmptyView? { nil }
    #endif

    var body: some View {
        Group {
            if let gallery = Self.gallery {
                gallery
            } else if programStore.onboardingComplete {
                HomeView()
            } else {
                OnboardingFlowView()
            }
        }
        .background(StokeTheme.cream.ignoresSafeArea())
        .task(id: programStore.onboardingComplete) {
            guard programStore.onboardingComplete else { return }
            #if DEBUG
            if DemoMode.isActive { return }
            #endif
            // Catch-up when we add Health types: one sheet up front, never mid-workout.
            await HealthKitService.shared.ensureFullAuthorizationCatchUpIfNeeded()
            HealthKitSyncCoordinator.shared.bind(programStore: programStore, modelContext: modelContext)
            HealthKitSyncCoordinator.shared.startObserversIfPossible()
        }
        .onChange(of: scenePhase) { _, phase in
            guard programStore.onboardingComplete else { return }
            if phase == .background { HealthKitSyncCoordinator.shared.saveBeforeSuspending() }
            guard phase == .active else { return }
            HealthKitSyncCoordinator.shared.scheduleDebouncedRefresh()
        }
    }
}
