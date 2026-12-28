import Foundation

/// The fortress in the middle of the island. Every point the island ever earned raises it, and it never drops a level.
struct HarborFortress: Equatable {
    struct Level: Equatable {
        let name: String
        let line: String
        /// Island points it takes.
        let points: Double
    }

    /// The hall comes in the first week. After that each level is a longer climb than the last: at an ordinary
    /// 140 points a week the stone walls arrive around week six, the citadel a few months in, and the crown near a year.
    static let levels: [Level] = [
        Level(name: "Timber hall", line: "Four walls, a roof and a fire. It's a start.", points: 40),
        Level(name: "Timber fort", line: "A second floor, and sharpened logs all the way round.", points: 220),
        Level(name: "Stone hall", line: "Built to outlast every storm.", points: 840),
        Level(name: "Stone keep", line: "High walls, two gate towers, and a view of the whole bay.", points: 1500),
        Level(name: "Citadel", line: "Five towers. Ships see it before they see the island.", points: 2600),
        Level(name: "High citadel", line: "Taller towers and turrets, under blue roofs.", points: 4000),
        Level(name: "Golden citadel", line: "Every roof is gold.", points: 5800),
        Level(name: "Crowned citadel", line: "White walls, a crown of gold, and a light that never goes out.", points: 8000),
    ]

    var points = 0.0
    /// The highest level the player has watched go up. A correction to the points can't knock it down again.
    var reached = 0
    /// Draws this level instead, until the player is there to watch the new one land.
    var holding: Int?

    static func level(for points: Double) -> Int { levels.prefix { points + 1e-9 >= $0.points }.count }

    var level: Int { min(max(Self.level(for: points), reached), Self.levels.count) }
    /// What stands on the island now. 0 is the ruin it's built on.
    var shown: Int { min(holding ?? level, Self.levels.count) }

    var current: Level? { level > 0 ? Self.levels[level - 1] : nil }
    /// Nil once it can't get any grander.
    var next: Level? { level < Self.levels.count ? Self.levels[level] : nil }

    var pointsToGo: Int { next.map { max(Int(($0.points - points).rounded(.up)), 1) } ?? 0 }

    /// How far from this level to the next, 0...1.
    var fraction: Double {
        guard let next else { return 1 }
        let from = current?.points ?? 0
        return min(max((points - from) / (next.points - from), 0), 1)
    }
}
