import Foundation

/// The camp game. Cardio produces resources every day; the valley rebuilds itself from that stock.
/// Pure rules only; storage lives in `SettlementStore`.
///
/// Design rules (kept on purpose, don't loosen without thinking about the feel):
/// - Gathering is instant: every fresh minute in Health shows up in the camp on the next refresh.
/// - Each day has a haul cap, so one heroic workout can't finish the camp. Days add up over the week.
/// - Early roofs rise from materials alone; later roofs need a week unlock. The player watches, not manages.
/// - Missed weeks let the Wilds claim unsecured stock — buildings never lose levels.
enum SettlementRules {
    /// Wood per minute in easy aerobic (zone 2) at camp level 1, balanced focus.
    static let woodPerEasyMinute: Double = 1
    /// Stone per minute in tempo, brisk, and very hard, and per credited minute of lifting.
    static let stonePerHardMinute: Double = 1
    /// Most wood one day can yield (about 45 easy minutes). Bigger camps raise this via benefits.
    static let dailyWoodCap: Double = 45
    /// Most stone one day can yield.
    static let dailyStoneCap: Double = 30
    /// Every this many goal weeks in a row grants a bonus build.
    static let streakBonusEvery = 4
    /// How many plots the camp has. Once they're full, the card says so instead of pretending.
    static var plotCount: Int { SettlementLayout.plots.count }

    /// Where today's minutes lean. Applied when Health is read (app open or background), so you don't
    /// need Stoke on screen during the Stairmaster.
    static func haul(
        zoneMinutes: [String: Double],
        focus: WorkoutFocus = .balanced,
        campLevel: Int = 1,
        warriorLevel: Int = 0
    ) -> DailyHaul {
        let boost = rateBoost(campLevel: campLevel, warriorLevel: warriorLevel)
        let lean = focus.multipliers
        let woodRate = woodPerEasyMinute * boost * lean.wood
        let stoneRate = stonePerHardMinute * boost * lean.stone
        let wood = min((zoneMinutes["zone2"] ?? 0) * woodRate, dailyWoodCap * lean.woodCapScale)
        let hardMinutes = (zoneMinutes["zone3"] ?? 0) + (zoneMinutes["zone4"] ?? 0) + (zoneMinutes["zone5"] ?? 0)
            + (zoneMinutes["liftCredit"] ?? 0)
        let stone = min(hardMinutes * stoneRate, dailyStoneCap * lean.stoneCapScale)
        return DailyHaul(wood: wood.rounded(), stone: stone.rounded())
    }

    /// Higher camp / trained gatherers make each minute worth a little more. Personal HR zones still
    /// decide which minutes are "easy" vs "hard"; this only scales the payout.
    static func rateBoost(campLevel: Int, warriorLevel: Int) -> Double {
        1
            + 0.05 * Double(max(campLevel - 1, 0))
            + 0.08 * Double(max(warriorLevel, 0))
    }
}

/// Player choice for how today's Health minutes feed the camp. Not a second data source — same minutes,
/// different split. Change it anytime; the next Health sync re-reads with the new lean (max-merge, never doubles).
enum WorkoutFocus: String, CaseIterable, Identifiable, Codable {
    case balanced
    case timber
    case quarry

    var id: String { rawValue }

    var title: String {
        switch self {
        case .balanced: return "Both"
        case .timber: return "Wood"
        case .quarry: return "Stone"
        }
    }

    var blurb: String {
        switch self {
        case .balanced: return "Easy minutes → wood. Harder minutes → stone."
        case .timber: return "Lean this week's minutes toward wood."
        case .quarry: return "Lean this week's minutes toward stone."
        }
    }

    var multipliers: (wood: Double, stone: Double, woodCapScale: Double, stoneCapScale: Double) {
        switch self {
        case .balanced: return (1, 1, 1, 1)
        case .timber: return (1.45, 0.55, 1.15, 0.85)
        case .quarry: return (0.55, 1.45, 0.85, 1.15)
        }
    }
}

struct DailyHaul: Codable, Equatable {
    var wood: Double
    var stone: Double
}

struct Cost: Codable, Equatable {
    var wood: Int
    var stone: Int
}

enum BuildingKind: String, Codable, CaseIterable, Identifiable {
    case campfire
    case shelter
    case lodge
    case kitchen
    case garden
    case well
    case workshop
    case cabin
    case farm
    case cottage

    var id: String { rawValue }

    var title: String {
        switch self {
        // Display = Prompt 3 coastal settlement. Raw values stay stable so saves keep working.
        case .campfire: return "Campfire"
        case .shelter: return "Fisherman's Hut"
        case .lodge: return "Fishing Dock"
        case .kitchen: return "Lumber Yard"
        case .garden: return "Farm"
        case .well: return "Lighthouse"
        case .workshop: return "Training Grounds"
        case .cabin: return "Cottages"
        case .farm: return "Town Hall"
        case .cottage: return "Cottage"
        }
    }

