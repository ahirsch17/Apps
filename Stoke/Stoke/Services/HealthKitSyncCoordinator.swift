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
            await self?.refreshForHealthUpdate()
        }
    }

    private var lastHealthRefresh: Date = .distantPast
    static let healthRefreshIntervalWhileLive: TimeInterval = 30

    /// During a session Health also announces every few readings. The live stream already has them, and re-reading the
    /// whole week each time would compete with drawing.
    private func refreshForHealthUpdate() async {
        if hub?.isLive == true, Date().timeIntervalSince(lastHealthRefresh) < Self.healthRefreshIntervalWhileLive {
            scheduleLiveTick()
            return
        }
        lastHealthRefresh = Date()
        await runRefreshUsingBindContext()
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

    private var hub: LiveHeartRateHub?
    private var liveTickTask: Task<Void, Never>?
    private var lastLiveTick: Date = .distantPast
    /// About once a second: a new reading shows up right away, and points climb between readings.
    static let liveTickInterval: TimeInterval = 1

    /// Live samples from the Watch app or a Bluetooth band rescore today as they land.
    func startLiveStream(hub: LiveHeartRateHub = .shared) {
        self.hub = hub
        updateEffort()
        hub.onSamplesChanged = { [weak self] in self?.scheduleLiveTick() }
        // A session that was running when the app was killed keeps going, or gets closed if it's long over.
        if hub.sessionStartedAt != nil { scheduleLiveTick() }
    }

    private func updateEffort() {
        guard let programStore, programStore.onboardingComplete else { return }
        hub?.effortBpm = programStore.zones.effortBpm
    }

    private func scheduleLiveTick() {
        guard liveTickTask == nil else { return }
        let wait = max(0, Self.liveTickInterval - Date().timeIntervalSince(lastLiveTick))
        liveTickTask = Task { @MainActor [weak self] in
            if wait > 0 { try? await Task.sleep(for: .seconds(wait)) }
            guard let self else { return }
            self.lastLiveTick = Date()
            self.liveTickTask = nil
            self.liveTick()
        }
    }

    private func liveTick() {
        guard let hub else { return }
        updateEffort()
        hub.endSessionIfAbandoned()
        // Keep going between readings, and through a dropout, until the session ends.
        if hub.sessionStartedAt != nil { scheduleLiveTick() }
        guard let programStore, let modelContext else { return }
        guard hub.sessionStartedAt != nil else {
            Task {
                await programStore.refreshLive(modelContext: modelContext)
                programStore.saveLiveProgress(modelContext: modelContext)
                WatchLiveLink.shared.sendProfile(from: programStore)
            }
            return
        }
        guard hub.isLive else { return }
        Task {
            await programStore.refreshLive(modelContext: modelContext)
            WatchLiveLink.shared.sendProfile(from: programStore)
        }
    }

    /// The app is leaving the screen and may be suspended or killed at any time.
    func saveBeforeSuspending() {
        hub?.persist()
        guard let programStore, let modelContext else { return }
        programStore.saveLiveProgress(modelContext: modelContext)
    }

    private func runRefreshUsingBindContext() async {
        guard let programStore else { return }
        guard let modelContext else { return }
        await programStore.refresh(modelContext: modelContext)
        WatchLiveLink.shared.sendProfile(from: programStore)
    }
}
