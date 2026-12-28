import Foundation

/// How a new player starts: washed up on a bare beach with a wrecked hull, a few crates and one castaway.
/// Points light a fire, salvage the wreck, raise a lean-to and set a fishing spot; meeting the week's goal
/// launches a raft built from the scraps. The moment the camp is finished the village opens, even mid-workout, and
/// every point after that builds it. Worked out from the first week's points alone, like the rest of the harbor.
struct ShipwreckCamp: Equatable {
    enum Step: Int, CaseIterable, Comparable {
        case campfire, salvage, leanTo, fishingSpot, raft

        static func < (a: Step, b: Step) -> Bool { a.rawValue < b.rawValue }
    }

    /// First-week points each camp step needs. The raft needs the week's goal instead.
    /// The fire is cheap on purpose: a few minutes of the first workout light it.
    static let thresholds: [Step: Double] = [.campfire: 3, .salvage: 12, .leanTo: 25, .fishingSpot: 40]
    /// Fish the raft brings back from its first trip.
    static let firstCatch = 15.0

    let founder: HarborFounder?
    /// First-week points the camp takes. Everything past it goes to the village.
    static let fullCost = 40.0

    /// A first goal smaller than the camp finishes it, so there's never a gap where points do nothing.
    static func cost(target: Double) -> Double { target > 0 ? min(target, fullCost) : fullCost }

    /// True while the first week is still open: there are no sharks.
    let isActive: Bool
    /// Points from the first week.
    let points: Double
    /// Points this camp takes before the village opens.
    var cost = ShipwreckCamp.fullCost
    /// The first week's goal was met: the raft sailed and came back.
    let launched: Bool
    /// How far along the raft is, 0...1, for drawing its frame.
    let raftFraction: Double

    /// Nothing left to do but the raft: the village is open.
    var isFinished: Bool { launched || points + 1e-9 >= cost }

    var built: [Step] {
        if launched { return Step.allCases }
        if isFinished { return Step.allCases.filter { $0 != .raft } }
        return Step.allCases.filter { step in
            guard let need = Self.thresholds[step] else { return false }
            return points + 1e-9 >= need
        }
    }

    func isBuilt(_ step: Step) -> Bool { built.contains(step) }

    /// The next thing the camp is working on, or nil once the raft is away.
    var nextStep: Step? { Step.allCases.first { !isBuilt($0) } }

    var isFireLit: Bool { isBuilt(.campfire) }

    /// Points left before `step` is done, for every step but the raft (that's the weekly goal).
    func pointsToGo(_ step: Step) -> Int? {
        guard let need = Self.thresholds[step] else { return nil }
        return max(Int((need - points).rounded(.up)), 0)
    }

    /// Progress from the previous step to the next one, 0...1.
    var stepFraction: Double {
        guard let next = nextStep else { return 1 }
        guard let need = Self.thresholds[next] else { return raftFraction }
        let previous = Step(rawValue: next.rawValue - 1).flatMap { Self.thresholds[$0] } ?? 0
        return min(max((points - previous) / max(need - previous, 1), 0), 1)
    }

    func name(_ step: Step) -> String { Self.name(step, founder: founder) }

    static func name(_ step: Step, founder: HarborFounder?) -> String {
        switch step {
        case .campfire: return founder == .builder ? "Stone fire ring" : "Campfire"
        case .salvage: return founder == .builder ? "Salvage the timbers" : "Salvage the hull"
        case .leanTo:
            switch founder {
            case .fisher: return "Sailcloth lean-to"
            case .builder: return "Plank lean-to"
            case .ranger: return "Palm-leaf lean-to"
            case nil: return "Lean-to"
            }
        case .fishingSpot:
            switch founder {
            case .fisher: return "Net off the rocks"
            case .builder: return "Stone fish trap"
            case .ranger: return "Spear rock"
            case nil: return "Fishing rocks"
            }
        case .raft: return raftName(founder: founder)
        }
    }

    static func raftName(founder: HarborFounder?) -> String {
        switch founder {
        case .fisher: "Fishing raft"
        case .builder: "Plank boat"
        case .ranger: "Dugout canoe"
        case nil: "Raft"
        }
    }

    /// What washed up with the castaway. Flavor only: every kit builds at the same pace.
    static func startingKit(founder: HarborFounder?) -> String {
        switch founder {
        case .fisher: "a roll of net and a sail"
        case .builder: "a toolbox and loose planks"
        case .ranger: "an axe and a coil of rope"
        case nil: "a crate and some rope"
        }
    }

    /// The first week's landmark: the raft, back from its first trip.
    static func raftLandmark(founder: HarborFounder?) -> HarborLandmark {
        HarborLandmark(index: 0, kind: .raft, name: raftName(founder: founder), line: "Out past the reef and back with the first catch. Someone came with her.")
    }
}

/// Lookouts, nets and a tower that cut what sharks take. Built from harbor points (never from a goal week),
/// so effort in a missed week still makes the next raid smaller.
struct HarborDefenses: Equatable {
    enum Kind: Int, CaseIterable {
        case lookout, nets, signalTower, harpoonTower, catapult, cannonTower, stormBell, seaDragon

        var name: String {
            switch self {
            case .lookout: "Lookout post"
            case .nets: "Shark nets"
            case .signalTower: "Signal tower"
            case .harpoonTower: "Harpoon tower"
            case .catapult: "Catapult"
            case .cannonTower: "Cannon tower"
            case .stormBell: "Storm bell"
            case .seaDragon: "Sea dragon"
            }
        }

        var line: String {
            switch self {
            case .lookout: "Fins get spotted early."
            case .nets: "The bay stays half closed."
            case .signalTower: "The whole coast is watched."
            case .harpoonTower: "One warning shot is usually enough."
            case .catapult: "Makes a very big splash."
            case .cannonTower: "Heard in the next bay."
            case .stormBell: "Sharks can't stand the sound."
            case .seaDragon: "She likes it here. Sharks don't."
            }
        }
    }

    /// Harbor points each defense needs, in order.
    static let thresholds: [Double] = [40, 150, 350, 700, 1200, 1900, 2800, 4200]
    /// Share of a shark's take that still gets through, by how many defenses stand.
    static let lossFactor: [Double] = [1, 0.7, 0.45, 0.25, 0.22, 0.19, 0.16, 0.13, 0.1]
    static func loss(_ standing: Int) -> Double { lossFactor[min(max(standing, 0), lossFactor.count - 1)] }

    /// Harbor points that count toward defenses (a shipwreck's camp doesn't).
    let points: Double
    /// Defenses an earlier build of the app already showed.
    var kept = 0

    static func tier(for points: Double) -> Int {
        thresholds.filter { points + 1e-9 >= $0 }.count
    }

    var tier: Int { min(max(Self.tier(for: points), kept), Self.thresholds.count) }
    var built: [Kind] { Kind.allCases.filter { $0.rawValue < tier } }
    var next: Kind? { Kind(rawValue: tier) }
    var lossFactor: Double { Self.lossFactor[tier] }

    var pointsToNext: Int? {
        guard tier < Self.thresholds.count else { return nil }
        return max(Int((Self.thresholds[tier] - points).rounded(.up)), 0)
    }

    var fractionToNext: Double {
        guard tier < Self.thresholds.count else { return 1 }
        let previous = tier == 0 ? 0 : Self.thresholds[tier - 1]
        return min(max((points - previous) / (Self.thresholds[tier] - previous), 0), 1)
    }
}