    var blurb: String {
        switch self {
        case .campfire: return "Stone ring on the sand. Sparks when you move — the cove’s first heartbeat."
        case .shelter: return "Weathered timber hut with nets and a terracotta roof."
        case .lodge: return "Wooden pier into turquoise water. Boats and barrels land here."
        case .kitchen: return "Stacked logs, workbenches, and timber ready for the rebuild."
        case .garden: return "Crop rows, a small barn, and fences on the coastal plot."
        case .well: return "White stone tower — the cove’s tallest landmark."
        case .workshop: return "Open-air training yard. Bars, benches, and banners — not a mall gym."
        case .cabin: return "Homes along the shore, from tents to whitewash cottages."
        case .farm: return "Stone hall with timber accents — the settlement’s center. Market stalls gather outside."
        case .cottage: return "Another coastal home — tent, timber, then whitewash."
        }
    }

    /// Cost for this kind. Cottages get pricier with each one, so the camp keeps a sense of effort.
    static func cost(for kind: BuildingKind, cottagesBuilt: Int = 0) -> Cost {
        switch kind {
        case .campfire: return Cost(wood: 0, stone: 0)
        case .shelter: return Cost(wood: 30, stone: 0)
        case .lodge: return Cost(wood: 45, stone: 15)
        case .kitchen: return Cost(wood: 35, stone: 20)
        case .garden: return Cost(wood: 40, stone: 10)
        case .well: return Cost(wood: 20, stone: 40)
        case .workshop: return Cost(wood: 60, stone: 30)
        case .cabin: return Cost(wood: 90, stone: 50)
        case .farm: return Cost(wood: 120, stone: 70)
        case .cottage: return Cost(wood: 60 + 10 * cottagesBuilt, stone: 20 + 5 * cottagesBuilt)
        }
    }

    /// Year-arc build order: spark → early garden → harbor → homes → training → lighthouse → hall.
    /// After these, cottages repeat as filler growth.
    static let plan: [BuildingKind] = [
        .shelter, .lodge, .garden, .kitchen, .cabin, .workshop, .well, .farm,
    ]

    /// What to build next, given what's already standing.
    /// Walks the plan and skips kinds already placed (so inserting Lodge doesn't re-offer Woodlot).
    static func next(afterBuilt built: [BuildingKind]) -> BuildingKind {
        for kind in plan where !built.contains(kind) {
            return kind
        }
        return .cottage
    }
}

/// A fixed plot in the scene. Coordinates are fractions of the scene width and height.
struct SettlementPlot: Equatable {
    let x: Double
    let y: Double
}

enum SettlementLayout {
    /// Landscape coastal cove. y is UIKit fraction from top (flipped in CampScene).
    /// Sand tops out ~SK y 0.22 — keep plot.y ≳ 0.84 so feet stay on beach, never in the bay.
    static let plots: [SettlementPlot] = [
        SettlementPlot(x: 0.42, y: 0.90), // 0 Shore Fire
        SettlementPlot(x: 0.56, y: 0.88), // 1 Hut
        SettlementPlot(x: 0.28, y: 0.89), // 2 Left sand
        SettlementPlot(x: 0.68, y: 0.87), // 3 Right sand
        SettlementPlot(x: 0.16, y: 0.88), // 4 Far left
        SettlementPlot(x: 0.78, y: 0.86), // 5 Far right
        SettlementPlot(x: 0.48, y: 0.85), // 6 Plaza (still on sand)
        SettlementPlot(x: 0.34, y: 0.92), // 7 Inland left
        SettlementPlot(x: 0.60, y: 0.91), // 8 Inland right
        SettlementPlot(x: 0.44, y: 0.94), // 9 Deep inland
        SettlementPlot(x: 0.70, y: 0.93), // 10 Deep right
    ]

    /// Same fill order, packed for the Home porthole.
    static let portholePlots: [SettlementPlot] = [
        SettlementPlot(x: 0.42, y: 0.72),
        SettlementPlot(x: 0.54, y: 0.66),
        SettlementPlot(x: 0.64, y: 0.60),
        SettlementPlot(x: 0.74, y: 0.56),
        SettlementPlot(x: 0.28, y: 0.68),
        SettlementPlot(x: 0.82, y: 0.54),
        SettlementPlot(x: 0.48, y: 0.56),
        SettlementPlot(x: 0.34, y: 0.52),
        SettlementPlot(x: 0.62, y: 0.50),
        SettlementPlot(x: 0.46, y: 0.44),
        SettlementPlot(x: 0.70, y: 0.46),
    ]
}

// MARK: - Upgrades

