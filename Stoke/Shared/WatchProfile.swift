import Foundation

/// Something the next points will bring, and the week total that brings it.
struct HarborMilestone: Codable, Equatable {
    var at: Double
    var name: String
}

/// What the iPhone tells the Watch, so the Watch can show zones and points by itself, even out of the phone's range.
struct WatchProfile: Codable, Equatable {
    var age: Int
    var gender: UserGender
    var restingHeartRate: Double?
    var weekPoints: Int
    var weekTarget: Int
    /// When this week's numbers stop being true.
    var weekEnds: Date
    /// What's coming up on the island, soonest first, so the Watch can call each one out by itself.
    /// Optional: a profile saved by an older version has none.
    var milestones: [HarborMilestone]?

    var zones: HeartRateZones {
        HeartRateZones.compute(age: age, gender: gender, restingHeartRate: restingHeartRate)
    }

    private static let key = "profile"
    private static let erasedKey = "profileErased"

    /// Sent when everything is deleted on the iPhone, so the Watch forgets its copy too.
    static var erased: [String: Any] { [erasedKey: true] }
    static func isErased(_ dictionary: [String: Any]) -> Bool { dictionary[erasedKey] as? Bool == true }

    /// WatchConnectivity carries property lists.
    var dictionary: [String: Any] {
        guard let data = try? JSONEncoder().encode(self) else { return [:] }
        return [Self.key: data]
    }

    init(age: Int, gender: UserGender, restingHeartRate: Double?, weekPoints: Int, weekTarget: Int, weekEnds: Date, milestones: [HarborMilestone]? = nil) {
        self.age = age
        self.gender = gender
        self.restingHeartRate = restingHeartRate
        self.weekPoints = weekPoints
        self.weekTarget = weekTarget
        self.weekEnds = weekEnds
        self.milestones = milestones
    }

    init?(dictionary: [String: Any]) {
        guard let data = dictionary[Self.key] as? Data,
              let profile = try? JSONDecoder().decode(WatchProfile.self, from: data) else { return nil }
        self = profile
    }
}
