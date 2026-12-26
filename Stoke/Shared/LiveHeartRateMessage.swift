import Foundation

/// What the Stoke Watch app sends the iPhone during a live session. Compiled into both targets.
struct LiveHeartRateMessage: Codable, Equatable {
    enum Kind: String, Codable {
        case sample
        case started
        case ended
    }

    var kind: Kind
    var bpm: Double
    /// When the Watch measured it (not when it arrived), so late delivery still lands on the right minute.
    var measuredAt: Date

    static func sample(_ bpm: Double, at date: Date) -> LiveHeartRateMessage {
        LiveHeartRateMessage(kind: .sample, bpm: bpm, measuredAt: date)
    }

    static func started(at date: Date) -> LiveHeartRateMessage {
        LiveHeartRateMessage(kind: .started, bpm: 0, measuredAt: date)
    }

    static func ended(at date: Date) -> LiveHeartRateMessage {
        LiveHeartRateMessage(kind: .ended, bpm: 0, measuredAt: date)
    }

    func encoded() -> Data? {
        try? JSONEncoder().encode(self)
    }

    static func decode(_ data: Data) -> LiveHeartRateMessage? {
        try? JSONDecoder().decode(LiveHeartRateMessage.self, from: data)
    }

    /// WatchConnectivity `sendMessage` needs a property-list dictionary.
    var dictionary: [String: Any] {
        ["kind": kind.rawValue, "bpm": bpm, "at": measuredAt.timeIntervalSince1970]
    }

    init(kind: Kind, bpm: Double, measuredAt: Date) {
        self.kind = kind
        self.bpm = bpm
        self.measuredAt = measuredAt
    }

    init?(dictionary: [String: Any]) {
        guard let raw = dictionary["kind"] as? String, let kind = Kind(rawValue: raw),
              let at = dictionary["at"] as? Double else { return nil }
        self.init(kind: kind, bpm: dictionary["bpm"] as? Double ?? 0, measuredAt: Date(timeIntervalSince1970: at))
    }
}