/// Things you can buy for the camp that aren't new buildings: a fence and a banner. They need no build permit,
/// so there is always something small to work toward, even before the first goal week is done.
enum CampExtra: String, Codable, CaseIterable, Identifiable {
    case palisade
    case banner
    case warriors

    var id: String { rawValue }

    var title: String {
        switch self {
        case .palisade: return "Breakwater"
        case .banner: return "Harbor Flag"
        case .warriors: return "Harbor Watch"
        }
    }

    var blurb: String {
        switch self {
        case .palisade: return "Stone breakwater that keeps overnight progress. Without it, daily haul never lands — and missed weeks weather more stock."
        case .banner: return "Colors on the quay. Slight boost to daily development."
        case .warriors: return "Harbor watch — bigger hauls, softer miss-week weathering."
        }
    }

    var maxLevel: Int {
        switch self {
        case .palisade: return 5
        case .banner: return 3
        case .warriors: return 5
        }
    }

    /// Cost to reach `level` (1 is the first purchase).
    func cost(toLevel level: Int) -> Cost {
        let table: [Cost]
        switch self {
        case .palisade:
            table = [Cost(wood: 12, stone: 0), Cost(wood: 20, stone: 8), Cost(wood: 35, stone: 18),
                     Cost(wood: 55, stone: 32), Cost(wood: 80, stone: 50)]
        case .banner:
            table = [Cost(wood: 10, stone: 0), Cost(wood: 25, stone: 10), Cost(wood: 50, stone: 25)]
        case .warriors:
            table = [Cost(wood: 18, stone: 6), Cost(wood: 32, stone: 14), Cost(wood: 55, stone: 28),
                     Cost(wood: 85, stone: 45), Cost(wood: 120, stone: 70)]
        }
        return table[min(max(level, 1), table.count) - 1]
    }

    /// Camp level (the Campfire's level) needed to reach `level`.
    func campLevelNeeded(forLevel level: Int) -> Int {
        switch self {
        case .palisade: return max(1, level - 1)
        case .banner: return level
        case .warriors: return max(1, level - 1)
        }
    }
}

/// Camp level lives on the Hearth (Clash-style gate). The Lodge is where gatherers actually drop supplies.
enum CampUpgrades {
    static let maxCampLevel = 5

    /// Highest level a building can reach on its own, before the camp level limits it.
    static func maxLevel(of kind: BuildingKind) -> Int {
        kind == .campfire ? maxCampLevel : 3
    }

    /// Camp level needed to place a new building of this kind.
    static func campLevelNeeded(toPlace kind: BuildingKind) -> Int {
        switch kind {
        case .campfire, .shelter, .lodge, .kitchen, .garden: return 1
        case .well, .workshop: return 2
        case .cabin, .farm: return 3
        case .cottage: return 4
        }
    }

    /// Standing buildings needed before the Campfire can reach `level`. Stops the camp level racing ahead of the camp.
    static func buildingsNeeded(forCampLevel level: Int) -> Int {
        switch level {
        case ..<3: return 0
        case 3: return 2
        case 4: return 4
        default: return 6
        }
    }

    /// Cost to take a building from `level - 1` to `level` (level 2 is the first upgrade).
    static func cost(of kind: BuildingKind, toLevel level: Int) -> Cost {
        let table: [Cost]
        switch kind {
        case .campfire:
            table = [Cost(wood: 15, stone: 0), Cost(wood: 35, stone: 10), Cost(wood: 70, stone: 30), Cost(wood: 120, stone: 60)]
        case .shelter:
            table = [Cost(wood: 20, stone: 0), Cost(wood: 45, stone: 15)]
        case .lodge:
            table = [Cost(wood: 30, stone: 12), Cost(wood: 65, stone: 28)]
        case .kitchen:
            table = [Cost(wood: 25, stone: 15), Cost(wood: 55, stone: 30)]
        case .garden:
            table = [Cost(wood: 25, stone: 5), Cost(wood: 55, stone: 20)]
        case .well:
            table = [Cost(wood: 20, stone: 15), Cost(wood: 45, stone: 35)]
        case .workshop:
            table = [Cost(wood: 40, stone: 20), Cost(wood: 80, stone: 45)]
        case .cabin:
            table = [Cost(wood: 55, stone: 30), Cost(wood: 100, stone: 60)]
        case .farm:
            table = [Cost(wood: 70, stone: 40), Cost(wood: 130, stone: 80)]
        case .cottage:
            table = [Cost(wood: 40, stone: 15), Cost(wood: 80, stone: 35)]
        }
        return table[min(max(level - 1, 1), table.count) - 1]
    }
}

/// What an upgrade is for.
enum UpgradeTarget: Hashable {
    case building(Int)   // index into the placed buildings; 0 is the campfire
    case extra(CampExtra)
}

/// Why an upgrade can't be bought right now, other than cost.
enum UpgradeBlock: Equatable {
    case needsCampLevel(Int)
    case needsBuildings(Int)

