import Foundation

/// Who settled the island. Picked once, it changes what the harbor builds and how it looks,
/// never how fast effort turns into planks.
enum HarborFounder: String, Codable, CaseIterable, Identifiable {
    case fisher, builder, ranger

    var id: String { rawValue }

    var name: String {
        switch self {
        case .fisher: "The Fisher"
        case .builder: "The Builder"
        case .ranger: "The Ranger"
        }
    }

    var pitch: String {
        switch self {
        case .fisher: "Boats and a pier first. 20% more fish."
        case .builder: "Walls and a lighthouse early. Sharks steal half as much."
        case .ranger: "A watchtower in the woods. Never more than two sharks."
        }
    }

    var perk: String {
        switch self {
        case .fisher: "+20% fish"
        case .builder: "Raids steal half"
        case .ranger: "Sharks max 2, bite less"
        }
    }

    var symbol: String {
        switch self {
        case .fisher: "sailboat.fill"
        case .builder: "building.columns.fill"
        case .ranger: "tree.fill"
        }
    }
}

// MARK: - Collectibles

enum CollectibleRarity: Int, Codable, CaseIterable, Comparable {
    case common, rare, epic, legendary

    static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }

    var name: String {
        switch self {
        case .common: "Common"
        case .rare: "Rare"
        case .epic: "Epic"
        case .legendary: "Legendary"
        }
    }

    /// Planks a duplicate breaks down into.
    var duplicatePlanks: Int {
        switch self {
        case .common: 4
        case .rare: 8
        case .epic: 16
        case .legendary: 30
        }
    }
}

enum CollectibleSet: String, Codable, CaseIterable, Identifiable {
    case boats, figureheads, lighthouses, creatures, banners

    var id: String { rawValue }

    var name: String {
        switch self {
        case .boats: "Boat designs"
        case .figureheads: "Figureheads"
        case .lighthouses: "Lighthouse styles"
        case .creatures: "Sea creatures"
        case .banners: "Banners"
        }
    }

    var symbol: String {
        switch self {
        case .boats: "sailboat"
        case .figureheads: "person.bust"
        case .lighthouses: "light.beacon.max"
        case .creatures: "fish"
        case .banners: "flag"
        }
    }
}

struct Collectible: Equatable, Hashable, Identifiable {
    let id: String
    let set: CollectibleSet
    let name: String
    let rarity: CollectibleRarity
}

enum CollectibleCatalog {
    static let all: [Collectible] = {
        func items(_ set: CollectibleSet, _ entries: [(String, CollectibleRarity)]) -> [Collectible] {
            entries.map { name, rarity in
                let slug = name.lowercased().replacingOccurrences(of: " ", with: "-")
                return Collectible(id: "\(set.rawValue).\(slug)", set: set, name: name, rarity: rarity)
            }
        }
        return items(.boats, [
            ("Driftwood dory", .common), ("Reed canoe", .common), ("Patchwork skiff", .common),
            ("Red sloop", .rare), ("Twin-hull catamaran", .rare),
            ("Junk rigger", .epic), ("Clipper", .epic),
            ("Golden galleon", .legendary),
        ]) + items(.figureheads, [
            ("Gull", .common), ("Seal", .common), ("Crab", .common), ("Otter", .common), ("Dolphin", .common),
            ("Owl", .rare), ("Lion", .rare), ("Swan", .rare),
            ("Mermaid", .epic), ("Kraken", .epic), ("Dragon", .epic),
            ("Phoenix", .legendary),
        ]) + items(.lighthouses, [
            ("Striped tower", .common), ("Fieldstone", .common),
            ("Lantern post", .rare), ("Spiral", .rare),
            ("Crystal", .epic),
            ("Starlight", .legendary),
        ]) + items(.creatures, [
            ("Clownfish", .common), ("Starfish", .common), ("Pufferfish", .common),
            ("Sea turtle", .rare), ("Manta ray", .rare), ("Octopus", .rare),
            ("Narwhal", .epic), ("Orca", .epic),
            ("Leviathan", .legendary), ("Blue whale", .legendary),
        ]) + items(.banners, [
            ("Anchor", .common), ("Wave", .common), ("Gull crest", .common),
            ("Compass", .rare), ("Trident", .rare),
            ("Sunburst", .epic), ("Storm", .epic),
            ("Aurora", .legendary),
        ])
    }()

