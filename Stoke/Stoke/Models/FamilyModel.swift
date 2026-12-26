import Foundation
import Observation

/// One person's week, as they chose to send it. There's no server: a snapshot travels as a link inside a message,
/// and opening it adds that person to your family board. Sending again updates their numbers.
struct FamilySnapshot: Codable, Equatable, Identifiable {
    /// The sender's stable random id, so a second link from the same person updates them instead of adding a copy.
    var id: String
    var name: String
    /// Percent of *their own* goal, so a beginner and a marathoner can fairly share a board.
    var percent: Int
    var earned: Int
    var target: Int
    var streak: Int
    var weekNumber: Int
    /// Start of the Saturday that ends the week this snapshot is about (seconds since 1970).
    var weekEnd: Double
    var litDays: Int
    var days: Int
    /// Projects finished in their harbor.
    var buildings: Int
    var sentAt: Double
    /// Optional harbor details so a visit can draw their real harbor. Older links omit these.
    var landmarks: Int? = nil
    var boats: Int? = nil
    var villagers: Int? = nil
    /// Their founder (`HarborFounder` raw value), so a visit draws their style of harbor.
    var founder: String? = nil
    /// Distinct collectibles owned per set (`CollectibleSet` raw value), e.g. figureheads: 8.
    var collection: [String: Int]? = nil

    static let maxNameLength = 24

    /// Owned / total per set, in catalog order, for a friend's card.
    var collectionCounts: [(set: CollectibleSet, owned: Int, total: Int)] {
        guard let collection else { return [] }
        return CollectibleSet.allCases.map { set in
            (set, collection[set.rawValue] ?? 0, CollectibleCatalog.items(in: set).count)
        }
    }

    /// Returns a copy with every field forced into a sane range. Links come from outside the app, so nothing in
    /// one is trusted: names are trimmed and shortened, numbers are clamped, and unusable snapshots are rejected.
    func sanitized() -> FamilySnapshot? {
        let cleanName = String(
            name.unicodeScalars
                .filter { !CharacterSet.controlCharacters.contains($0) && !CharacterSet.newlines.contains($0) }
                .map(Character.init)
        )
        .trimmingCharacters(in: .whitespaces)
        let shortName = String(cleanName.prefix(Self.maxNameLength))

        let cleanID = String(id.prefix(64))
        guard !cleanID.isEmpty, !shortName.isEmpty else { return nil }
        guard weekEnd.isFinite, sentAt.isFinite else { return nil }

        return FamilySnapshot(
            id: cleanID,
            name: shortName,
            percent: min(max(percent, 0), 999),
            earned: min(max(earned, 0), 99_999),
            target: min(max(target, 1), 99_999),
            streak: min(max(streak, 0), 9_999),
            weekNumber: min(max(weekNumber, 1), 9_999),
            weekEnd: weekEnd,
            litDays: min(max(litDays, 0), 7),
            days: min(max(days, 1), 7),
            buildings: min(max(buildings, 0), 999),
            sentAt: sentAt,
            landmarks: landmarks.map { min(max($0, 0), 999) },
            boats: boats.map { min(max($0, 0), 999) },
            villagers: villagers.map { min(max($0, 0), 9_999) },
            founder: founder.flatMap { HarborFounder(rawValue: $0)?.rawValue },
            collection: collection.map { raw in
                var clean: [String: Int] = [:]
                for set in CollectibleSet.allCases {
                    if let owned = raw[set.rawValue] {
                        clean[set.rawValue] = min(max(owned, 0), CollectibleCatalog.items(in: set).count)
                    }
                }
                return clean
            }
        )
    }
}

/// The text that carries a snapshot between phones: `stoke://family?d=<base64url JSON>`.
enum FamilyLink {
    static let scheme = "stoke"
    static let host = "family"
    /// A real snapshot is a few hundred bytes. Anything much larger isn't one.
    static let maxPayloadBytes = 2_048

    static func url(for snapshot: FamilySnapshot) -> URL? {
        guard let json = try? JSONEncoder().encode(snapshot) else { return nil }
        var components = URLComponents()
        components.scheme = scheme
        components.host = host
        components.queryItems = [URLQueryItem(name: "d", value: base64URL(json))]
        return components.url
    }

    static func snapshot(from url: URL) -> FamilySnapshot? {
        guard url.scheme?.lowercased() == scheme, url.host?.lowercased() == host,
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let encoded = components.queryItems?.first(where: { $0.name == "d" })?.value,
              encoded.utf8.count <= maxPayloadBytes * 2,
              let data = dataFromBase64URL(encoded), data.count <= maxPayloadBytes,
              let decoded = try? JSONDecoder().decode(FamilySnapshot.self, from: data)
        else { return nil }
        return decoded.sanitized()
    }