    var message: String {
        switch self {
        case .needsCampLevel(let level): return "Raise your Campfire to level \(level)"
        case .needsBuildings(let count): return "Build \(count) buildings first"
        }
    }
}

struct UpgradeOption: Identifiable, Equatable {
    let target: UpgradeTarget
    let title: String
    /// Art to show beside it.
    let kind: BuildingKind?
    let extra: CampExtra?
    let fromLevel: Int
    let toLevel: Int
    let cost: Cost
    let block: UpgradeBlock?
    let affordable: Bool
    /// Why you'd bother: what this level actually changes in camp.
    let payoff: String

    var id: UpgradeTarget { target }
    var isReady: Bool { block == nil && affordable }
}

/// Valley economy (Clash-soft stakes): beds → crew → haul → Drop Shed stock.
/// Miss a week and the Wilds claim unsecured Timber/Ore — buildings never lose levels.
enum CampBenefits {
    struct Snapshot: Equatable {
        /// Beds filled (Crew Cabin / Bunkhouse / Homestead).
        var population: Int
        /// Out on the trails for Timber & Ore.
        var gatherers: Int
        /// Staffing the Kitchen — feed the crew, boost hauls.
        var cooks: Int
        /// Warden rank (CampExtra.warriors).
        var guardRank: Int
        /// Back-compat alias used across the app.
        var helpers: Int { population }

        var rawWoodPerDay: Int
        var rawStonePerDay: Int
        /// Fraction of gatherer haul that lands overnight (0…1). No Boundary = 0.
        var security: Double
        /// 0…1 how much of a Wilds claim you shrug off (Boundary + Wardens + Storehouse).
        var raidDefense: Double
        /// Rising Wilds pressure (0…5). Missed weeks push it up; meeting a week eases it.
        var raidPressure: Int
        var woodCap: Double
        var stoneCap: Double
        var rationsBoost: Double
        var threat: String?

        var securedWoodPerDay: Int { Int((Double(rawWoodPerDay) * security).rounded()) }
        var securedStonePerDay: Int { Int((Double(rawStonePerDay) * security).rounded()) }

        var summaryLine: String {
            if population == 0 {
                return "Build a Crew Cabin. Then secure hauls with a Boundary — miss a week and the Wilds take unsecured stock (never your buildings)."
            }
            let jobs = "\(gatherers) on trails · \(cooks) cooking · wardens \(guardRank == 0 ? "none" : "rank \(guardRank)")"
            if security <= 0.001 {
                return "\(jobs). No Boundary: overnight hauls never land, and a missed week claims more stock."
            }
            let keep = Int((security * 100).rounded())
            return "\(jobs) · +\(securedWoodPerDay) Timber / +\(securedStonePerDay) Ore/day (\(keep)% kept)"
        }

        var loopLine: String {
            "Train → haul → Drop Shed → Boundary/Wardens/Storehouse keep it. Miss a week = lose stock, not levels."
        }
    }