    static let byID: [String: Collectible] = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    static func items(in set: CollectibleSet) -> [Collectible] { all.filter { $0.set == set } }

    static func items(of rarity: CollectibleRarity) -> [Collectible] { all.filter { $0.rarity == rarity } }
}

// MARK: - Chests

/// A chest is earned by heart-rate zone time, never bought. What's inside is rolled from the player's ID and
/// the chest's own ID, so it's the same however many times the app is opened or refreshed.
struct HarborChest: Equatable, Identifiable {
    enum Kind: String, Codable {
        /// Every 30 minutes at easy effort or harder.
        case zone
        /// A session with 45+ minutes at easy or tempo effort.
        case longEasy
        /// The weekly goal. Bigger, with a guaranteed rare or better.
        case weeklyGoal
        /// Each mark passed after the weekly goal.
        case extraMile
    }

    /// `<week key>-<kind>-<n>`, stable for the life of the install.
    let id: String
    let kind: Kind
    let weekKey: Int
    let contents: [Collectible]

    var title: String {
        switch kind {
        case .zone: "Zone chest"
        case .longEasy: "Long haul chest"
        case .weeklyGoal: "Weekly goal chest"
        case .extraMile: "Bonus chest"
        }
    }

    var reason: String {
        switch kind {
        case .zone: "30 minutes in your zones"
        case .longEasy: "A 45-minute easy session"
        case .weeklyGoal: "You hit your weekly goal"
        case .extraMile: "You kept going past your goal"
        }
    }

    static let zoneMinutesPerChest = 30.0
    static let maxZoneChestsPerWeek = 12
    static let maxLongEasyChestsPerWeek = 3

    /// Chests a week's activity has earned, in a fixed order.
    static func earned(weekKey: Int, activity: HarborActivity, goalMet: Bool, marks: Int = 0, playerID: String) -> [HarborChest] {
        var chests: [HarborChest] = []
        let zoneCount = min(Int(((activity.zoneMinutes + 1e-9) / zoneMinutesPerChest).rounded(.down)), maxZoneChestsPerWeek)
        for n in 0..<zoneCount { chests.append(make(.zone, n, weekKey, playerID)) }
        for n in 0..<min(activity.longEasySessions, maxLongEasyChestsPerWeek) { chests.append(make(.longEasy, n, weekKey, playerID)) }
        if goalMet { chests.append(make(.weeklyGoal, 0, weekKey, playerID)) }
        for n in 0..<max(marks, 0) { chests.append(make(.extraMile, n, weekKey, playerID)) }
        return chests
    }

    static func make(_ kind: Kind, _ n: Int, _ weekKey: Int, _ playerID: String) -> HarborChest {
        let id = "\(weekKey)-\(kind.rawValue)-\(n)"
        return HarborChest(id: id, kind: kind, weekKey: weekKey, contents: roll(chestID: id, kind: kind, playerID: playerID))
    }

    /// Odds for a normal slot; the weekly chest's first slot skips commons.
    static func roll(chestID: String, kind: Kind, playerID: String) -> [Collectible] {
        let slots = kind == .weeklyGoal ? 3 : 1
        return (0..<slots).map { slot in
            var random = HarborRandom(seed: "\(playerID)|\(chestID)|\(slot)")
            let roll = random.unit()
            let rarity: CollectibleRarity
            if kind == .weeklyGoal && slot == 0 {
                rarity = roll < 0.60 ? .rare : roll < 0.90 ? .epic : .legendary
            } else {
                rarity = roll < 0.62 ? .common : roll < 0.89 ? .rare : roll < 0.98 ? .epic : .legendary
            }
            let pool = CollectibleCatalog.items(of: rarity)
            return pool[random.pick(below: pool.count)]
        }
    }
}

/// Everything the chests have handed out. Counts are kept per item, so the duplicate total is the same in any order.
struct HarborCollection: Equatable {
    private(set) var counts: [String: Int] = [:]

    init(chests: [HarborChest] = []) {
        add(chests)
    }

