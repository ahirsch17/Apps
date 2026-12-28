import Foundation
import HealthKit
import Observation
import WatchConnectivity
import WatchKit

/// Runs a Watch workout session so the heart-rate sensor reads every few seconds, and streams each reading to the
/// iPhone as it's measured. Without a session the Watch only samples every few minutes and syncs Health in batches,
/// which is why points used to stall until the Heart Rate app was opened.
///
/// It also scores the session here, with the same code as the iPhone, so effort shows on the wrist right away even
/// when the phone is in a locker.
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

    struct Finished: Equatable {
        var minutes: Int
        var points: Int
    }

    private(set) var phase: Phase = .idle
    private(set) var bpm: Int?
    private(set) var startedAt: Date?
    private(set) var phoneConnected = false
    /// Zones and this week's numbers from the iPhone. Nil until Stoke has been opened there once.
    private(set) var profile: WatchProfile?
    private(set) var sessionPoints = 0.0
    private(set) var finished: Finished?
    /// What just went up on the island. Shown for a few seconds.
    private(set) var justBuilt: String?

    private var readings: [HeartRateReading] = []
    private var weekPointsAtStart = 0
    private var band: LiveSessionSummary.Band?
    /// Milestones up to this week total have been called out already.
    private var calledUpTo = 0.0
    private var clearBuilt: Task<Void, Never>?

    private let healthStore = HKHealthStore()
    private var session: HKWorkoutSession?
    private var builder: HKLiveWorkoutBuilder?

    private static let profileKey = "watch.profile"

    override init() {
        super.init()
        if let data = UserDefaults.standard.data(forKey: Self.profileKey) {
            profile = try? JSONDecoder().decode(WatchProfile.self, from: data)
        }
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }

    // MARK: - What the screen shows

    var summary: LiveSessionSummary? {
        guard let profile, let bpm else { return nil }
        let zones = profile.zones
        return LiveSessionSummary(
            bpm: bpm,
            band: LiveSessionSummary.band(for: Double(bpm), zones: zones),
            pointsPerMinute: zones.pointsPerMinute(for: Double(bpm)),
            sessionMinutes: startedAt.map { Int(Date().timeIntervalSince($0) / 60) } ?? 0,
            sessionPoints: sessionPoints
        )
    }

    var warmUp: LiveSessionSummary.WarmUp? {
        guard let profile, let bpm else { return nil }
        return LiveSessionSummary.warmUp(bpm: Double(bpm), zones: profile.zones)
    }

    /// This week including the session so far. The iPhone's number wins once it has caught up.
    var weekPoints: Int? {
        guard let profile, Date() < profile.weekEnds else { return nil }
        return max(profile.weekPoints, weekPointsAtStart + Int(sessionPoints))
    }

    /// The next thing to go up, and how long at this effort (nil while nothing is being earned).
    var nextUp: (name: String, minutes: Int?)? {
        guard let profile, let next = profile.milestones?.first(where: { $0.at > exactWeekPoints }) else { return nil }
        let rate = summary?.pointsPerMinute ?? 0
        return (next.name, rate > 0.05 ? max(Int(((next.at - exactWeekPoints) / rate).rounded(.up)), 1) : nil)
    }

    private var exactWeekPoints: Double { max(Double(profile?.weekPoints ?? 0), Double(weekPointsAtStart) + sessionPoints) }

    /// Calls out everything reached since the last look. True when there was something.
    @discardableResult
    private func callOut(_ milestones: [HarborMilestone]?, at week: Double) -> Bool {
        guard startedAt != nil, week > calledUpTo else { return false }
        let reached = (milestones ?? []).filter { $0.at > calledUpTo && $0.at <= week + 1e-9 }
        calledUpTo = week
        guard let newest = reached.last else { return false }
        justBuilt = newest.name
        WKInterfaceDevice.current().play(.success)
        clearBuilt?.cancel()
        clearBuilt = Task { @MainActor in
            try? await Task.sleep(for: .seconds(6))
            if !Task.isCancelled { justBuilt = nil }
        }
        return true
    }

    // MARK: - Session

    func requestAuthorization() async {
        let read: Set<HKObjectType> = [HKQuantityType(.heartRate), HKObjectType.workoutType()]
        let share: Set<HKSampleType> = [HKObjectType.workoutType()]
        try? await healthStore.requestAuthorization(toShare: share, read: read)
    }

    func start(configuration: HKWorkoutConfiguration? = nil) async {
        // The iPhone's button and a tap here can land together; only one session starts.
        guard session == nil, phase != .starting, phase != .ending else { return }
        phase = .starting
        finished = nil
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

            // Mirroring wakes the iPhone app and gives it a channel that works in the background. It can take seconds
            // when the phone is far away, so the workout never waits for it.
            let start = Date()
            Task {
                try? await session.startMirroringToCompanionDevice()
                if self.session === session { self.send(.started(at: start)) }
            }
            session.startActivity(with: start)
            try await builder.beginCollection(at: start)
            begin(at: start)
            send(.started(at: start))
        } catch {
            fail(error.localizedDescription)
        }
    }

    private func begin(at start: Date) {
        readings = []
        sessionPoints = 0
        band = nil
        weekPointsAtStart = weekPoints ?? 0
        startedAt = start
        calledUpTo = Double(weekPointsAtStart)
        justBuilt = nil
        phase = .running
        WKInterfaceDevice.current().play(.start)
    }

    /// The Watch app was killed mid-workout and watchOS brought it back.
    func recover() async {
        guard session == nil, let recovered = try? await healthStore.recoverActiveWorkoutSession() else { return }
        let builder = recovered.associatedWorkoutBuilder()
        builder.dataSource = HKLiveWorkoutDataSource(healthStore: healthStore, workoutConfiguration: recovered.workoutConfiguration)
        recovered.delegate = self
        builder.delegate = self
        session = recovered
        self.builder = builder
        begin(at: recovered.startDate ?? Date())
        try? await recovered.startMirroringToCompanionDevice()
    }

    func stop() async {
        guard let session, phase != .ending else { return }
        phase = .ending
        let end = Date()
        send(.ended(at: end))
        session.end()
        await finish(at: end)
    }

    /// Saves the workout and clears everything, however the session ended.
    private func finish(at end: Date) async {
        let builder = builder
        if let startedAt {
            finished = Finished(minutes: Int(end.timeIntervalSince(startedAt) / 60), points: Int(sessionPoints))
        }
        clear()
        phase = .idle
        WKInterfaceDevice.current().play(.stop)
        do {
            try await builder?.endCollection(at: end)
            _ = try await builder?.finishWorkout()
        } catch {
            // The heart-rate samples are already in Health; only the workout summary is lost.
        }
    }

    private func fail(_ message: String) {
        session?.end()
        builder?.discardWorkout()
        clear()
        phase = .failed(message)
    }

    private func clear() {
        session = nil
        builder = nil
        bpm = nil
        startedAt = nil
        band = nil
    }

    fileprivate func sessionChanged(_ changed: HKWorkoutSession, to state: HKWorkoutSessionState, at date: Date) {
        // Ended by watchOS or another workout app, not by our End button.
        guard changed === session, phase == .running, state == .ended || state == .stopped else { return }
        phase = .ending
        send(.ended(at: date))
        if state == .stopped { changed.end() }
        Task { await finish(at: date) }
    }

    fileprivate func sessionFailed(_ failed: HKWorkoutSession, message: String) {
        guard failed === session else { return }
        send(.ended(at: Date()))
        fail(message)
    }

    // MARK: - Readings

    fileprivate func collected(bpm value: Double, at date: Date) {
        guard startedAt != nil else { return }
        // The builder also calls back when nothing new was measured.
        if let last = readings.last, date <= last.start { return }
        bpm = Int(value.rounded())
        readings.append(HeartRateReading(bpm: value, start: date, end: date))
        send(.sample(value, at: date))
        guard let profile else { return }

        let before = Int(sessionPoints)
        sessionPoints = HeartRateScoring.score(readings, zones: profile.zones).points
        let newBand = LiveSessionSummary.band(for: value, zones: profile.zones)
        defer { band = newBand }

        let week = weekPointsAtStart + Int(sessionPoints)
        let device = WKInterfaceDevice.current()
        if callOut(profile.milestones, at: exactWeekPoints) { return }
        if profile.weekTarget > 0, weekPointsAtStart + before < profile.weekTarget, week >= profile.weekTarget {
            device.play(.success)
        } else if let band, newBand.rawValue > band.rawValue {
            device.play(.directionUp)
        } else if Int(sessionPoints) > before {
            device.play(.click)
        }
    }

    // MARK: - iPhone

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

    fileprivate func handleRemote(_ message: LiveHeartRateMessage) {
        // A stop can arrive late. It only applies to the session that was running when it was sent.
        guard message.kind == .ended, let startedAt, message.measuredAt >= startedAt else { return }
        Task { await stop() }
    }

    fileprivate func receive(_ new: WatchProfile) {
        // The iPhone may have counted past something first; its new list no longer has it.
        if let old = profile, Date() < old.weekEnds { callOut(old.milestones, at: Double(new.weekPoints)) }
        profile = new
        if let data = try? JSONEncoder().encode(new) { UserDefaults.standard.set(data, forKey: Self.profileKey) }
    }

    fileprivate func forgetProfile() {
        profile = nil
        finished = nil
        justBuilt = nil
        weekPointsAtStart = 0
        UserDefaults.standard.removeObject(forKey: Self.profileKey)
    }

    #if DEBUG
    /// `-demoLive`: a climbing heart rate without a sensor, for looking at the screen in the simulator.
    func runDemo() async {
        receive(WatchProfile(age: 34, gender: .woman, restingHeartRate: 60, weekPoints: 41, weekTarget: 90,
                             weekEnds: Date().addingTimeInterval(3 * 86_400),
                             milestones: [.init(at: 41.6, name: "Lantern"), .init(at: 44, name: "Rowboat"), .init(at: 56, name: "Hen"), .init(at: 72, name: "Fishing pier")]))
        let args = CommandLine.arguments
        if args.contains("-demoIdle") { return }
        if args.contains("-demoMidway") {
            let start = Date().addingTimeInterval(-12 * 60)
            begin(at: start)
            readings = stride(from: 0, to: 12 * 60, by: 5).map { HeartRateReading(bpm: 144, start: start.addingTimeInterval(Double($0)), end: start.addingTimeInterval(Double($0))) }
            collected(bpm: 145, at: Date())
            justBuilt = nil
            while !Task.isCancelled, startedAt != nil {
                try? await Task.sleep(for: .seconds(3))
                collected(bpm: 146, at: Date())
                justBuilt = nil
            }
            return
        }
        begin(at: Date())
        var tick = 0.0
        while !Task.isCancelled, startedAt != nil {
            collected(bpm: min(88 + tick * 1.5, 146) + Double(Int(tick) % 3), at: Date())
            tick += 1
            try? await Task.sleep(for: .seconds(2))
        }
    }
    #endif
}