    static func snapshot(
        buildings: [BuildingKind],
        levels: [Int],
        palisade: Int,
        banner: Int,
        warriors: Int = 0,
        raidPressure: Int = 0
    ) -> Snapshot {
        var population = 0
        var messLevel = 0
        var storehouseLevel = 0
        var woodPerGatherer = 1.0
        var stonePerGatherer = 0.25
        var woodCap = SettlementRules.dailyWoodCap
        var stoneCap = SettlementRules.dailyStoneCap

        for (index, kind) in buildings.enumerated() {
            let level = index < levels.count ? max(levels[index], 1) : 1
            switch kind {
            case .campfire:
                woodCap += Double(level - 1) * 2
                stoneCap += Double(level - 1) * 1
            case .shelter:
                population += level
            case .lodge:
                woodPerGatherer += 0.15 * Double(level)
                stonePerGatherer += 0.1 * Double(level)
                woodCap += Double(level) * 2
                stoneCap += Double(level) * 2
            case .kitchen:
                messLevel = level
            case .cabin:
                population += level + 1
            case .cottage:
                population += 1 + (level > 1 ? 1 : 0)
            case .garden:
                woodPerGatherer += 0.35 * Double(level)
                woodCap += Double(level) * 4
            case .well:
                stonePerGatherer += 0.3 * Double(level)
                stoneCap += Double(level) * 3
            case .farm:
                storehouseLevel = level
                woodPerGatherer += 0.2 * Double(level)
                stonePerGatherer += 0.15 * Double(level)
                woodCap += Double(level) * 5
                stoneCap += Double(level) * 4
            case .workshop:
                stonePerGatherer += 0.2 * Double(level)
                stoneCap += Double(level) * 6
            }
        }

        // Staff the Mess from population; keep at least one gatherer when possible.
        let cooks: Int = {
            guard messLevel > 0, population > 0 else { return 0 }
            let desired = messLevel
            if population == 1 { return min(desired, 1) }
            return min(desired, population / 2)
        }()
        let gatherers = max(population - cooks, 0)
        let rationsBoost = 1 + 0.12 * Double(cooks)

        if warriors > 0 {
            let rank = 1 + 0.10 * Double(warriors)
            woodPerGatherer *= rank
            stonePerGatherer *= rank
        }
        if banner > 0 {
            let morale = 1 + 0.05 * Double(banner)
            woodPerGatherer *= morale
            stonePerGatherer *= morale
        }

        woodPerGatherer *= rationsBoost
        stonePerGatherer *= rationsBoost

        let security = securityFraction(palisade: palisade)
        let guardDefense = min(0.35, 0.07 * Double(warriors))
        let storeDefense = min(0.15, 0.05 * Double(storehouseLevel))
        let pressurePenalty = min(0.25, 0.05 * Double(max(raidPressure, 0)))
        let raidDefense = min(0.95, security * 0.55 + guardDefense + storeDefense)
        let effectiveSecurity = max(0, security - pressurePenalty * 0.5)

        let rawWood = gatherers == 0 ? 0 : max(Int((Double(gatherers) * woodPerGatherer).rounded()), 0)
        let rawStone = gatherers == 0 ? 0 : max(Int((Double(gatherers) * stonePerGatherer).rounded()), 0)

        let threat: String? = {
            if population > 0, palisade <= 0 {
                return "No Boundary: overnight hauls never land. Miss a week and the Wilds claim exposed stock."
            }
            if raidPressure >= 3 {
                return "Wilds pressure \(raidPressure)/5. Raise Boundary, Wardens, or Storehouse before the next miss."
            }
            if population > 0, effectiveSecurity < 0.99 {
                let keep = Int((effectiveSecurity * 100).rounded())
                let def = Int((raidDefense * 100).rounded())
                return "Keeping \(keep)% of daily hauls · \(def)% held if the Wilds claim. Build to protect loot — not levels."
            }
            if cooks == 0, population >= 2, messLevel == 0 {
                return "Tip: Hearth Kitchen feeds crew for bigger hauls — then Storehouse keeps that pile safe."
            }
            return nil
        }()

        return Snapshot(
            population: population,
            gatherers: gatherers,
            cooks: cooks,
            guardRank: warriors,
            rawWoodPerDay: rawWood,
            rawStonePerDay: rawStone,
            security: effectiveSecurity,
            raidDefense: raidDefense,
            raidPressure: raidPressure,
            woodCap: woodCap,
            stoneCap: stoneCap,
            rationsBoost: rationsBoost,
            threat: threat
        )
    }

    static func securityFraction(palisade: Int) -> Double {
        switch palisade {
        case ..<1: return 0
        case 1: return 0.40
        case 2: return 0.60
        case 3: return 0.75
        case 4: return 0.90
        default: return 1.0
        }
    }

    /// One short line for an upgrade preview: what changes if you buy this level.
    static func payoff(kind: BuildingKind, toLevel: Int) -> String {
        switch kind {
        case .campfire:
            return toLevel == 1
                ? "Your Beacon. Raise it to unlock valley buildings."
                : "Beacon \(toLevel). Unlocks stronger places and upgrades."
        case .lodge:
            return toLevel == 1
                ? "Crew drops Timber and Ore here — effort becomes spendable stock."
                : "Bigger Drop Shed. Slightly better daily Timber and Ore."
        case .kitchen:
            return toLevel == 1
                ? "Staff cooks. Rations boost gatherer hauls."
                : "Bigger Kitchen. More cooks, stronger ration boost."
        case .shelter:
            return "Adds beds for \(toLevel) gatherer\(toLevel == 1 ? "" : "s") (Timber + Ore drip)."
        case .cabin:
            return "Adds beds for \(toLevel + 1) gatherers."
        case .cottage:
            return toLevel == 1 ? "Adds 1 gatherer bed." : "Adds beds for 2 gatherers."
        case .garden:
            return "Timber Grove. More Timber per gatherer each day."
        case .well:
            return "Quarry Spur. More Ore per gatherer each day."
        case .farm:
            return "Storehouse. Bigger hauls and less stock the Wilds can claim."
        case .workshop:
            return "Training Green. Ties workouts to the valley and strengthens Ore hauls."
        }
    }

    static func payoff(extra: CampExtra, toLevel: Int) -> String {
        switch extra {
        case .palisade:
            let keep = Int((securityFraction(palisade: toLevel) * 100).rounded())
            if toLevel == 1 {
                return "Boundary so overnight hauls land — and Wilds claims take less."
            }
            return "Stronger Boundary. Keep \(keep)% of daily hauls and blunt Wilds claims."
        case .banner:
            return "Valley Colors. About \(5 * toLevel)% more Timber and Ore per trip."
        case .warriors:
            return toLevel == 1
                ? "Wardens on the trails. Bigger hauls and less lost on a missed week."
                : "Warden rank \(toLevel). Stronger hauls and better stock defense."
        }
    }

