import Foundation
import Observation

/// Where a live reading came from.
enum LiveHeartRateSource: Equatable, Codable {
    case watch
    case bluetooth(name: String)
    /// Arrived through Apple Health while the app was open (another app's workout, a Watch backlog).
    case health

    var label: String {
        switch self {
        case .watch: return "Apple Watch"
        case .bluetooth(let name): return name
        case .health: return "Apple Health"
        }
    }
}

/// Collects heart rate as it happens, from the Stoke Watch app or a Bluetooth band, so points move every few
/// seconds instead of waiting for the Watch to sync Apple Health in batches.
///
/// Health stays the record of truth: `LiveMergedHealthSource` adds these samples to whatever Health returns,
/// and scoring dedupes and times them the same way, so a sample that later also lands in Health never counts twice.
@Observable
@MainActor
final class LiveHeartRateHub {
    static let shared = LiveHeartRateHub(storeURL: LiveHeartRateHub.defaultStoreURL)

    struct Sample: Codable, Equatable {
        let bpm: Double
        let at: Date
        let source: LiveHeartRateSource
    }

    /// A sample older than this means the stream has stopped, even if the device still says it's connected.
    static let liveWindow: TimeInterval = 20
    /// Plausible human heart rates. Anything outside is a strap that slipped or a parse error.
    static let plausibleBpm: ClosedRange<Double> = 30...230
    static let keepDays = 8

    private(set) var samples: [Sample] = []
    private(set) var latest: Sample?
    /// True between the Watch app's "started" and "ended", or while a Bluetooth band is streaming.
    private(set) var sessionActive = false
    private(set) var sessionStartedAt: Date?

    /// Called after new samples land (throttled by the caller). The app uses it to rescore today.
    var onSamplesChanged: (@MainActor () -> Void)?

    private let storeURL: URL?
    private let clock: () -> Date
    private var lastPersist: Date = .distantPast

    init(storeURL: URL?, clock: @escaping () -> Date = { Date() }) {
        self.storeURL = storeURL
        self.clock = clock
        load()
    }

    var currentBpm: Int? {
        guard let latest, isLive else { return nil }
        return Int(latest.bpm.rounded())
    }

    var isLive: Bool {
        guard let latest else { return false }
        return clock().timeIntervalSince(latest.at) <= Self.liveWindow
    }

    var activeSource: LiveHeartRateSource? {
        isLive ? latest?.source : nil
    }

    func ingest(bpm: Double, at date: Date, source: LiveHeartRateSource) {
        guard Self.plausibleBpm.contains(bpm) else { return }
        // A clock far in the future would claim minutes that haven't happened.
        guard date <= clock().addingTimeInterval(5) else { return }
        let sample = Sample(bpm: bpm, at: date, source: source)
        if let last = samples.last, last.at > date {
            let index = samples.firstIndex { $0.at > date } ?? samples.count
            samples.insert(sample, at: index)
        } else {
            samples.append(sample)
        }
        if let current = latest, current.at > date {
            // Late delivery of an older reading doesn't change what's showing now.
        } else {
            latest = sample
        }
        if case .bluetooth = source, !sessionActive {
            sessionActive = true
            sessionStartedAt = date
        }
        persistIfDue()
        onSamplesChanged?()
    }

    func handle(_ message: LiveHeartRateMessage) {
        switch message.kind {
        case .sample:
            ingest(bpm: message.bpm, at: message.measuredAt, source: .watch)
        case .started:
            sessionActive = true
            sessionStartedAt = message.measuredAt
        case .ended:
            endSession()
        }
    }

    func endSession() {
        sessionActive = false
        sessionStartedAt = nil
        persist()
        onSamplesChanged?()
    }

    /// Live samples overlapping `from ..< to`, shaped like Health readings.
    func readings(from start: Date, to end: Date) -> [HeartRateReading] {
        samples
            .filter { $0.at >= start && $0.at < end }
            .map { HeartRateReading(bpm: $0.bpm, start: $0.at, end: $0.at) }
    }

    func removeAll() {
        samples = []
        latest = nil
        sessionActive = false
        sessionStartedAt = nil
        persist()
    }

    // MARK: - Saving

    static var defaultStoreURL: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("LiveHeartRate.json")
    }

    private func persistIfDue() {
        guard clock().timeIntervalSince(lastPersist) > 15 else { return }
        persist()
    }

    func persist() {
        lastPersist = clock()
        guard let storeURL else { return }
        prune()
        do {
            try FileManager.default.createDirectory(
                at: storeURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            let data = try JSONEncoder().encode(samples)
            try data.write(to: storeURL, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        } catch {
            // A failed save only loses live samples Health will usually backfill.
        }
    }

    private func load() {
        guard let storeURL, let data = try? Data(contentsOf: storeURL),
              let saved = try? JSONDecoder().decode([Sample].self, from: data) else { return }
        samples = saved.sorted { $0.at < $1.at }
        latest = samples.last
        prune()
    }

    private func prune() {
        let cutoff = Calendar.current.date(byAdding: .day, value: -Self.keepDays, to: clock()) ?? clock()
        samples.removeAll { $0.at < cutoff }
    }
}