extension LiveSessionManager: HKWorkoutSessionDelegate {
    nonisolated func workoutSession(
        _ workoutSession: HKWorkoutSession,
        didChangeTo toState: HKWorkoutSessionState,
        from fromState: HKWorkoutSessionState,
        date: Date
    ) {
        Task { @MainActor in self.sessionChanged(workoutSession, to: toState, at: date) }
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        let message = error.localizedDescription
        Task { @MainActor in self.sessionFailed(workoutSession, message: message) }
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
        let profile = WatchProfile(dictionary: session.receivedApplicationContext)
        let erased = WatchProfile.isErased(session.receivedApplicationContext)
        Task { @MainActor in
            self.phoneConnected = reachable
            if erased { self.forgetProfile() } else if let profile { self.receive(profile) }
        }
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        let reachable = session.isReachable
        Task { @MainActor in self.phoneConnected = reachable }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        if WatchProfile.isErased(applicationContext) {
            Task { @MainActor in self.forgetProfile() }
            return
        }
        guard let profile = WatchProfile(dictionary: applicationContext) else { return }
        Task { @MainActor in self.receive(profile) }
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        guard let decoded = LiveHeartRateMessage(dictionary: message) else { return }
        Task { @MainActor in self.handleRemote(decoded) }
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        guard let decoded = LiveHeartRateMessage(dictionary: userInfo) else { return }
        Task { @MainActor in self.handleRemote(decoded) }
    }
}