    mutating func add(_ chests: [HarborChest]) {
        for chest in chests {
            for item in chest.contents { counts[item.id, default: 0] += 1 }
        }
    }

    var owned: Set<String> { Set(counts.keys) }
    var uniqueCount: Int { counts.count }

    func owns(_ item: Collectible) -> Bool { counts[item.id] != nil }

    func count(in set: CollectibleSet) -> Int {
        counts.keys.filter { CollectibleCatalog.byID[$0]?.set == set }.count
    }

    /// Every copy past the first breaks down into planks.
    var duplicatePlanks: Int {
        counts.reduce(0) { total, entry in
            guard let item = CollectibleCatalog.byID[entry.key] else { return total }
            return total + max(entry.value - 1, 0) * item.rarity.duplicatePlanks
        }
    }

    /// Per set, how many distinct pieces are owned (for a friend's link).
    var setCounts: [String: Int] {
        Dictionary(uniqueKeysWithValues: CollectibleSet.allCases.map { ($0.rawValue, count(in: $0)) })
    }
}

extension Array where Element == HarborChest {
    /// "chestID#slot" for every item that was the first copy, going through chests in earned order.
    /// For display only: the duplicate planks themselves come from per-item counts and don't depend on order.
    func firstCopySlots() -> Set<String> {
        var seen = Set<String>()
        var firsts = Set<String>()
        for chest in self {
            for (slot, item) in chest.contents.enumerated() where seen.insert(item.id).inserted {
                firsts.insert("\(chest.id)#\(slot)")
            }
        }
        return firsts
    }
}

// MARK: - Side quests

/// Optional weekly challenges, judged by workout type from heart rate and recorded workouts. Never steps.
/// Each one finished adds a building to its own branch, so two harbors with the same points still grow apart.
enum SideQuest: String, CaseIterable, Identifiable {
    case intervals, longEasy, strength

    var id: String { rawValue }

    var title: String {
        switch self {
        case .intervals: "Interval hunter"
        case .longEasy: "The long haul"
        case .strength: "Heavy lifting"
        }
    }

    var detail: String {
        switch self {
        case .intervals: "3 interval sessions"
        case .longEasy: "One 45-minute easy session"
        case .strength: "2 strength sessions"
        }
    }

    var goal: Int {
        switch self {
        case .intervals: 3
        case .longEasy: 1
        case .strength: 2
        }
    }

    var branch: HarborBranch {
        switch self {
        case .intervals: .trainingGround
        case .longEasy: .market
        case .strength: .shipyard
        }
    }

    func progress(in activity: HarborActivity) -> Int {
        switch self {
        case .intervals: activity.intervalSessions
        case .longEasy: activity.longEasySessions
        case .strength: activity.strengthSessions
        }
    }

    func isDone(in activity: HarborActivity) -> Bool { progress(in: activity) >= goal }
}

struct SideQuestProgress: Equatable, Identifiable {
    let quest: SideQuest
    let progress: Int

    var id: String { quest.id }
    var done: Bool { progress >= quest.goal }
    var fraction: Double { min(Double(progress) / Double(quest.goal), 1) }
}

enum HarborBranch: String, CaseIterable, Identifiable {
    case shipyard, trainingGround, market

    var id: String { rawValue }

    var name: String {
        switch self {
        case .shipyard: "Shipyard"
        case .trainingGround: "Training ground"
        case .market: "Market"
        }
    }

    private var tiers: [String] {
        switch self {
        case .shipyard: ["Slipway", "Shipwright's shed", "Dry dock", "Rope walk", "Great shipyard"]
        case .trainingGround: ["Sparring ring", "Rope climb", "Training ground", "Obstacle course", "Arena"]
        case .market: ["Fruit stand", "Spice stall", "Market row", "Trading post", "Grand bazaar"]
        }
    }

    func buildName(tier: Int) -> String {
        tier < tiers.count ? tiers[tier] : "\(name) \(tier - tiers.count + 2)"
    }
}

struct HarborBranchBuild: Equatable, Identifiable {
    let branch: HarborBranch
    let tier: Int
    var id: String { "\(branch.rawValue)-\(tier)" }
    var name: String { branch.buildName(tier: tier) }
}