    /// Clash-style soft escalation: each upgrade step makes the next buys a little pricier.
    static func costMultiplier(upgradeSteps: Int) -> Double {
        1 + 0.07 * Double(max(upgradeSteps, 0))
    }

    static func escalate(_ cost: Cost, upgradeSteps: Int) -> Cost {
        let m = costMultiplier(upgradeSteps: upgradeSteps)
        return Cost(
            wood: max(cost.wood == 0 ? 0 : Int((Double(cost.wood) * m).rounded()), cost.wood == 0 ? 0 : 1),
            stone: max(cost.stone == 0 ? 0 : Int((Double(cost.stone) * m).rounded()), cost.stone == 0 ? 0 : 1)
        )
    }
}

/// A building you haven't placed yet, shown greyed out so there's always something to look forward to.
struct ComingUp: Identifiable, Equatable {
    let kind: BuildingKind
    let campLevelNeeded: Int
    let isUnlocked: Bool
    var id: String { kind.rawValue }
}

// MARK: - Side challenges

/// A day's numbers, as far as challenges care.
struct ChallengeDay: Equatable {
    var points: Double = 0
    var easyMinutes: Double = 0
    var hardMinutes: Double = 0      // brisk and very hard
    var liftMinutes: Double = 0

    init(points: Double = 0, zoneMinutes: [String: Double] = [:]) {
        self.points = points
        easyMinutes = zoneMinutes["zone2"] ?? 0
        hardMinutes = (zoneMinutes["zone4"] ?? 0) + (zoneMinutes["zone5"] ?? 0)
        // Session minutes from Apple Health strength workouts (not the point credit).
        liftMinutes = zoneMinutes["lift"] ?? 0
    }
}

enum ChallengeTier { case easy, medium, hard }

enum SideChallenge: String, CaseIterable, Identifiable {
    case threeDays, backToBack, liftDay
    case burst, bigDay, steadyFire
    case fiveDays, hardWeek, doubleBurst

    var id: String { rawValue }

    var tier: ChallengeTier {
        switch self {
        case .threeDays, .backToBack, .liftDay: return .easy
        case .burst, .bigDay, .steadyFire: return .medium
        case .fiveDays, .hardWeek, .doubleBurst: return .hard
        }
    }

    var title: String {
        switch self {
        case .threeDays: return "Show up 3 days"
        case .backToBack: return "Two days running"
        case .liftDay: return "Lift day"
        case .burst: return "Burst"
        case .bigDay: return "Big day"
        case .steadyFire: return "Steady fire"
        case .fiveDays: return "Show up 5 days"
        case .hardWeek: return "Hard hitter"
        case .doubleBurst: return "Two bursts"
        }
    }

    var detail: String {
        switch self {
        case .threeDays: return "Earn \(Int(Self.activeDayPoints)) points or more on 3 different days."
        case .backToBack: return "Earn \(Int(Self.activeDayPoints)) points or more two days in a row."
        case .liftDay: return "Auto-detected from a strength workout in Apple Health (10+ min)."
        case .burst: return "Spend 5 minutes at brisk or very hard in one day."
        case .bigDay: return "Earn 40 points in a single day."
        case .steadyFire: return "Spend 60 easy minutes across the week."
        case .fiveDays: return "Earn \(Int(Self.activeDayPoints)) points or more on 5 different days."
        case .hardWeek: return "Spend 20 minutes at brisk or very hard this week."
        case .doubleBurst: return "Hit a 5-minute brisk burst on 2 different days."
        }
    }

    var symbol: String {
        switch self {
        case .threeDays, .fiveDays: return "calendar"
        case .backToBack: return "arrow.right.circle"
        case .liftDay: return "dumbbell.fill"
        case .burst, .doubleBurst: return "bolt.fill"
        case .bigDay: return "flame.fill"
        case .steadyFire: return "tree.fill"
        case .hardWeek: return "mountain.2.fill"
        }
    }

    var reward: Cost {
        switch tier {
        case .easy: return Cost(wood: 20, stone: 10)
        case .medium: return Cost(wood: 30, stone: 20)
        case .hard: return Cost(wood: 45, stone: 30)
        }
    }

    static let activeDayPoints = 15.0

