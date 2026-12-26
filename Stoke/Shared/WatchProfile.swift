import Foundation

/// What the iPhone tells the Watch, so the Watch can show zones and points by itself, even out of the phone's range.
struct WatchProfile: Codable, Equatable {
    var age: Int
    var gender: UserGender
    var restingHeartRate: Double?
    var weekPoints: Int
    var weekTarget: Int
    /// When this week's numbers stop being true.
    var weekEnds: Date

    var zones: HeartRateZones {
        HeartRateZones.compute(age: age, gender: gender, restingHeartRate: restingHeartRate)
    }

    private static let key = "profile"

    /// WatchConnectivity carries property lists.
    var dictionary: [String: Any] {
        guard let data = try? JSONEncoder().encode(self) else { return [:] }
        return [Self.key: data]
    }

    init(age: Int, gender: UserGender, restingHeartRate: Double?, weekPoints: Int, weekTarget: Int, weekEnds: Date) {
        self.age = age
        self.gender = gender
        self.restingHeartRate = restingHeartRate
        self.weekPoints = weekPoints
        self.weekTarget = weekTarget
        self.weekEnds = weekEnds
    }

    init?(dictionary: [String: Any]) {
        guard let data = dictionary[Self.key] as? Data,
              let profile = try? JSONDecoder().decode(WatchProfile.self, from: data) else { return nil }
        self = profile
    }
}
