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
    /// A session survives a dropout this long (a strap slipping, walking away from the phone) with its time and points intact.
    static let dropoutTolerance: TimeInterval = 10 * 60
    /// Watch readings measured this long after a session ended mean the Watch is still going, so the session reopens.
    static let reopenAfterEnd: TimeInterval = 15
    /// The Watch sends every reading over two channels. The same source this close together is the same reading.
    static let sameReadingWindow: TimeInterval = 0.3
    /// Plausible human heart rates. Anything outside is a strap that slipped or a parse error.
    static let plausibleBpm: ClosedRange<Double> = 30...230
    static let keepDays = 8
    static let persistInterval: TimeInterval = 15

    /// Oldest first, always.
    private(set) var samples: [Sample] = []
    private(set) var latest: Sample?
    /// When the running session began. Kept across relaunches, so a crash mid-workout doesn't restart the clock.
    private(set) var sessionStartedAt: Date?
    private var lastEndedAt: Date?

    /// Heart rate from here up means someone is exercising. 0 until the player's zones are known.
    @ObservationIgnored var effortBpm = 0.0
    /// The player asked to go live with a band, so its next reading starts the session whatever it says.
    @ObservationIgnored private var bandExpected = false
    /// A band can broadcast all day, so on its own it only starts a session after this much steady effort.
    static let effortBeforeAutoStart: TimeInterval = 2 * 60
    /// And a band session with no effort for this long is over: they're just wearing it.
    static let bandIdleLimit: TimeInterval = 30 * 60
    /// With two devices streaming, the one on screen stays until it has been quiet this long.
    static let sourceSwitchAfter: TimeInterval = 10

    func expectBand() { bandExpected = true }

    /// The last session that ran long enough to be worth a look back. Home shows it until it's dismissed.
    struct FinishedSession: Codable, Equatable {
        let start: Date
        let end: Date
        var minutes: Int { max(Int(end.timeIntervalSince(start) / 60), 0) }
    }
    static let shortestSessionToRecap: TimeInterval = 60
    private(set) var finished: FinishedSession?

    func dismissFinished() {
        finished = nil
        persistInBackground()
    }

    /// Called after new samples land (throttled by the caller). The app uses it to rescore today.
    @ObservationIgnored var onSamplesChanged: (@MainActor () -> Void)?

    @ObservationIgnored private let storeURL: URL?
    @ObservationIgnored private let clock: () -> Date
    @ObservationIgnored private var lastPersist: Date = .distantPast
    /// Encoding a week of readings takes long enough to drop frames, so it never runs on the main thread mid-session.
    @ObservationIgnored private let saveQueue = DispatchQueue(label: "stoke.live.save", qos: .utility)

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

    /// True from the first reading (or the Watch's "started") until it ends, or until nothing has arrived for
    /// `dropoutTolerance`.
    var sessionActive: Bool {
        guard let sessionStartedAt else { return false }
        let lastHeard = max(latest?.at ?? sessionStartedAt, sessionStartedAt)
        return clock().timeIntervalSince(lastHeard) <= Self.dropoutTolerance
    }

    var activeSource: LiveHeartRateSource? {
        isLive ? latest?.source : nil
    }

    func ingest(bpm: Double, at date: Date, source: LiveHeartRateSource) {
        guard Self.plausibleBpm.contains(bpm) else { return }
        // A clock far in the future would claim minutes that haven't happened.
        guard date <= clock().addingTimeInterval(5) else { return }
        let index = insertionIndex(for: date)
        guard !isRepeat(date, source: source, near: index) else { return }

        let sample = Sample(bpm: bpm, at: date, source: source)
        samples.insert(sample, at: index)
        // Late delivery of an older reading doesn't change what's showing now.
        if latest.map({ $0.at <= date && ($0.source == source || date.timeIntervalSince($0.at) > Self.sourceSwitchAfter) }) ?? true { latest = sample }
        openSessionIfNeeded(at: date, source: source, index: index)
        persistIfDue()
        onSamplesChanged?()
    }

    /// The two copies of a Watch message can arrive minutes apart or out of order, so each is judged by when it was
    /// sent, never by when it arrived: an old "ended" can't stop a new session, and an old "started" can't revive one.
    func handle(_ message: LiveHeartRateMessage) {
        switch message.kind {
        case .sample:
            ingest(bpm: message.bpm, at: message.measuredAt, source: .watch)
        case .started:
            let at = message.measuredAt
            if let lastEndedAt, at <= lastEndedAt { return }
            if let current = sessionStartedAt, sessionActive, at <= (latest?.at ?? current) {
                sessionStartedAt = min(current, at)
            } else {
                sessionStartedAt = at
            }
            onSamplesChanged?()
        case .ended:
            endSession(at: message.measuredAt)
        }
    }

    func endSession(at date: Date? = nil) {
        let end = date ?? clock()
        if let sessionStartedAt, end < sessionStartedAt { return }
        lastEndedAt = max(lastEndedAt ?? .distantPast, end)
        bandExpected = false
        guard let started = sessionStartedAt else { return }
        // Time ran until the last reading, not until someone remembered to press End.
        let lastReading = latest.map { min(max($0.at, started), end) } ?? started
        if lastReading.timeIntervalSince(started) >= Self.shortestSessionToRecap {
            finished = FinishedSession(start: started, end: lastReading)
        }
        sessionStartedAt = nil
        persistInBackground()
        onSamplesChanged?()
    }

    /// Closes a session nothing has been heard from for `dropoutTolerance`, as of its last reading.
    func endSessionIfAbandoned() {
        guard let sessionStartedAt else { return }
        if !sessionActive {
            endSession(at: max(latest?.at ?? sessionStartedAt, sessionStartedAt))
        } else if let lastEffort = idleBandSince(sessionStartedAt) {
            endSession(at: lastEffort)
        }
    }

    /// When effort last showed in a band session that has gone idle, or nil if it hasn't. The Watch ends its own.
    private func idleBandSince(_ started: Date) -> Date? {
        guard effortBpm > 0, case .bluetooth = latest?.source else { return nil }
        let now = clock()
        guard now.timeIntervalSince(started) >= Self.bandIdleLimit else { return nil }
        for sample in samples.reversed() {
            if sample.at <= started { break }
            if sample.bpm >= effortBpm { return now.timeIntervalSince(sample.at) >= Self.bandIdleLimit ? sample.at : nil }
        }
        return started
    }

    /// Live samples in `from ..< to`, shaped like Health readings. While readings are arriving the newest one counts
    /// up to now, so points climb smoothly instead of jumping each time the sensor reports.
    func readings(from start: Date, to end: Date) -> [HeartRateReading] {
        let lower = firstIndex(atOrAfter: start), upper = firstIndex(atOrAfter: end)
        guard lower < upper else { return [] }
        var result = samples[lower..<upper].map { HeartRateReading(bpm: $0.bpm, start: $0.at, end: $0.at) }
        // `end` is checked too: reading an earlier day during a session must not stretch that day's last reading.
        if sessionActive, let last = result.last {
            let upTo = min(clock(), end)
            if upTo > last.start, upTo.timeIntervalSince(last.start) <= Self.liveWindow {
                result[result.count - 1] = HeartRateReading(bpm: last.bpm, start: last.start, end: upTo)
            }
        }
        return result
    }

    func removeAll() {
        samples = []
        latest = nil
        sessionStartedAt = nil
        lastEndedAt = nil
        finished = nil
        bandExpected = false
        lastPersist = clock()
        guard let storeURL else { return }
        saveQueue.sync { try? FileManager.default.removeItem(at: storeURL) }
    }

    // MARK: - Ordering

    /// First index whose sample is at or after `date`.
    private func firstIndex(atOrAfter date: Date) -> Int {
        var low = 0, high = samples.count
        while low < high {
            let mid = (low + high) / 2
            if samples[mid].at < date { low = mid + 1 } else { high = mid }
        }
        return low
    }

    private func insertionIndex(for date: Date) -> Int {
        // Nearly every reading is the newest.
        if let last = samples.last, last.at <= date { return samples.count }
        return firstIndex(atOrAfter: date)
    }

    private func isRepeat(_ date: Date, source: LiveHeartRateSource, near index: Int) -> Bool {
        for i in max(index - 2, 0)..<min(index + 2, samples.count)
        where samples[i].source == source && abs(samples[i].at.timeIntervalSince(date)) < Self.sameReadingWindow {
            return true
        }
        return false
    }

    private func openSessionIfNeeded(at date: Date, source: LiveHeartRateSource, index: Int) {
        guard source != .health else { return }
        if let started = sessionStartedAt {
            // Quiet for too long: that session is over and this reading begins another.
            let lastHeard = index > 0 ? max(samples[index - 1].at, started) : started
            guard index == samples.count - 1, date.timeIntervalSince(lastHeard) > Self.dropoutTolerance else { return }
            sessionStartedAt = nil
        }
        // A backlog arriving long after the fact is history, not a workout happening now.
        guard clock().timeIntervalSince(date) <= Self.liveWindow else { return }
        if let lastEndedAt, date < lastEndedAt.addingTimeInterval(source == .watch ? Self.reopenAfterEnd : 0) { return }
        guard case .bluetooth = source, !bandExpected, effortBpm > 0 else {
            sessionStartedAt = date
            return
        }
        guard let effortBegan = steadyEffort(endingAt: index, source: source), date.timeIntervalSince(effortBegan) >= Self.effortBeforeAutoStart else { return }
        sessionStartedAt = effortBegan
    }

    /// When the unbroken run of effort that includes sample `index` began, or nil if that sample isn't effort.
    private func steadyEffort(endingAt index: Int, source: LiveHeartRateSource) -> Date? {
        var began: Date?
        for sample in samples[...index].reversed() where sample.source == source {
            if let lastEndedAt, sample.at <= lastEndedAt { break }
            guard sample.bpm >= effortBpm, began.map({ $0.timeIntervalSince(sample.at) <= Self.liveWindow }) ?? true else { break }
            began = sample.at
        }
        return began
    }

    // MARK: - Saving

    static var defaultStoreURL: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("LiveHeartRate.json")
    }

    private struct Saved: Codable {
        var samples: [Sample]
        var sessionStartedAt: Date?
        var lastEndedAt: Date?
        var finished: FinishedSession?
    }

    private func persistIfDue() {
        guard clock().timeIntervalSince(lastPersist) > Self.persistInterval else { return }
        persistInBackground()
    }

    private func persistInBackground() {
        guard let (saved, url) = snapshotForSaving() else { return }
        saveQueue.async { Self.write(saved, to: url) }
    }

    /// Saves before returning. For when the app is about to be suspended.
    func persist() {
        guard let (saved, url) = snapshotForSaving() else { return }
        saveQueue.sync { Self.write(saved, to: url) }
    }

    private func snapshotForSaving() -> (Saved, URL)? {
        lastPersist = clock()
        guard let storeURL else { return nil }
        prune()
        return (Saved(samples: samples, sessionStartedAt: sessionStartedAt, lastEndedAt: lastEndedAt, finished: finished), storeURL)
    }

    nonisolated private static func write(_ saved: Saved, to url: URL) {
        do {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(saved)
            try data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        } catch {
            // A failed save only loses live samples Health will usually backfill.
        }
    }

    private func load() {
        guard let storeURL, let data = try? Data(contentsOf: storeURL) else { return }
        let decoder = JSONDecoder()
        if let saved = try? decoder.decode(Saved.self, from: data) {
            samples = saved.samples.sorted { $0.at < $1.at }
            sessionStartedAt = saved.sessionStartedAt
            lastEndedAt = saved.lastEndedAt
            finished = saved.finished
        } else if let older = try? decoder.decode([Sample].self, from: data) {
            // Before sessions were saved, the file was only the samples.
            samples = older.sorted { $0.at < $1.at }
        } else {
            return
        }
        latest = samples.last
        if !sessionActive { sessionStartedAt = nil }
        prune()
    }

    private func prune() {
        let cutoff = Calendar.current.date(byAdding: .day, value: -Self.keepDays, to: clock()) ?? clock()
        let expired = firstIndex(atOrAfter: cutoff)
        if expired > 0 { samples.removeFirst(expired) }
    }
}