    /// How far along (`current` out of `goal`) given the week's days, oldest first.
    func progress(days: [ChallengeDay]) -> (current: Int, goal: Int) {
        let active = days.map { $0.points >= Self.activeDayPoints }
        switch self {
        case .threeDays: return (min(active.filter { $0 }.count, 3), 3)
        case .fiveDays: return (min(active.filter { $0 }.count, 5), 5)
        case .backToBack:
            var best = 0, run = 0
            for isActive in active { run = isActive ? run + 1 : 0; best = max(best, run) }
            return (min(best, 2), 2)
        case .liftDay: return (days.contains { $0.liftMinutes >= 10 } ? 1 : 0, 1)
        case .burst: return (days.contains { $0.hardMinutes >= 5 } ? 1 : 0, 1)
        case .doubleBurst: return (min(days.filter { $0.hardMinutes >= 5 }.count, 2), 2)
        case .bigDay: return (days.contains { $0.points >= 40 } ? 1 : 0, 1)
        case .steadyFire: return (min(Int(days.reduce(0) { $0 + $1.easyMinutes }), 60), 60)
        case .hardWeek: return (min(Int(days.reduce(0) { $0 + $1.hardMinutes }), 20), 20)
        }
    }

    /// Three challenges for a week, one of each tier, rotating so back-to-back weeks differ.
    static func lineup(weekStart: Date, calendar: Calendar = .current) -> [SideChallenge] {
        let days = Int(calendar.startOfDay(for: weekStart).timeIntervalSince1970 / 86_400)
        let week = days / 7
        return [ChallengeTier.easy, .medium, .hard].enumerated().map { offset, tier in
            let pool = allCases.filter { $0.tier == tier }
            return pool[(week + offset) % pool.count]
        }
    }
}

/// What the scene draws beyond the buildings themselves.
struct CampLook: Equatable {
    /// Level per placed building, campfire first. Empty means "all level 1" (previews, share images).
    var levels: [Int] = []
    var palisade = 0
    var banner = 0
    var stage: CampStage = .camp
    /// Cold ring vs lit beacon. Early camp starts cold until first activity lands.
    var hearthLit = true
    /// Next building shown as a silhouette so you can see what's coming.
    var silhouetteKind: BuildingKind? = nil
    /// Empty plots ahead that should read as ruined / unfinished pads.
    var ghostKinds: [BuildingKind] = []
    /// Vegetation growth 0…3 (micro + weekly).
    var plantStage = 0
    /// Harbor lamps on (weekly / saga).
    var lampsLit = false
    /// Soft pulse for live workout micro FX (0 = idle).
    var microPulse: Int = 0
    /// Quiet discovery FX pulse (return visit — not a reward toast).
    var discoveryPulse: Int = 0
    /// `AmbientBeat.Kind.rawValue` for the latest discovery FX.
    var discoveryKind: String? = nil

    func level(at index: Int) -> Int { index < levels.count ? levels[index] : 1 }
}

/// The one thing activity is currently rebuilding. Shown as a Clash-style progress strip.
struct CampProject: Equatable {
    var title: String
    var detail: String
    /// 0…1 toward completion of this project.
    var progress: Double
    /// Longer empire-tier jobs keep the bar visible; tiny early jobs can hide it.
    var showsBar: Bool
}

// MARK: - Living camp progression

/// Rank badge for the valley. Starts broken; ends as an empire.
enum CampStage: String, Codable, CaseIterable, Comparable {
    case ruins
    case camp
    case outpost
    case village
    case empire

    static func < (lhs: CampStage, rhs: CampStage) -> Bool {
        lhs.rank < rhs.rank
    }

    private var rank: Int {
        switch self {
        case .ruins: return 0
        case .camp: return 1
        case .outpost: return 2
        case .village: return 3
        case .empire: return 4
        }
    }

    var title: String { coastalTitle }

    var blurb: String { coastalBlurb }

    /// Derived from camp level, standing roofs, and whether the hearth has been sparked.
    static func of(campLevel: Int, buildingsStanding: Int, hearthLit: Bool = true) -> CampStage {
        if buildingsStanding == 0, !hearthLit { return .ruins }
        if buildingsStanding == 0 { return .camp }
        if campLevel >= 5, buildingsStanding >= 7 { return .empire }
        if campLevel >= 4, buildingsStanding >= 5 { return .village }
        if campLevel >= 2, buildingsStanding >= 2 { return .outpost }
        return .camp
    }

    var next: CampStage? {
        switch self {
        case .ruins: return .camp
        case .camp: return .outpost
        case .outpost: return .village
        case .village: return .empire
        case .empire: return nil
        }
    }

    var nextHint: String? {
        switch self {
        case .ruins: return "Any movement sparks the Shore Fire."
        case .camp: return "Raise Shore Fire to 2 and rebuild 2 roofs to reach Fishing Hamlet."
        case .outpost: return "Shore Fire 4 and 5 roofs unlock Harbor Village."
        case .village: return "Shore Fire 5 and 7 roofs unlock Seaside Town."
        case .empire: return nil
        }
    }