    /// Finds a Stoke link anywhere in pasted text ("Add me! stoke://family?d=...").
    static func snapshot(fromText text: String) -> FamilySnapshot? {
        for token in text.split(whereSeparator: { $0.isWhitespace }) {
            let piece = String(token).trimmingCharacters(in: CharacterSet(charactersIn: "<>\"'()"))
            if let url = URL(string: piece), let snapshot = snapshot(from: url) {
                return snapshot
            }
        }
        return nil
    }

    private static func base64URL(_ data: Data) -> String {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    private static func dataFromBase64URL(_ string: String) -> Data? {
        var base64 = string
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        while base64.count % 4 != 0 { base64.append("=") }
        return Data(base64Encoded: base64)
    }
}

/// How the board reads, as pure functions so the rules are testable.
enum FamilyBoard {
    /// Everyone's snapshot for the week that's on screen now, best percent first; last week's snapshots after.
    /// No rank numbers anywhere. The order is the only ranking, and an old snapshot never outranks a current one.
    static func ordered(_ members: [FamilySnapshot], currentWeekEnd: Date, calendar: Calendar = .current) -> [FamilySnapshot] {
        let target = calendar.startOfDay(for: currentWeekEnd).timeIntervalSince1970
        func isCurrent(_ m: FamilySnapshot) -> Bool { abs(m.weekEnd - target) < 1 }
        return members.sorted { a, b in
            let ac = isCurrent(a), bc = isCurrent(b)
            if ac != bc { return ac }
            if a.percent != b.percent { return a.percent > b.percent }
            return a.name.localizedCaseInsensitiveCompare(b.name) == .orderedAscending
        }
    }

    static func isCurrent(_ member: FamilySnapshot, currentWeekEnd: Date, calendar: Calendar = .current) -> Bool {
        abs(member.weekEnd - calendar.startOfDay(for: currentWeekEnd).timeIntervalSince1970) < 1
    }

    /// "2 of 3 at goal". Counts only people whose snapshot is this week's.
    static func atGoal(_ members: [FamilySnapshot], currentWeekEnd: Date) -> (met: Int, total: Int) {
        let current = members.filter { isCurrent($0, currentWeekEnd: currentWeekEnd) }
        return (current.filter { $0.percent >= 100 }.count, current.count)
    }
}

/// The people on your board. Saved on this phone only.
@Observable
@MainActor
final class FamilyStore {
    enum Outcome: Equatable {
        case added, updated, ignoredSelf, ignoredOlder, boardFull
    }

    static let maxMembers = 12

    private enum Keys {
        static let members = "family.members"
        static let myID = "family.myId"
    }

    private(set) var members: [FamilySnapshot] = []
    /// A link that was just opened and is waiting for the person to say yes.
    var pendingInvite: FamilySnapshot?

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: Keys.members),
           let decoded = try? JSONDecoder().decode([FamilySnapshot].self, from: data) {
            members = decoded.compactMap { $0.sanitized() }
        }
    }

    /// This phone's id, made once. It rides along in links you send.
    var myID: String {
        if let existing = defaults.string(forKey: Keys.myID), !existing.isEmpty { return existing }
        let fresh = UUID().uuidString
        defaults.set(fresh, forKey: Keys.myID)
        return fresh
    }

    func isKnown(_ id: String) -> Bool { members.contains { $0.id == id } }

    /// A link was opened. Nothing is saved until `acceptPendingInvite()`.
    func receive(url: URL) {
        guard let snapshot = FamilyLink.snapshot(from: url) else { return }
        pendingInvite = snapshot
    }

    func receive(text: String) -> Bool {
        guard let snapshot = FamilyLink.snapshot(fromText: text) else { return false }
        pendingInvite = snapshot
        return true
    }

    @discardableResult
    func acceptPendingInvite() -> Outcome? {
        guard let invite = pendingInvite else { return nil }
        pendingInvite = nil
        return add(invite)
    }

    func declinePendingInvite() { pendingInvite = nil }

    @discardableResult
    func add(_ incoming: FamilySnapshot) -> Outcome {
        guard let snapshot = incoming.sanitized() else { return .ignoredOlder }
        if snapshot.id == myID { return .ignoredSelf }

        if let index = members.firstIndex(where: { $0.id == snapshot.id }) {
            // A delayed or re-forwarded older message must never overwrite newer numbers.
            guard snapshot.sentAt >= members[index].sentAt else { return .ignoredOlder }
            members[index] = snapshot
            save()
            return .updated
        }
        guard members.count < Self.maxMembers else { return .boardFull }
        members.append(snapshot)
        save()
        return .added
    }

    func remove(id: String) {
        members.removeAll { $0.id == id }
        save()
    }

    /// Used by "Delete all Stoke data".
    func resetAll() {
        members = []
        pendingInvite = nil
        defaults.removeObject(forKey: Keys.members)
        defaults.removeObject(forKey: Keys.myID)
    }

    private func save() {
        if let data = try? JSONEncoder().encode(members) {
            defaults.set(data, forKey: Keys.members)
        }
    }
}
