import HealthKit
import SwiftData

/// Bridges HealthKit **background updates** (`HKObserverQuery` + background delivery entitlement) into
/// periodic `ProgramStore.refresh` runs, collapsed with a debounce so bursts of samples become one reload.
@MainActor
final class HealthKitSyncCoordinator {
    static let shared = HealthKitSyncCoordinator()

    private var programStore: ProgramStore?
    private var modelContext: ModelContext?
    private var observerQueries: [HKObserverQuery] = []
    private var didInstallObservers = false
    private var debounceTask: Task<Void, Never>?

    private init() {}

    /// Wire dependencies before starting observers or scheduling reloads (call from `RootView`).
    func bind(programStore: ProgramStore, modelContext: ModelContext) {
        self.programStore = programStore
        self.modelContext = modelContext
    }

    /// Register HealthKit observers once after onboarding completes.
    func startObserversIfPossible() {
        guard !didInstallObservers else { return }
        guard programStore?.onboardingComplete == true else { return }
        guard HealthKitService.shared.isAvailable else { return }

        didInstallObservers = true

        let types: [HKSampleType] = [
            HKQuantityType(.heartRate),
            HKQuantityType(.restingHeartRate),
            HKQuantityType(.stepCount),
            HKQuantityType(.flightsClimbed),
            HKQuantityType(.appleExerciseTime),
            HKObjectType.workoutType(),
        ]
        observerQueries = HealthKitService.shared.startObserverQueries(sampleTypes: types) { [weak self] in
            // No debounce here: refreshes already coalesce, and this must finish before iOS suspends us.
            await self?.runRefreshUsingBindContext()
        }
    }

    /// Debounce multiple HK callbacks (HR + resting) and rapid foreground events into one `refresh`.
    func scheduleDebouncedRefresh() {
        guard programStore?.onboardingComplete == true else { return }
        guard modelContext != nil else { return }

        debounceTask?.cancel()
        debounceTask = Task { @MainActor [weak self] in
            // Short debounce so a Watch workout still in progress lands within a couple of seconds.
            try? await Task.sleep(nanoseconds: 350_000_000)
            guard let self else { return }
            guard !Task.isCancelled else { return }
            await self.runRefreshUsingBindContext()
        }
    }

    private var liveTickTask: Task<Void, Never>?
    private var lastLiveTick: Date = .distantPast
    static let liveTickInterval: TimeInterval = 3

    /// Live samples from the Watch app or a Bluetooth band rescore today, at most every few seconds.
    func startLiveStream(hub: LiveHeartRateHub = .shared) {
        hub.onSamplesChanged = { [weak self] in self?.scheduleLiveTick() }
    }

    private func scheduleLiveTick() {
        guard liveTickTask == nil else { return }
        let wait = max(0, Self.liveTickInterval - Date().timeIntervalSince(lastLiveTick))
        liveTickTask = Task { @MainActor [weak self] in
            if wait > 0 { try? await Task.sleep(for: .seconds(wait)) }
            guard let self else { return }
            self.lastLiveTick = Date()
            self.liveTickTask = nil
            guard let programStore = self.programStore, let modelContext = self.modelContext else { return }
            await programStore.refreshLive(modelContext: modelContext)
        }
    }

    private func runRefreshUsingBindContext() async {
        guard let programStore else { return }
        guard let modelContext else { return }
        await programStore.refresh(modelContext: modelContext)
    }
}