    /// How lively the cove reads (0 sparse → 1 thriving harbor).
    var waterFill: Double {
        switch self {
        case .ruins: return 0.12
        case .camp: return 0.32
        case .outpost: return 0.55
        case .village: return 0.78
        case .empire: return 1.0
        }
    }

    /// Numeric stage for Catch / display math.
    var rankLike: Int { rank }
}

// MARK: - Surprise rewards

/// What a mystery drop can contain. Hard effort leans forge/fire; steady effort leans garden/life.
enum LootKind: String, Codable, CaseIterable, Identifiable {
    case emberTorch
    case forgeScrap
    case seedPouch
    case softWool
    case trailRations
    case rareMap

    var id: String { rawValue }

    var title: String {
        switch self {
        case .emberTorch: return "Ember torch"
        case .forgeScrap: return "Forge scrap"
        case .seedPouch: return "Seed pouch"
        case .softWool: return "Soft wool"
        case .trailRations: return "Trail rations"
        case .rareMap: return "Traveller's map"
        }
    }

    var detail: String {
        switch self {
        case .emberTorch: return "Hard minutes forged this. Lights a path in camp."
        case .forgeScrap: return "Heat and stone. Good for upgrades."
        case .seedPouch: return "From long easy miles. Something green wants to grow."
        case .softWool: return "Quiet work. Softens a cottage."
        case .trailRations: return "A little of everything for the storehouse."
        case .rareMap: return "A visitor left this. Worth opening carefully."
        }
    }

    var symbol: String {
        switch self {
        case .emberTorch: return "flashlight.on.fill"
        case .forgeScrap: return "hammer.fill"
        case .seedPouch: return "leaf.fill"
        case .softWool: return "cloud.fill"
        case .trailRations: return "basket.fill"
        case .rareMap: return "map.fill"
        }
    }

    /// Wood/stone paid when the crate is opened.
    var payout: Cost {
        switch self {
        case .emberTorch: return Cost(wood: 8, stone: 18)
        case .forgeScrap: return Cost(wood: 5, stone: 25)
        case .seedPouch: return Cost(wood: 22, stone: 4)
        case .softWool: return Cost(wood: 14, stone: 8)
        case .trailRations: return Cost(wood: 15, stone: 15)
        case .rareMap: return Cost(wood: 30, stone: 30)
        }
    }

    var isRare: Bool { self == .rareMap }
}

enum SurpriseSource: String, Codable {
    case hardSession
    case steadySession
    case weekCrate
    case visitorFind
}

struct SurpriseDrop: Codable, Equatable, Identifiable {
    var id: String
    var kind: LootKind
    var source: SurpriseSource
    var createdAt: Double
    var opened: Bool

    var title: String {
        switch source {
        case .hardSession: return "Chest from the heat"
        case .steadySession: return "Satchel from the trail"
        case .weekCrate: return "Weekly mystery crate"
        case .visitorFind: return "Found while visiting"
        }
    }
}

/// Pure rules for when surprises appear and what they contain. No storage here.
enum SurpriseRules {
    /// Brisk + very-hard minutes in a day that earn a heat chest (once per day).
    static let hardChestMinutes = 12.0
    /// Easy minutes in a day that earn a trail satchel (once per day).
    static let steadyChestMinutes = 35.0

    /// Pick loot weighted by today's effort. Hard leans forge; steady leans garden.
    static func loot(for source: SurpriseSource, easyMinutes: Double, hardMinutes: Double, seed: UInt64) -> LootKind {
        var rng = SeededRNG(seed)
        if source == .weekCrate || source == .visitorFind {
            // Rare map is uncommon.
            let roll = rng.next() % 100
            if roll < 8 { return .rareMap }
            if roll < 40 { return .trailRations }
            return [.emberTorch, .forgeScrap, .seedPouch, .softWool][Int(rng.next() % 4)]
        }
        if source == .hardSession {
            let roll = rng.next() % 100
            if hardMinutes >= 20, roll < 15 { return .rareMap }
            return roll < 55 ? .forgeScrap : .emberTorch
        }
        // Steady
        let roll = rng.next() % 100
        if easyMinutes >= 50, roll < 12 { return .rareMap }
        return roll < 55 ? .seedPouch : .softWool
    }

    static func shouldGrantHardChest(hardMinutes: Double, alreadyGrantedToday: Bool) -> Bool {
        !alreadyGrantedToday && hardMinutes >= hardChestMinutes
    }

    static func shouldGrantSteadyChest(easyMinutes: Double, alreadyGrantedToday: Bool) -> Bool {
        !alreadyGrantedToday && easyMinutes >= steadyChestMinutes
    }
}

/// Tiny deterministic RNG so the same day always rolls the same loot in tests.
struct SeededRNG {
    private var state: UInt64
    init(_ seed: UInt64) { state = seed == 0 ? 0x9E37_79B9 : seed }
    mutating func next() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
}
