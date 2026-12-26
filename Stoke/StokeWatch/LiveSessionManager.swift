import Foundation
import HealthKit
import Observation
import WatchConnectivity

/// Runs a Watch workout session so the heart-rate sensor reads every few seconds, and streams each reading to the
/// iPhone as it's measured. Without a session the Watch only samples every few minutes and syncs Health in batches,
/// which is why points used to stall until the Heart Rate app was opened.
@Observable
@MainActor
final class LiveSessionManager: NSObject {
    static let shared = LiveSessionManager()

    enum Phase: Equatable {
        case idle
        case starting
        case running
        case ending
        case failed(String)
    }

    private(set) var phase: Phase = .idle
    private(set) var bpm: Int?
    private(set) var startedAt: Date?
    private(set) var phoneConnected = false

    private let healthStore = HKHealthStore()
    private var session: HKWorkoutSession?
    private var builder: HKLiveWorkoutBuilder?

    override init() {
        super.init()
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }

    func requestAuthorization() async {
        let read: Set<HKObjectType> = [HKQuantityType(.heartRate), HKObjectType.workoutType()]
        let share: Set<HKSampleType> = [HKObjectType.workoutType()]
        try? await healthStore.requestAuthorization(toShare: share, read: read)
    }

    func start(configuration: HKWorkoutConfiguration? = nil) async {
        guard session == nil else { return }
        phase = .starting
        await requestAuthorization()

        let config = configuration ?? {
            let c = HKWorkoutConfiguration()
            c.activityType = .mixedCardio
            c.locationType = .indoor
            return c
        }()

        do {
            let session = try HKWorkoutSession(healthStore: healthStore, configuration: config)
            let builder = session.associatedWorkoutBuilder()
            builder.dataSource = HKLiveWorkoutDataSource(healthStore: healthStore, workoutConfiguration: config)
            session.delegate = self
            builder.delegate = self
            self.session = session
            self.builder = builder

            // Mirroring wakes the iPhone app and gives it a channel that works while it's in the background.
            try? await session.startMirroringToCompanionDevice()
            let start = Date()
            session.startActivity(with: start)
            try await builder.beginCollection(at: start)
            startedAt = start
            phase = .running
            send(.started(at: start))
        } catch {
            phase = .failed(error.localizedDescription)
            session = nil
            builder = nil
        }
    }

    func stop() async {
        guard let session, let builder else { return }
        phase = .ending
        let end = Date()
        send(.ended(at: end))
        session.end()
        do {
            try await builder.endCollection(at: end)
            _ = try await builder.finishWorkout()
        } catch {
            // The heart-rate samples are already in Health; only the workout summary is lost.
        }
        self.session = nil
        self.builder = nil
        bpm = nil
        startedAt = nil
        phase = .idle
    }

    private func send(_ message: LiveHeartRateMessage) {
        if let session, let data = message.encoded() {
            Task { try? await session.sendToRemoteWorkoutSession(data: data) }
        }
        guard WCSession.isSupported(), WCSession.default.activationState == .activated else { return }
        if WCSession.default.isReachable {
            WCSession.default.sendMessage(message.dictionary, replyHandler: nil)
        } else if message.kind != .sample {
            // Start and end must arrive even if the phone app is asleep; samples are too frequent to queue.
            WCSession.default.transferUserInfo(message.dictionary)
        }
    }

    fileprivate func collected(bpm value: Double, at date: Date) {
        bpm = Int(value.rounded())
        send(.sample(value, at: date))
    }

    fileprivate func handleRemote(_ message: LiveHeartRateMessage) {
        if message.kind == .ended { Task { await stop() } }
    }
}

extension LiveSessionManager: HKWorkoutSessionDelegate {
    nonisolated func workoutSession(
        _ workoutSession: HKWorkoutSession,
        didChangeTo toState: HKWorkoutSessionState,
        from fromState: HKWorkoutSessionState,
        date: Date
    ) {}

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        Task { @MainActor in self.phase = .failed(error.localizedDescription) }
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didReceiveDataFromRemoteWorkoutSession data: [Data]) {
        let messages = data.compactMap(LiveHeartRateMessage.decode)
        Task { @MainActor in messages.forEach(self.handleRemote) }
    }
}

extension LiveSessionManager: HKLiveWorkoutBuilderDelegate {
    nonisolated func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}

    nonisolated func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) {
        let heartRate = HKQuantityType(.heartRate)
        guard collectedTypes.contains(heartRate),
              let stats = workoutBuilder.statistics(for: heartRate),
              let quantity = stats.mostRecentQuantity() else { return }
        let value = quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
        let measuredAt = stats.mostRecentQuantityDateInterval()?.start ?? Date()
        Task { @MainActor in self.collected(bpm: value, at: measuredAt) }
    }
}

extension LiveSessionManager: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        let reachable = session.isReachable
        Task { @MainActor in self.phoneConnected = reachable }
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        let reachable = session.isReachable
        Task { @MainActor in self.phoneConnected = reachable }
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        guard let decoded = LiveHeartRateMessage(dictionary: message) else { return }
        Task { @MainActor in self.handleRemote(decoded) }
    }
}
