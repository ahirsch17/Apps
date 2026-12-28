import Foundation

/// Apple Health plus live samples from the Watch app or a Bluetooth band.
///
/// Scoring times each sample until the next one (capped), so adding dense live samples to sparse Health
/// samples never stretches a minute: it only fills gaps Health hasn't synced yet. When the same reading later
/// lands in Health, the ~2s dedupe in `HeartRateScoring` folds the pair into one.
@MainActor
final class LiveMergedHealthSource: HealthDataSource {
    private let health: any HealthDataSource
    private let live: LiveHeartRateHub

    init(health: any HealthDataSource, live: LiveHeartRateHub) {
        self.health = health
        self.live = live
    }

    func heartRateReadings(from start: Date, to end: Date) async throws -> [HeartRateReading] {
        let liveReadings = live.readings(from: start, to: end)
        do {
            let fromHealth = try await health.heartRateReadings(from: start, to: end)
            guard !liveReadings.isEmpty else { return fromHealth }
            return (fromHealth + liveReadings).sorted { $0.start < $1.start }
        } catch {
            // Health locked or denied: a live stream is still real effort. With nothing live, keep the error so
            // callers fall back to saved points instead of scoring an empty day.
            if liveReadings.isEmpty { throw error }
            return liveReadings
        }
    }

    func liveReadings(from start: Date, to end: Date) -> [HeartRateReading] {
        live.readings(from: start, to: end)
    }

    func forgetLiveReadings() { live.removeAll() }

    func latestHeartRateSampleDate() async throws -> Date? {
        let liveLatest = live.latest?.at
        do {
            let fromHealth = try await health.latestHeartRateSampleDate()
            return [fromHealth, liveLatest].compactMap { $0 }.max()
        } catch {
            if let liveLatest { return liveLatest }
            throw error
        }
    }

    func requestAuthorization() async throws { try await health.requestAuthorization() }

    func restingHeartRateReadings(from: Date, to: Date) async throws -> [Double] {
        try await health.restingHeartRateReadings(from: from, to: to)
    }

    func enableBackgroundDeliveryForTrackedTypesIfPossible() async {
        await health.enableBackgroundDeliveryForTrackedTypesIfPossible()
    }

    func latestRestingHeartRateSampleDate() async throws -> Date? { try await health.latestRestingHeartRateSampleDate() }
    func latestWorkoutEndDate() async throws -> Date? { try await health.latestWorkoutEndDate() }
    func strengthSessions(from: Date, to: Date) async throws -> [StrengthSession] {
        try await health.strengthSessions(from: from, to: to)
    }
    func cardioSessions(from: Date, to: Date) async throws -> [StrengthSession] {
        try await health.cardioSessions(from: from, to: to)
    }
    func stepCount(from: Date, to: Date) async throws -> Double { try await health.stepCount(from: from, to: to) }
    func exerciseMinutes(from: Date, to: Date) async throws -> Double { try await health.exerciseMinutes(from: from, to: to) }
    func flightsClimbed(from: Date, to: Date) async throws -> Double { try await health.flightsClimbed(from: from, to: to) }
    func latestStepSampleDate() async throws -> Date? { try await health.latestStepSampleDate() }
    func latestHeartRateDevice() async -> HealthDevice? { await health.latestHeartRateDevice() }
}
