import Foundation
import Observation

/// The camp's state: gathered resources, what's been spent, what's built, and unspent build permits.
///
/// Stored in UserDefaults under new `settlement.*` keys, so existing profile keys are untouched.
/// Never lowers a day's haul. If Health later reports fewer minutes for a day (a deleted workout, a Watch
/// that re-synced), the saved haul stays, so a build is never undone by a re-read.
@Observable
@MainActor
final class SettlementStore {
    struct Gain: Equatable {
        let id = UUID()
        let wood: Int
        let stone: Int
    }

    private enum Keys {
        static let ledger = "settlement.ledger"
        static let spentWood = "settlement.spentWood"
        static let spentStone = "settlement.spentStone"
        static let built = "settlement.built"
        static let permits = "settlement.permits"
        static let grantedPeriodEnds = "settlement.grantedPeriodEnds"
        static let streakBonusAt = "settlement.streakBonusAt"
        static let levels = "settlement.levels"
        static let extras = "settlement.extras"
        static let challenges = "settlement.challenges"
        static let surprises = "settlement.surprises"
        static let visitorFinds = "settlement.visitorFinds"
        static let sparksLeft = "settlement.sparksLeft"
        static let gathererYield = "settlement.gathererYield"
        static let workoutFocus = "settlement.workoutFocus"
        static let starterGranted = "settlement.starterGranted"
        static let lastDailyChoreDay = "settlement.lastDailyChoreDay"
        static let weekMetCelebrateEnd = "settlement.weekMetCelebrateEnd"
        static let raidPressure = "settlement.raidPressure"
        static let lastRaidNote = "settlement.lastRaidNote"
        static let hearthLit = "settlement.hearthLit"
        static let shoreNeighbors = "settlement.shoreNeighbors"
        static let lastAutoNote = "settlement.lastAutoNote"
        static let weekWins = "settlement.weekWins"
        static let plantStage = "settlement.plantStage"
        static let lampsLit = "settlement.lampsLit"
        static let ambientBeats = "settlement.ambientBeats"
        static let lastChangedNote = "settlement.lastChangedNote"
        static let microPulse = "settlement.microPulse"
        static let weekSettledEnd = "settlement.weekSettledEnd"
        static let earnedMilestones = "settlement.earnedMilestones"
        static let lastFitnessEventKey = "settlement.lastFitnessEventKey"
        static let lastMicroDayKey = "settlement.lastMicroDayKey"
        static let lastSeenAmbientBeatID = "settlement.lastSeenAmbientBeatID"
        static let discoveryPulse = "settlement.discoveryPulse"
        static let discoveryKind = "settlement.discoveryKind"
    }

    /// Haul per day, keyed by the day's start as a whole-second timestamp string.
    private(set) var ledger: [String: DailyHaul] = [:]
    private(set) var spentWood = 0
    private(set) var spentStone = 0
    /// Standing buildings in build order. The campfire is always there and isn't listed.
    private(set) var built: [BuildingKind] = []
    /// Builds you've earned but not spent yet.
    private(set) var permits = 0
    private var grantedPeriodEnds: [Double] = []
    private var streakBonusAt = 0
    /// Level of each placed building, campfire first. Always the same length as `placedBuildings`.
    private(set) var levels: [Int] = [1]
    private(set) var extraLevels: [String: Int] = [:]
    /// Side challenges already paid out, keyed "weekStart:challenge". Paid once, never taken back.
    private(set) var claimedChallenges: [String: Cost] = [:]
    /// Mystery chests and crates. Opening one pays wood/stone once; never taken back.
    private(set) var surprises: [SurpriseDrop] = []
    /// Friend ids you've already found a visitor gift from this week (keyed "weekStart:friendId").
    private(set) var visitorFinds: [String] = []
    /// Friend ids you've left a spark with (local visiting gesture).
    private(set) var sparksLeft: [String] = []
    /// Daily yield from camp gatherers, keyed like the workout ledger. Raised when the fence improves; never lowered.
    private(set) var gathererYield: [String: DailyHaul] = [:]
    /// Where Health minutes lean until you change it. Applied on every sync, including background.
    private(set) var workoutFocus: WorkoutFocus = .balanced
    /// Newest unopened surprise, for a one-shot toast on Home.
    private(set) var newestSurpriseID: String?
    /// True after the starter kit lands so Home can flash "build now".
    private(set) var starterJustGranted = false
    /// True once this week’s goal unlocks a permit the player hasn’t celebrated yet.
    private(set) var weekMetNeedsCelebrate = false
    /// Wilds pressure 0…5. Missed weeks raise it; meeting a week eases it.
    private(set) var raidPressure = 0
    /// One-shot copy after a raid so the HUD can explain what was taken.
    private(set) var lastRaidNote: String?
    /// Beacon starts cold on a new camp; first real haul sparks a weak fire.
    private(set) var hearthLit = false
    /// One-shot: hearth just flipped cold → lit so Home can play the Shore Fire ceremony.
    private(set) var hearthJustLit = false
    /// People who walk in when the fire catches (before Crew Cabin beds). Survives across launches.
    private(set) var shoreNeighbors = 0
    /// One-shot line after auto-progress ("Crew Cabin raised").
    private(set) var lastAutoNote: String?
    /// Consecutive (and cumulative) week goals met — drives saga / district.
    private(set) var weekWins = 0
    /// Vegetation growth 0…3.
    private(set) var plantStage = 0
    /// Harbor lamps (weekly / saga).
    private(set) var lampsLit = false
    /// Recent micro / weekly beats for “what changed” HUD (capped).
    private(set) var ambientBeats: [AmbientBeat] = []
    /// One-line “what just changed” for spectator HUD.
    private(set) var lastChangedNote: String?
    /// Increments on live effort so SpriteKit can pulse without full rebuild spam.
    private(set) var microPulse = 0
    /// SettlementProgression milestone ids already applied (never revoked).
    private(set) var earnedMilestones: Set<String> = []
    /// Dedupes fitness→settlement processing across relaunches.
    private(set) var lastFitnessEventKey: String?
    /// At most one micro dress beat per calendar day.
    private var lastMicroDayKey: String?
    /// Newest ambient beat the player has already “discovered” in camp (quiet return visits).
    private var lastSeenAmbientBeatID: String?
    /// Bumps when the renderer should play a discovery FX (not a toast).
    private(set) var discoveryPulse = 0
    /// `AmbientBeat.Kind.rawValue` for the latest discovery FX.
    private(set) var discoveryKind: String?

    /// Set after a refresh that gathered something new. The card shows it briefly, then clears it.
    private(set) var lastGain: Gain?

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
    }

    // MARK: - Derived

    /// Wood and stone gathered from workouts (daily-capped). Challenge bonuses are counted separately.
    var earnedWood: Int { Int(ledger.values.reduce(0) { $0 + $1.wood }.rounded()) }
    var earnedStone: Int { Int(ledger.values.reduce(0) { $0 + $1.stone }.rounded()) }
    var bonusWood: Int {
        claimedChallenges.values.reduce(0) { $0 + $1.wood }
            + surprises.filter(\.opened).reduce(0) { $0 + $1.kind.payout.wood }
            + Int(gathererYield.values.reduce(0) { $0 + $1.wood }.rounded())
    }
    var bonusStone: Int {
        claimedChallenges.values.reduce(0) { $0 + $1.stone }
            + surprises.filter(\.opened).reduce(0) { $0 + $1.kind.payout.stone }
            + Int(gathererYield.values.reduce(0) { $0 + $1.stone }.rounded())
    }
    var woodOnHand: Int { max(earnedWood + bonusWood - spentWood, 0) }
    var stoneOnHand: Int { max(earnedStone + bonusStone - spentStone, 0) }

    /// Live readout of helpers, fence security, and daily yield.
    var benefits: CampBenefits.Snapshot {
        CampBenefits.snapshot(
            buildings: placedBuildings,
            levels: levels,
            palisade: level(of: .palisade),
            banner: level(of: .banner),
            warriors: level(of: .warriors),
            raidPressure: raidPressure
        )
    }

    /// Catch = shore wealth from crew + boats (display). Scales with helpers and stage.
    var catchOnHand: Int {
        let crew = max(benefits.helpers, 0)
        let smoke = placedBuildings.firstIndex(of: .kitchen).map { level(ofPlaced: $0) } ?? 0
        return max(crew * 2 + stage.rankLike * 3 + smoke * 2, 0)
    }

    func setWorkoutFocus(_ focus: WorkoutFocus) {
        guard focus != workoutFocus else { return }
        workoutFocus = focus
        save()
    }

    /// Haul conversion using the player's focus and camp level. Same Health minutes, dynamic payout.
    /// Also folds in capped step / exercise drip when those keys are present (Watch still walking, HR asleep).
    func haulFromZones(_ zoneMinutes: [String: Double]) -> DailyHaul {
        var haul = SettlementRules.haul(
            zoneMinutes: zoneMinutes,
            focus: workoutFocus,
            campLevel: campLevel,
            warriorLevel: level(of: .warriors)
        )
        let stepWood = zoneMinutes["stepWood"] ?? 0
        let stepStone = zoneMinutes["stepStone"] ?? 0
        if stepWood > 0 || stepStone > 0 {
            haul = DailyHaul(wood: haul.wood + stepWood, stone: haul.stone + stepStone)
        }
        return haul
    }

    /// How many upgrade steps you've already bought (soft cost escalation).
    var upgradeStepsBought: Int {
        let buildingSteps = levels.reduce(0) { $0 + max($1 - 1, 0) }
        let extraSteps = CampExtra.allCases.reduce(0) { $0 + level(of: $1) }
        return buildingSteps + extraSteps
    }

    var cottagesBuilt: Int { built.filter { $0 == .cottage }.count }

    /// Campfire first, then everything standing in build order. This is what the scene draws.
    var placedBuildings: [BuildingKind] { [.campfire] + built }

    func haul(on day: Date) -> DailyHaul {
        ledger[Self.dayKey(for: Calendar.current.startOfDay(for: day))] ?? DailyHaul(wood: 0, stone: 0)
    }

    var nextKind: BuildingKind {
        BuildingKind.next(afterBuilt: built)
    }

    var nextCost: Cost {
        CampBenefits.escalate(
            BuildingKind.cost(for: nextKind, cottagesBuilt: cottagesBuilt),
            upgradeSteps: upgradeStepsBought
        )
    }

    var plotsFull: Bool {
        built.count + 1 >= SettlementRules.plotCount
    }

    var canAffordNext: Bool {
        woodOnHand >= nextCost.wood && stoneOnHand >= nextCost.stone
    }

    /// Early roofs rebuild from materials alone so the camp answers activity without waiting on a week gate.
    /// From the Training Green onward, a week permit (or streak bonus) is required.
    private var earlyBuildGrace: Bool { built.count < 3 }

    var canBuildNext: Bool {
        (permits > 0 || earlyBuildGrace) && !plotsFull && canAffordNext && !nextBuildIsLocked
    }

    /// The next building needs a higher camp level than you have.
    var nextBuildIsLocked: Bool {
        !plotsFull && CampUpgrades.campLevelNeeded(toPlace: nextKind) > campLevel
    }

    // MARK: - Levels

    /// The Campfire's level. Gates new buildings and every other building's top level.
    var campLevel: Int { levels.first ?? 1 }

    func level(ofPlaced index: Int) -> Int {
        index < levels.count ? levels[index] : 1
    }

    func level(of extra: CampExtra) -> Int { extraLevels[extra.rawValue] ?? 0 }

    /// Every upgrade that could be bought next, with what's stopping it (if anything). Ready ones come first.
    var upgradeOptions: [UpgradeOption] {
        var options: [UpgradeOption] = []
        for (index, kind) in placedBuildings.enumerated() {
            let current = level(ofPlaced: index)
            let next = current + 1
            guard next <= CampUpgrades.maxLevel(of: kind) else { continue }
            let raw = CampUpgrades.cost(of: kind, toLevel: next)
            let cost = CampBenefits.escalate(raw, upgradeSteps: upgradeStepsBought)
            var block: UpgradeBlock?
            if kind == .campfire {
                let needed = CampUpgrades.buildingsNeeded(forCampLevel: next)
                if built.count < needed { block = .needsBuildings(needed) }
            } else if next > campLevel {
                block = .needsCampLevel(next)
            }
            options.append(UpgradeOption(
                target: .building(index), title: kind.title, kind: kind, extra: nil,
                fromLevel: current, toLevel: next, cost: cost, block: block, affordable: canPay(cost),
                payoff: CampBenefits.payoff(kind: kind, toLevel: next)
            ))
        }
        for extra in CampExtra.allCases {
            let current = level(of: extra)
            let next = current + 1
            guard next <= extra.maxLevel else { continue }
            let raw = extra.cost(toLevel: next)
            let cost = CampBenefits.escalate(raw, upgradeSteps: upgradeStepsBought)
            let needed = extra.campLevelNeeded(forLevel: next)
            // Warriors only show once a shelter exists (beds before training).
            if extra == .warriors, !built.contains(.shelter) { continue }
            options.append(UpgradeOption(
                target: .extra(extra), title: extra.title, kind: nil, extra: extra,
                fromLevel: current, toLevel: next, cost: cost,
                block: needed > campLevel ? .needsCampLevel(needed) : nil, affordable: canPay(cost),
                payoff: CampBenefits.payoff(extra: extra, toLevel: next)
            ))
        }
        // Ready first, then affordable-but-locked, then the ones you can't pay for yet. Stable within each group.
        func rank(_ option: UpgradeOption) -> Int {
            if option.isReady { return 0 }
            return option.block == nil ? 1 : 2
        }
        return options.enumerated()
            .sorted { (rank($0.element), $0.offset) < (rank($1.element), $1.offset) }
            .map(\.element)
    }

    /// An upgrade you can buy right now, if any.
    var readyUpgrade: UpgradeOption? { upgradeOptions.first(where: \.isReady) }

    /// Buildings still to come, in the order they'll arrive.
    var comingUp: [ComingUp] {
        guard !plotsFull else { return [] }
        let remainingPlan = BuildingKind.plan.dropFirst(built.count)
        var kinds = Array(remainingPlan)
        if !kinds.contains(.cottage) { kinds.append(.cottage) }
        return kinds.map {
            let needed = CampUpgrades.campLevelNeeded(toPlace: $0)
            return ComingUp(kind: $0, campLevelNeeded: needed, isUnlocked: campLevel >= needed)
        }
    }

    private func canPay(_ cost: Cost) -> Bool {
        woodOnHand >= cost.wood && stoneOnHand >= cost.stone
    }

    /// Buys an upgrade. Returns false if it's blocked or unaffordable.
    @discardableResult
    func upgrade(_ target: UpgradeTarget) -> Bool {
        guard let option = upgradeOptions.first(where: { $0.target == target }), option.isReady else { return false }
        spentWood += option.cost.wood
        spentStone += option.cost.stone
        switch target {
        case .building(let index):
            while levels.count <= index { levels.append(1) }
            levels[index] = option.toLevel
        case .extra(let extra):
            extraLevels[extra.rawValue] = option.toLevel
        }
        save()
        return true
    }

    var stage: CampStage {
        CampStage.of(campLevel: campLevel, buildingsStanding: built.count, hearthLit: hearthLit)
    }

    var unopenedSurprises: [SurpriseDrop] { surprises.filter { !$0.opened } }

    /// Ghost pads for the next few roofs so empty ground still reads as "work to do".
    var ghostKindsAhead: [BuildingKind] {
        guard !plotsFull else { return [] }
        let remaining = Array(BuildingKind.plan.dropFirst(built.count))
        return Array(remaining.prefix(3))
    }

    /// Clash-style marker floating above the plot that activity is currently rebuilding.
    var mapRebuildMarker: (plotIndex: Int, progress: Double, title: String)? {
        let project = activeProject
        guard project.showsBar else { return nil }
        if !plotsFull, (!nextBuildIsLocked || canBuildNext) {
            return (placedBuildings.count, min(max(project.progress, 0.05), 1), project.title)
        }
        if let next = upgradeOptions.first(where: { $0.block == nil }) {
            if case .building(let index) = next.target {
                return (index, min(max(project.progress, 0.05), 1), project.title)
            }
        }
        // Fire / early peeks sit on the Shore Fire plot.
        return (0, min(max(project.progress, 0.05), 1), project.title)
    }

    /// What activity is currently rebuilding — drives the spectator progress strip.
    var activeProject: CampProject {
        if !hearthLit {
            return CampProject(
                title: "Cold shore",
                detail: "Move once. The Shore Fire is waiting.",
                progress: 0,
                showsBar: false
            )
        }
        // Right after the first spark — show only the next step, not the year map.
        if hearthLit, built.count <= 1, weekWins < 1, let peek = nextMilestonePeek {
            return CampProject(
                title: peek.title,
                detail: peek.detail,
                progress: 0.12,
                showsBar: true
            )
        }
        if canBuildNext {
            return CampProject(
                title: "Raising \(nextKind.title)",
                detail: "Materials are ready for the next rebuild.",
                progress: 1,
                showsBar: true
            )
        }
        if !plotsFull, !nextBuildIsLocked {
            let need = Double(nextCost.wood + nextCost.stone)
            let have = Double(min(woodOnHand, nextCost.wood) + min(stoneOnHand, nextCost.stone))
            let p = need > 0 ? min(have / need, 0.99) : 0
            let longJob = need >= 90 || stage >= .village
            return CampProject(
                title: nextKind.title,
                detail: permits > 0 || earlyBuildGrace
                    ? "More movement sends in the materials."
                    : "Hit this week's goal to unlock it, then finish the materials.",
                progress: p,
                showsBar: longJob || p > 0.05
            )
        }
        if let ready = readyUpgrade {
            return CampProject(
                title: "\(ready.title) → \(ready.toLevel)",
                detail: ready.payoff,
                progress: 1,
                showsBar: true
            )
        }
        if let next = upgradeOptions.first(where: { $0.block == nil }) {
            let need = Double(next.cost.wood + next.cost.stone)
            let have = Double(min(woodOnHand, next.cost.wood) + min(stoneOnHand, next.cost.stone))
            let p = need > 0 ? min(have / need, 0.99) : 0
            return CampProject(
                title: "\(next.title) → \(next.toLevel)",
                detail: next.payoff,
                progress: p,
                showsBar: need >= 70 || stage >= .outpost
            )
        }
        if nextBuildIsLocked {
            return CampProject(
                title: "Raise the Shore Fire",
                detail: "A stronger signal fire unlocks the next rebuild.",
                progress: 0.15,
                showsBar: true
            )
        }
        return CampProject(
            title: stage.title,
            detail: stage.blurb,
            progress: 1,
            showsBar: false
        )
    }

    /// Coastal district from week wins (long-term saga). Cold ash only while the fire is out.
    var district: SettlementBlueprint.District {
        SettlementBlueprint.District.of(weekWins: weekWins, hearthLit: hearthLit)
    }

    /// What the scene needs to draw level badges, the fence, and the banner.
    var look: CampLook {
        CampLook(
            levels: (0..<placedBuildings.count).map { level(ofPlaced: $0) },
            palisade: level(of: .palisade),
            banner: level(of: .banner),
            stage: stage,
            hearthLit: hearthLit,
            silhouetteKind: plotsFull ? nil : nextKind,
            ghostKinds: ghostKindsAhead,
            plantStage: max(plantStage, district.plantStage),
            lampsLit: lampsLit || district.lampsLit,
            microPulse: microPulse,
            discoveryPulse: discoveryPulse,
            discoveryKind: discoveryKind
        )
    }

    /// Era line for spectator HUD (district + stage).
    var eraHeadline: String { district.title }

    var eraDetail: String {
        if let lastChangedNote, !lastChangedNote.isEmpty { return lastChangedNote }
        return district.blurb
    }

    /// Wood or stone still needed before the next build is affordable.
    var shortfall: Cost {
        Cost(
            wood: max(nextCost.wood - woodOnHand, 0),
            stone: max(nextCost.stone - stoneOnHand, 0)
        )
    }

    /// Ledger key for a day. Stable across launches for the same local day.
    static func dayKey(for dayStart: Date) -> String {
        String(Int(dayStart.timeIntervalSince1970))
    }

    // MARK: - Gathering

    /// Raises each day's haul to the freshly read value, never lowering it. Returns what's new.
    /// Day caps grow with workshop/garden/farm upgrades so bigger camps can keep more from a hard day.
    @discardableResult
    func recordHauls(_ hauls: [Date: DailyHaul]) -> Gain {
        var addedWood = 0.0
        var addedStone = 0.0
        var changed = false
        // The very first fill (new install, or the first launch of this feature) would pop a huge "+400 wood".
        // Count it quietly; only later gathering gets announced.
        let isFirstFill = ledger.isEmpty
        let caps = benefits

        for (dayStart, reading) in hauls {
            let key = Self.dayKey(for: dayStart)
            let old = ledger[key] ?? DailyHaul(wood: 0, stone: 0)
            let merged = DailyHaul(
                wood: max(old.wood, min(reading.wood, caps.woodCap)),
                stone: max(old.stone, min(reading.stone, caps.stoneCap))
            )
            guard merged != old else { continue }
            addedWood += merged.wood - old.wood
            addedStone += merged.stone - old.stone
            ledger[key] = merged
            changed = true
        }

        let gain = Gain(wood: Int(addedWood.rounded()), stone: Int(addedStone.rounded()))
        if changed {
            saveLedger()
        }
        if !isFirstFill, gain.wood > 0 || gain.stone > 0 {
            lastGain = gain
        }
        return gain
    }

    /// Credits gatherer yield for the given days. Past days fill to the full daily haul; today accrues
    /// by clock (Clash collector fill) so the camp can keep dripping while you watch.
    @discardableResult
    func claimGathererYield(days: [Date]) -> Gain {
        let snap = benefits
        guard snap.helpers > 0 else { return Gain(wood: 0, stone: 0) }
        var addedWood = 0.0
        var addedStone = 0.0
        var changed = false
        let calendar = Calendar.current
        let now = Date()
        let today = calendar.startOfDay(for: now)

        for day in days {
            let dayStart = calendar.startOfDay(for: day)
            guard dayStart <= today else { continue }
            let key = Self.dayKey(for: dayStart)
            let old = gathererYield[key] ?? DailyHaul(wood: 0, stone: 0)
            let full = gathererDayCap(snap: snap)
            let target: DailyHaul
            if dayStart < today {
                target = full
            } else {
                // Fill over ~12 hours — watching trips can pull ahead a bit, sleep doesn't print a fortune.
                let elapsed = now.timeIntervalSince(dayStart)
                let fraction = min(max(elapsed / (12 * 3600), 0), 1)
                target = DailyHaul(wood: full.wood * fraction, stone: full.stone * fraction)
            }
            let merged = DailyHaul(wood: max(old.wood, target.wood), stone: max(old.stone, target.stone))
            guard merged != old else { continue }
            addedWood += merged.wood - old.wood
            addedStone += merged.stone - old.stone
            gathererYield[key] = merged
            changed = true
        }

        if changed { save() }
        let gain = Gain(wood: Int(addedWood.rounded()), stone: Int(addedStone.rounded()))
        if gain.wood > 0 || gain.stone > 0 {
            lastGain = gain
        }
        return gain
    }

    /// Daily gatherer cap for today (whole units). Floor of 1 wood when a fenced camp has helpers,
    /// so early progress is visible without overnight printing a fortune.
    private func gathererDayCap(snap: CampBenefits.Snapshot) -> DailyHaul {
        let wood = Double(snap.rawWoodPerDay) * snap.security
        let stone = Double(snap.rawStonePerDay) * snap.security
        let minWood: Double = (snap.helpers > 0 && snap.security > 0) ? 1 : 0
        return DailyHaul(
            wood: max(wood.rounded(), minWood),
            stone: stone.rounded()
        )
    }

    /// One gatherer returned to the Hearth after a forage trip. +1 wood or +1 stone, never past today's cap.
    @discardableResult
    func depositGathererTrip(carryingWood: Bool) -> Gain {
        let snap = benefits
        guard snap.helpers > 0, snap.security > 0.001 else { return Gain(wood: 0, stone: 0) }
        let key = Self.dayKey(for: Date())
        let full = gathererDayCap(snap: snap)
        let old = gathererYield[key] ?? DailyHaul(wood: 0, stone: 0)
        var woodAdd = 0.0
        var stoneAdd = 0.0
        if carryingWood, old.wood + 1 <= full.wood + 0.01 {
            woodAdd = 1
        } else if !carryingWood, old.stone + 1 <= full.stone + 0.01 {
            stoneAdd = 1
        } else if carryingWood, old.stone + 1 <= full.stone + 0.01 {
            stoneAdd = 1
        } else if old.wood + 1 <= full.wood + 0.01 {
            woodAdd = 1
        } else {
            return Gain(wood: 0, stone: 0)
        }
        gathererYield[key] = DailyHaul(wood: old.wood + woodAdd, stone: old.stone + stoneAdd)
        save()
        return Gain(wood: Int(woodAdd), stone: Int(stoneAdd))
    }

    /// Legacy name kept for any call sites; trip deposit is the real live path now.
    @discardableResult
    func dripGathererTick() -> Gain {
        depositGathererTrip(carryingWood: true)
    }

    /// Today's gatherer haul vs the full daily cap (for collector-style UI).
    var todayGathererProgress: (have: DailyHaul, full: DailyHaul) {
        let full = gathererDayCap(snap: benefits)
        let have = gathererYield[Self.dayKey(for: Date())] ?? DailyHaul(wood: 0, stone: 0)
        return (have, full)
    }

    func clearLastGain() {
        lastGain = nil
    }

    // MARK: - Side challenges

    /// What each challenge for the week has reached, and whether it has paid out.
    struct ChallengeStatus: Identifiable, Equatable {
        let challenge: SideChallenge
        let current: Int
        let goal: Int
        let claimed: Bool
        var id: String { challenge.id }
        var isDone: Bool { claimed || current >= goal }
    }

    static func challengeKey(weekStart: Date, challenge: SideChallenge) -> String {
        "\(Int(Calendar.current.startOfDay(for: weekStart).timeIntervalSince1970)):\(challenge.rawValue)"
    }

    /// Progress for the week's three challenges. A paid-out challenge stays done even if Health later reads less.
    func challengeStatuses(weekStart: Date, days: [ChallengeDay]) -> [ChallengeStatus] {
        SideChallenge.lineup(weekStart: weekStart).map { challenge in
            let progress = challenge.progress(days: days)
            let claimed = claimedChallenges[Self.challengeKey(weekStart: weekStart, challenge: challenge)] != nil
            return ChallengeStatus(
                challenge: challenge,
                current: claimed ? progress.goal : progress.current,
                goal: progress.goal,
                claimed: claimed
            )
        }
    }

    /// Pays out any challenge finished this week that hasn't been paid yet. Returns the statuses.
    @discardableResult
    func settleChallenges(weekStart: Date, days: [ChallengeDay]) -> [ChallengeStatus] {
        var paid = Cost(wood: 0, stone: 0)
        for challenge in SideChallenge.lineup(weekStart: weekStart) {
            let progress = challenge.progress(days: days)
            let key = Self.challengeKey(weekStart: weekStart, challenge: challenge)
            guard progress.current >= progress.goal, claimedChallenges[key] == nil else { continue }
            claimedChallenges[key] = challenge.reward
            paid.wood += challenge.reward.wood
            paid.stone += challenge.reward.stone
        }
        if paid.wood > 0 || paid.stone > 0 {
            lastGain = Gain(wood: (lastGain?.wood ?? 0) + paid.wood, stone: (lastGain?.stone ?? 0) + paid.stone)
            save()
        }
        return challengeStatuses(weekStart: weekStart, days: days)
    }


    // MARK: - Surprise rewards

    /// Grants heat/trail chests from today's effort and a weekly crate once the week has some points.
    @discardableResult
    func settleSurprises(
        weekStart: Date,
        today: Date,
        easyMinutes: Double,
        hardMinutes: Double,
        weekPoints: Double
    ) -> [SurpriseDrop] {
        var minted: [SurpriseDrop] = []
        let dayStart = Calendar.current.startOfDay(for: today)
        let dayKey = Self.dayKey(for: dayStart)
        let seedBase = UInt64(bitPattern: Int64(dayStart.timeIntervalSince1970))

        let hardID = "hard:\(dayKey)"
        if SurpriseRules.shouldGrantHardChest(
            hardMinutes: hardMinutes,
            alreadyGrantedToday: surprises.contains(where: { $0.id == hardID })
        ) {
            let kind = SurpriseRules.loot(
                for: .hardSession, easyMinutes: easyMinutes, hardMinutes: hardMinutes, seed: seedBase &+ 11
            )
            minted.append(SurpriseDrop(id: hardID, kind: kind, source: .hardSession, createdAt: today.timeIntervalSince1970, opened: false))
        }

        let steadyID = "steady:\(dayKey)"
        if SurpriseRules.shouldGrantSteadyChest(
            easyMinutes: easyMinutes,
            alreadyGrantedToday: surprises.contains(where: { $0.id == steadyID })
        ) {
            let kind = SurpriseRules.loot(
                for: .steadySession, easyMinutes: easyMinutes, hardMinutes: hardMinutes, seed: seedBase &+ 29
            )
            minted.append(SurpriseDrop(id: steadyID, kind: kind, source: .steadySession, createdAt: today.timeIntervalSince1970, opened: false))
        }

        let weekKey = Int(Calendar.current.startOfDay(for: weekStart).timeIntervalSince1970)
        let crateID = "crate:\(weekKey)"
        if weekPoints >= 40, !surprises.contains(where: { $0.id == crateID }) {
            let kind = SurpriseRules.loot(
                for: .weekCrate, easyMinutes: easyMinutes, hardMinutes: hardMinutes, seed: UInt64(weekKey) &+ 97
            )
            minted.append(SurpriseDrop(id: crateID, kind: kind, source: .weekCrate, createdAt: today.timeIntervalSince1970, opened: false))
        }

        guard !minted.isEmpty else { return [] }
        surprises.append(contentsOf: minted)
        newestSurpriseID = minted.last?.id
        save()
        return minted
    }

    /// Opens one unopened drop and pays its loot into the storehouse.
    @discardableResult
    func openSurprise(_ id: String) -> SurpriseDrop? {
        guard let index = surprises.firstIndex(where: { $0.id == id && !$0.opened }) else { return nil }
        surprises[index].opened = true
        let drop = surprises[index]
        lastGain = Gain(wood: drop.kind.payout.wood, stone: drop.kind.payout.stone)
        if newestSurpriseID == id { newestSurpriseID = nil }
        save()
        return drop
    }

    func clearNewestSurpriseNotice() { newestSurpriseID = nil }

    /// Once per friend per week: visiting can uncover a small find.
    @discardableResult
    func visitorFind(friendID: String, weekStart: Date, now: Date) -> SurpriseDrop? {
        let weekKey = Int(Calendar.current.startOfDay(for: weekStart).timeIntervalSince1970)
        let key = "\(weekKey):\(friendID)"
        guard !visitorFinds.contains(key) else { return nil }
        visitorFinds.append(key)
        let seed = UInt64(bitPattern: Int64(weekKey)) &+ UInt64(bitPattern: Int64(friendID.hashValue))
        let kind = SurpriseRules.loot(for: .visitorFind, easyMinutes: 0, hardMinutes: 0, seed: seed)
        let drop = SurpriseDrop(
            id: "visit:\(key)",
            kind: kind,
            source: .visitorFind,
            createdAt: now.timeIntervalSince1970,
            opened: false
        )
        surprises.append(drop)
        newestSurpriseID = drop.id
        save()
        return drop
    }

    func leaveSpark(for friendID: String) {
        guard !sparksLeft.contains(friendID) else { return }
        sparksLeft.append(friendID)
        save()
    }

    func hasLeftSpark(for friendID: String) -> Bool { sparksLeft.contains(friendID) }

    // MARK: - First-session agency (HCI)

    /// Marks a fresh valley as seen. No free cabin — the camp starts broken; activity rebuilds it.
    /// Safe for existing camps — only fires when nothing is built and the kit hasn't been granted.
    @discardableResult
    func grantStarterKitIfNeeded() -> Bool {
        if defaults.bool(forKey: Keys.starterGranted) {
            return false
        }
        // Already mid-camp (upgrade path / restored save): mark granted; keep their hearth lit.
        if !built.isEmpty || permits > 0 || woodOnHand >= 20 || earnedWood + earnedStone > 0 {
            defaults.set(true, forKey: Keys.starterGranted)
            if !hearthLit, (earnedWood + earnedStone > 0 || !built.isEmpty) {
                // Restored progress — light quietly, no ceremony spam for veterans.
                hearthLit = true
                if shoreNeighbors < 2 { shoreNeighbors = 2 }
                save()
            }
            return false
        }
        // Cold start: ruins, no free roof. First Health minutes spark the hearth.
        hearthLit = false
        shoreNeighbors = 0
        defaults.set(true, forKey: Keys.starterGranted)
        starterJustGranted = true
        save()
        return true
    }

    func clearStarterJustGranted() { starterJustGranted = false }

    func clearHearthJustLit() { hearthJustLit = false }

    /// Villagers drawn on the map: beds + first-fire arrivals + wardens.
    var mapVillagers: Int {
        max(benefits.helpers, shoreNeighbors, level(of: .warriors) > 0 ? 1 : 0)
    }

    /// Lights the Shore Fire once. First time also invites neighbors and queues the ceremony.
    @discardableResult
    func sparkHearthIfNeeded(reason: String = "Hearth sparked") -> Bool {
        guard !hearthLit else { return false }
        hearthLit = true
        hearthJustLit = true
        // Warmer + repairer + gatherer — enough life to feel like a beginning, not a crowd.
        if shoreNeighbors < 3 { shoreNeighbors = 3 }
        lastAutoNote = reason
        lastChangedNote = "The Shore Fire is lit. The cove notices."
        save()
        return true
    }

    /// Soft peek at the next milestone after the first spark — never the full year schedule.
    var nextMilestonePeek: (title: String, detail: String)? {
        guard let m = SettlementProgression.nextPeek(
            weeksMet: weekWins,
            hearthLit: hearthLit,
            alreadyEarned: earnedMilestones
        ) else { return nil }
        return (m.title, m.detail)
    }

    /// True when today's movement chore is waiting to be claimed.
    func dailyChoreIsAvailable(todayPoints: Double, now: Date = Date()) -> Bool {
        guard todayPoints >= 1 else { return false }
        let stamp = Calendar.current.startOfDay(for: now).timeIntervalSince1970
        return defaults.double(forKey: Keys.lastDailyChoreDay) != stamp
    }

    /// Small daily payoff after any movement today. Keeps a reason to open the app past week 1.
    @discardableResult
    func claimDailyChoreIfDue(todayPoints: Double, now: Date = Date()) -> Gain? {
        guard dailyChoreIsAvailable(todayPoints: todayPoints, now: now) else { return nil }
        let dayStart = Calendar.current.startOfDay(for: now)
        let stamp = dayStart.timeIntervalSince1970
        defaults.set(stamp, forKey: Keys.lastDailyChoreDay)
        let wood = 2 + campLevel
        let stone = max(campLevel - 1, 0)
        let key = "daily:\(Self.dayKey(for: dayStart))"
        claimedChallenges[key] = Cost(wood: wood, stone: stone)
        let gain = Gain(wood: wood, stone: stone)
        lastGain = gain
        save()
        return gain
    }

    /// Marks that this week's goal just unlocked a build so Home can celebrate once.
    func noteWeekMetCelebration(periodEnd: Date) {
        let stamp = Calendar.current.startOfDay(for: periodEnd).timeIntervalSince1970
        let seen = defaults.double(forKey: Keys.weekMetCelebrateEnd)
        guard seen != stamp else { return }
        defaults.set(stamp, forKey: Keys.weekMetCelebrateEnd)
        weekMetNeedsCelebrate = true
    }

    /// Stamp so weekly settle / saga only fires once per goal week.
    private func hasSettledWeek(periodEnd: Date) -> Bool {
        let stamp = Calendar.current.startOfDay(for: periodEnd).timeIntervalSince1970
        return defaults.double(forKey: Keys.weekSettledEnd) == stamp
    }

    private func markSettledWeek(periodEnd: Date) {
        let stamp = Calendar.current.startOfDay(for: periodEnd).timeIntervalSince1970
        defaults.set(stamp, forKey: Keys.weekSettledEnd)
    }

    func clearWeekMetCelebration() { weekMetNeedsCelebrate = false }

    // MARK: - Permits

    /// One permit per finished goal week. Safe to call from both the live refresh and the week close.
    func grantWeekPermit(periodEnd: Date) {
        let stamp = Calendar.current.startOfDay(for: periodEnd).timeIntervalSince1970
        // Integer-second stamps; tolerate Int/Double round-trips from UserDefaults.
        guard !grantedPeriodEnds.contains(where: { abs($0 - stamp) < 1 }) else { return }
        grantedPeriodEnds.append(stamp)
        permits += 1
        noteWeekMetCelebration(periodEnd: periodEnd)
        // Weekly progression speed — once per met week.
        _ = noteWeekSettled(streak: max(weekWins + 1, 1), periodEnd: periodEnd)
        save()
    }

    /// Missed the week goal — the Wilds raid. Walls + guards + storehouse cut the loss.
    @discardableResult
    func applyMissedWeekRaid() -> Gain {
        raidPressure = min(raidPressure + 2, 5)
        let snap = benefits
        // Base bite grows with pressure; defense shrinks it.
        let bite = min(0.65, 0.22 + 0.08 * Double(raidPressure))
        let lossFrac = max(0.05, bite * (1 - snap.raidDefense))
        let woodLoss = Int((Double(woodOnHand) * lossFrac).rounded())
        let stoneLoss = Int((Double(stoneOnHand) * lossFrac).rounded())
        spentWood += woodLoss
        spentStone += stoneLoss
        if woodLoss + stoneLoss == 0 {
            lastRaidNote = "Wilds passed through (pressure \(raidPressure)/5) but found little exposed stock. Raise Boundary or Storehouse before next miss."
        } else {
            lastRaidNote = "Wilds claimed \(woodLoss) Timber and \(stoneLoss) Ore (pressure \(raidPressure)/5). Buildings stayed. Boundary, Wardens, and Storehouse keep more next time."
        }
        save()
        return Gain(wood: -woodLoss, stone: -stoneLoss)
    }

    /// Met the week — Wilds ease off one notch.
    func easeRaidPressureAfterWin() {
        if raidPressure > 0 {
            raidPressure -= 1
        }
        // Clear stale raid banner once you're winning again.
        if raidPressure == 0 {
            lastRaidNote = nil
        }
        save()
    }

    func dismissRaidNote() {
        lastRaidNote = nil
        save()
    }

        /// Bonus permit for every `streakBonusEvery` goal weeks in a row. Each streak count pays out once.
    func grantStreakBonusIfDue(streak: Int) {
        let every = SettlementRules.streakBonusEvery
        guard streak > 0, streak % every == 0, streak > streakBonusAt else { return }
        streakBonusAt = streak
        permits += 1
        save()
    }

    // MARK: - Building

    /// Spends the resources and places the next building. Returns the placed kind, or nil if not possible.
    @discardableResult
    func buildNext() -> BuildingKind? {
        guard canBuildNext else { return nil }
        let kind = nextKind
        let cost = nextCost
        spentWood += cost.wood
        spentStone += cost.stone
        built.append(kind)
        levels.append(1)
        if permits > 0 { permits -= 1 }
        save()
        return kind
    }

    /// Spend gathered stock automatically — roofs and upgrades rise without tapping Build.
    /// Returns a short note when something changed (for a toast).
    @discardableResult
    func autoProgressCamp() -> String? {
        var note: String?
        // First haul sparks a weak hearth — and queues the people-arrive ceremony.
        if !hearthLit, earnedWood + earnedStone > 0 || woodOnHand > 0 || stoneOnHand > 0 {
            if sparkHearthIfNeeded(reason: "Shore Fire lit") {
                note = "Shore Fire lit"
                enqueueBeat(.hearthFlicker, message: note!)
            }
        }

        var safety = 0
        while safety < 24 {
            safety += 1
            if canBuildNext, let kind = buildNext() {
                note = "\(kind.title) raised"
                enqueueBeat(.scaffoldDust, message: note!)
                continue
            }
            if let opt = readyUpgrade, upgrade(opt.target) {
                note = opt.fromLevel == 0
                    ? "\(opt.title) ready"
                    : "\(opt.title) → \(opt.toLevel)"
                enqueueBeat(.scaffoldDust, message: note!)
                continue
            }
            break
        }

        if let note {
            lastAutoNote = note
            lastChangedNote = note
            save()
        }
        return note
    }

    /// Fitness → progression engine → durable state. Never touches SpriteKit.
    /// Scoring stays in ProgramStore; renderer reads `look` / beats afterward.
    @discardableResult
    func advanceFromFitness(_ snap: FitnessSnapshot) -> String? {
        // Deterministic event key — same Health snapshot on relaunch must not double-apply micro.
        let day = Self.dayKey(for: Date())
        let eventKey = [
            day,
            String(Int(snap.todayPoints * 10)),
            String(Int(snap.weekPoints)),
            snap.weekMet ? "1" : "0",
            String(weekWins),
            hearthLit ? "1" : "0",
        ].joined(separator: "|")
        // Always try silent auto-spend first — haul may have grown while the event key stayed put.
        var note = autoProgressCamp()
        if lastFitnessEventKey == eventKey {
            if note != nil { save() }
            return note
        }
        lastFitnessEventKey = eventKey

        let effort = snap.todayPoints + snap.stepWood + snap.stepStone
        let decision = SettlementEngine.decide(
            SettlementEngine.Inputs(
                dayKey: day,
                todayPoints: snap.todayPoints,
                stepWood: snap.stepWood,
                stepStone: snap.stepStone,
                weekWins: weekWins,
                hearthLit: hearthLit,
                allowSpark: effort >= 1 || snap.todayPoints >= 1,
                earnedMilestones: earnedMilestones,
                lastMicroDayKey: lastMicroDayKey,
                plantStage: plantStage,
                districtPlantStage: district.plantStage,
                lampsLit: lampsLit
            )
        )

        if let kind = decision.microKind {
            lastMicroDayKey = day
            microPulse = (microPulse + 1) % 10_000
            enqueueBeat(kind, message: SettlementBlueprint.microMessage(for: kind, weekWins: weekWins))
        }
        if let floor = decision.raisePlantStageTo {
            plantStage = max(plantStage, floor)
        }
        if decision.lightLamps {
            lampsLit = true
        }

        for milestone in decision.milestones {
            apply(effects: milestone.effects)
            earnedMilestones.insert(milestone.id)
            let beatKind: AmbientBeat.Kind = milestone.weeksMet == 0
                ? .hearthFlicker
                : (milestone.layer == .longTerm ? .sagaUnlock : .weekSettled)
            enqueueBeat(beatKind, message: milestone.detail)
            // Spark stays the only “loud” note; later titles are discovery details, not banners.
            if milestone.weeksMet == 0 {
                note = milestone.title
                lastChangedNote = milestone.detail
            } else if note == nil {
                lastChangedNote = milestone.detail
            }
            microPulse = (microPulse + 1) % 10_000
        }

        if note == nil, let quiet = decision.discoveryNotes.last {
            lastChangedNote = quiet
        }

        syncDistrictDress()
        if let more = autoProgressCamp() { note = more }
        save()
        return note
    }

    /// Unseen ambient beats since last camp visit — oldest first, for quiet discovery FX.
    func takeDiscoveryBeats(max: Int = 3) -> [AmbientBeat] {
        let unseen: [AmbientBeat]
        if let last = lastSeenAmbientBeatID,
           let idx = ambientBeats.firstIndex(where: { $0.id == last }) {
            unseen = Array(ambientBeats.prefix(idx).reversed())
        } else {
            unseen = Array(ambientBeats.prefix(max).reversed())
        }
        let batch = Array(unseen.prefix(max))
        if let newest = ambientBeats.first {
            lastSeenAmbientBeatID = newest.id
        }
        if !batch.isEmpty { save() }
        return batch
    }

    /// Push one discovery FX into look/renderer without a toast.
    func pulseDiscovery(kind: AmbientBeat.Kind) {
        discoveryKind = kind.rawValue
        discoveryPulse = (discoveryPulse + 1) % 10_000
        save()
    }

    /// Weekly speed: one settle beat + district dress when the week goal lands (once per periodEnd).
    @discardableResult
    func noteWeekSettled(streak: Int, periodEnd: Date) -> String? {
        guard !hasSettledWeek(periodEnd: periodEnd) else { return nil }
        markSettledWeek(periodEnd: periodEnd)
        let previousWins = weekWins
        // Cumulative weeks met (year curve). Streak informs bonus permits elsewhere — never lowers weekWins.
        weekWins = max(weekWins + 1, previousWins + 1, streak)
        let districtBefore = SettlementBlueprint.District.of(weekWins: previousWins, hearthLit: hearthLit)
        let districtNow = district
        plantStage = max(plantStage, districtNow.plantStage)
        if districtNow.lampsLit { lampsLit = true }
        if shoreNeighbors < 4 { shoreNeighbors = min(shoreNeighbors + 1, 4) }

        var msg: String
        if let milestoneNote = applyDueMilestones(forceSpark: false) {
            msg = milestoneNote
        } else if districtNow != districtBefore {
            msg = SettlementBlueprint.microMessage(for: .sagaUnlock, weekWins: weekWins)
            enqueueBeat(.sagaUnlock, message: msg)
        } else {
            msg = SettlementBlueprint.microMessage(for: .weekSettled, weekWins: weekWins)
            enqueueBeat(.weekSettled, message: msg)
        }
        lastAutoNote = msg
        lastChangedNote = msg
        _ = autoProgressCamp()
        save()
        return msg
    }

    /// Applies every SettlementProgression milestone that is due and not yet earned.
    @discardableResult
    func applyDueMilestones(forceSpark: Bool) -> String? {
        let due = SettlementProgression.due(
            weeksMet: weekWins,
            hearthLit: hearthLit || forceSpark,
            alreadyEarned: earnedMilestones
        )
        var lastTitle: String?
        for milestone in due {
            // Spark milestones need real effort intent (forceSpark) or an already-lit hearth.
            if milestone.weeksMet == 0, !forceSpark, !hearthLit { continue }
            if milestone.weeksMet == 0, hearthLit, earnedMilestones.contains(milestone.id) { continue }
            apply(effects: milestone.effects)
            earnedMilestones.insert(milestone.id)
            lastTitle = milestone.title
            enqueueBeat(
                milestone.layer == .longTerm ? .sagaUnlock : .weekSettled,
                message: milestone.detail
            )
        }
        if let lastTitle {
            lastChangedNote = lastTitle
            lastAutoNote = lastTitle
        }
        return lastTitle
    }

    private func apply(effects: [SettlementProgression.Effect]) {
        for effect in effects {
            switch effect {
            case .igniteFire:
                _ = sparkHearthIfNeeded(reason: "Shore Fire lit")
            case .arriveVillagers(let n):
                shoreNeighbors = max(shoreNeighbors, n)
            case .unlockBuilding(let kind):
                // Milestones unlock one beat at a time — don't dump later plan priors.
                _ = ensureBuilding(kind, insertPlanPriors: false)
            case .raiseBuilding(let kind, let floor):
                _ = ensureBuilding(kind, minLevel: floor, insertPlanPriors: false)
            case .plantStage(let stage):
                plantStage = max(plantStage, min(stage, 3))
            case .lightLamps:
                lampsLit = true
            case .fortifyBreakwater(let floor):
                let current = level(of: .palisade)
                if current < floor {
                    extraLevels[CampExtra.palisade.rawValue] = floor
                }
            case .grantPermit:
                permits += 1
            case .dressNote(let text):
                lastChangedNote = text
            }
        }
    }

    /// Places a building if missing; raises level floor if already present. Never removes.
    /// - Parameter insertPlanPriors: When true (auto-spend path), fills earlier plan slots so the cove stays coherent. Milestone unlocks pass false so the year arc doesn't dump three roofs at once.
    @discardableResult
    func ensureBuilding(_ kind: BuildingKind, minLevel: Int = 1, insertPlanPriors: Bool = true) -> Bool {
        if kind == .campfire {
            while levels.isEmpty { levels.append(1) }
            if levels[0] < minLevel {
                levels[0] = minLevel
                return true
            }
            return false
        }
        if let builtIndex = built.firstIndex(of: kind) {
            let levelIndex = builtIndex + 1
            while levels.count <= levelIndex { levels.append(1) }
            if levels[levelIndex] < minLevel {
                levels[levelIndex] = minLevel
                return true
            }
            return false
        }
        if insertPlanPriors {
            let plan = BuildingKind.plan
            if let planIndex = plan.firstIndex(of: kind) {
                for prior in plan.prefix(planIndex) where !built.contains(prior) {
                    built.append(prior)
                    levels.append(1)
                }
            }
        }
        if !built.contains(kind) {
            built.append(kind)
            levels.append(max(minLevel, 1))
            return true
        }
        if let builtIndex = built.firstIndex(of: kind) {
            let levelIndex = builtIndex + 1
            while levels.count <= levelIndex { levels.append(1) }
            if levels[levelIndex] < minLevel {
                levels[levelIndex] = minLevel
                return true
            }
        }
        return false
    }

    func enqueueBeat(_ kind: AmbientBeat.Kind, message: String) {
        let beat = AmbientBeat(
            id: "\(Int(Date().timeIntervalSince1970 * 1000))-\(kind.rawValue)",
            kind: kind,
            message: message,
            createdAt: Date()
        )
        ambientBeats.insert(beat, at: 0)
        if ambientBeats.count > 12 {
            ambientBeats = Array(ambientBeats.prefix(12))
        }
    }

    func clearLastChangedNote() { lastChangedNote = nil }

    private func syncDistrictDress() {
        plantStage = max(plantStage, district.plantStage)
        if district.lampsLit { lampsLit = true }
    }

    func clearLastAutoNote() { lastAutoNote = nil }

    /// Swap two placed buildings on the map (HQ / campfire at index 0 stays fixed).
    @discardableResult
    func swapPlaced(from: Int, to: Int) -> Bool {
        guard from > 0, to > 0, from != to else { return false }
        let count = placedBuildings.count
        guard from < count, to < count else { return false }
        built.swapAt(from - 1, to - 1)
        while levels.count < count { levels.append(1) }
        levels.swapAt(from, to)
        save()
        return true
    }

    /// Clears the camp. Used by "Delete all Stoke data".
    func resetAll() {
        ledger = [:]
        spentWood = 0
        spentStone = 0
        built = []
        levels = [1]
        extraLevels = [:]
        claimedChallenges = [:]
        surprises = []
        visitorFinds = []
        sparksLeft = []
        gathererYield = [:]
        workoutFocus = .balanced
        newestSurpriseID = nil
        permits = 0
        grantedPeriodEnds = []
        streakBonusAt = 0
        raidPressure = 0
        lastRaidNote = nil
        lastGain = nil
        lastAutoNote = nil
        hearthLit = false
        hearthJustLit = false
        shoreNeighbors = 0
        weekWins = 0
        plantStage = 0
        lampsLit = false
        ambientBeats = []
        lastChangedNote = nil
        microPulse = 0
        earnedMilestones = []
        lastFitnessEventKey = nil
        lastMicroDayKey = nil
        starterJustGranted = false
        weekMetNeedsCelebrate = false
        defaults.removeObject(forKey: Keys.starterGranted)
        defaults.removeObject(forKey: Keys.lastDailyChoreDay)
        defaults.removeObject(forKey: Keys.weekMetCelebrateEnd)
        defaults.removeObject(forKey: Keys.hearthLit)
        defaults.removeObject(forKey: Keys.shoreNeighbors)
        defaults.removeObject(forKey: Keys.lastAutoNote)
        defaults.removeObject(forKey: Keys.weekWins)
        defaults.removeObject(forKey: Keys.plantStage)
        defaults.removeObject(forKey: Keys.lampsLit)
        defaults.removeObject(forKey: Keys.ambientBeats)
        defaults.removeObject(forKey: Keys.lastChangedNote)
        defaults.removeObject(forKey: Keys.microPulse)
        defaults.removeObject(forKey: Keys.weekSettledEnd)
        defaults.removeObject(forKey: Keys.earnedMilestones)
        defaults.removeObject(forKey: Keys.lastFitnessEventKey)
        defaults.removeObject(forKey: Keys.lastMicroDayKey)
        defaults.removeObject(forKey: Keys.lastSeenAmbientBeatID)
        defaults.removeObject(forKey: Keys.discoveryPulse)
        defaults.removeObject(forKey: Keys.discoveryKind)
        lastSeenAmbientBeatID = nil
        discoveryPulse = 0
        discoveryKind = nil
    }

    // MARK: - Persistence

    private func load() {
        if let data = defaults.data(forKey: Keys.ledger),
           let decoded = try? JSONDecoder().decode([String: DailyHaul].self, from: data) {
            ledger = decoded
        }
        spentWood = max(defaults.integer(forKey: Keys.spentWood), 0)
        spentStone = max(defaults.integer(forKey: Keys.spentStone), 0)
        built = (defaults.stringArray(forKey: Keys.built) ?? []).compactMap(BuildingKind.init(rawValue:))
        permits = max(defaults.integer(forKey: Keys.permits), 0)
        var savedLevels = (defaults.array(forKey: Keys.levels) as? [Int] ?? []).map { max($0, 1) }
        // Camps saved before levels existed (or with a mismatched list) start every building at level 1.
        if savedLevels.count < built.count + 1 { savedLevels += Array(repeating: 1, count: built.count + 1 - savedLevels.count) }
        levels = Array(savedLevels.prefix(built.count + 1))
        extraLevels = defaults.dictionary(forKey: Keys.extras) as? [String: Int] ?? [:]
        if let data = defaults.data(forKey: Keys.challenges),
           let decoded = try? JSONDecoder().decode([String: Cost].self, from: data) {
            claimedChallenges = decoded
        }
        if let data = defaults.data(forKey: Keys.surprises),
           let decoded = try? JSONDecoder().decode([SurpriseDrop].self, from: data) {
            surprises = decoded
        }
        visitorFinds = defaults.stringArray(forKey: Keys.visitorFinds) ?? []
        sparksLeft = defaults.stringArray(forKey: Keys.sparksLeft) ?? []
        if let data = defaults.data(forKey: Keys.gathererYield),
           let decoded = try? JSONDecoder().decode([String: DailyHaul].self, from: data) {
            gathererYield = decoded
        }
        if let raw = defaults.string(forKey: Keys.workoutFocus),
           let focus = WorkoutFocus(rawValue: raw) {
            workoutFocus = focus
        }
        // UserDefaults may round-trip whole-number TimeIntervals as Int. A strict `as? [Double]`
        // then fails, the grant history looks empty, and a relaunch re-grants the same week.
        grantedPeriodEnds = Self.doubleArray(from: defaults.array(forKey: Keys.grantedPeriodEnds))
        streakBonusAt = max(defaults.integer(forKey: Keys.streakBonusAt), 0)
        raidPressure = min(max(defaults.integer(forKey: Keys.raidPressure), 0), 5)
        lastRaidNote = defaults.string(forKey: Keys.lastRaidNote)
        if defaults.object(forKey: Keys.hearthLit) != nil {
            hearthLit = defaults.bool(forKey: Keys.hearthLit)
        } else {
            // Pre-spectator saves: anything with haul or roofs already has a living hearth.
            hearthLit = !built.isEmpty || earnedWood + earnedStone > 0 || woodOnHand > 0
        }
        if defaults.object(forKey: Keys.shoreNeighbors) != nil {
            shoreNeighbors = max(defaults.integer(forKey: Keys.shoreNeighbors), 0)
        } else if hearthLit {
            // Lit camps from before neighbors existed still show arrivals around the fire.
            shoreNeighbors = 2
        } else {
            shoreNeighbors = 0
        }
        lastAutoNote = defaults.string(forKey: Keys.lastAutoNote)
        weekWins = max(defaults.integer(forKey: Keys.weekWins), 0)
        plantStage = min(max(defaults.integer(forKey: Keys.plantStage), 0), 3)
        lampsLit = defaults.bool(forKey: Keys.lampsLit)
        lastChangedNote = defaults.string(forKey: Keys.lastChangedNote)
        microPulse = max(defaults.integer(forKey: Keys.microPulse), 0)
        if let data = defaults.data(forKey: Keys.ambientBeats),
           let decoded = try? JSONDecoder().decode([AmbientBeat].self, from: data) {
            ambientBeats = decoded
        }
        earnedMilestones = Set(defaults.stringArray(forKey: Keys.earnedMilestones) ?? [])
        lastFitnessEventKey = defaults.string(forKey: Keys.lastFitnessEventKey)
        lastMicroDayKey = defaults.string(forKey: Keys.lastMicroDayKey)
        lastSeenAmbientBeatID = defaults.string(forKey: Keys.lastSeenAmbientBeatID)
        discoveryPulse = max(defaults.integer(forKey: Keys.discoveryPulse), 0)
        discoveryKind = defaults.string(forKey: Keys.discoveryKind)
        // Veteran camps that already lit the fire count the spark milestone as earned.
        if hearthLit {
            earnedMilestones.insert("spark.hearth")
        }
        // Dress from district if older saves never stored plants/lamps.
        syncDistrictDress()
    }

    private static func doubleArray(from raw: [Any]?) -> [Double] {
        guard let raw else { return [] }
        return raw.compactMap { value in
            if let d = value as? Double { return d }
            if let i = value as? Int { return Double(i) }
            if let n = value as? NSNumber { return n.doubleValue }
            return nil
        }
    }

    private func save() {
        defaults.set(spentWood, forKey: Keys.spentWood)
        defaults.set(spentStone, forKey: Keys.spentStone)
        defaults.set(built.map(\.rawValue), forKey: Keys.built)
        defaults.set(permits, forKey: Keys.permits)
        defaults.set(levels, forKey: Keys.levels)
        defaults.set(extraLevels, forKey: Keys.extras)
        if let data = try? JSONEncoder().encode(claimedChallenges) { defaults.set(data, forKey: Keys.challenges) }
        if let data = try? JSONEncoder().encode(surprises) { defaults.set(data, forKey: Keys.surprises) }
        if let data = try? JSONEncoder().encode(gathererYield) { defaults.set(data, forKey: Keys.gathererYield) }
        defaults.set(workoutFocus.rawValue, forKey: Keys.workoutFocus)
        defaults.set(visitorFinds, forKey: Keys.visitorFinds)
        defaults.set(sparksLeft, forKey: Keys.sparksLeft)
        defaults.set(grantedPeriodEnds, forKey: Keys.grantedPeriodEnds)
        defaults.set(streakBonusAt, forKey: Keys.streakBonusAt)
        defaults.set(raidPressure, forKey: Keys.raidPressure)
        if let lastRaidNote {
            defaults.set(lastRaidNote, forKey: Keys.lastRaidNote)
        } else {
            defaults.removeObject(forKey: Keys.lastRaidNote)
        }
        defaults.set(hearthLit, forKey: Keys.hearthLit)
        defaults.set(shoreNeighbors, forKey: Keys.shoreNeighbors)
        defaults.set(weekWins, forKey: Keys.weekWins)
        defaults.set(plantStage, forKey: Keys.plantStage)
        defaults.set(lampsLit, forKey: Keys.lampsLit)
        defaults.set(microPulse, forKey: Keys.microPulse)
        defaults.set(Array(earnedMilestones).sorted(), forKey: Keys.earnedMilestones)
        if let lastFitnessEventKey {
            defaults.set(lastFitnessEventKey, forKey: Keys.lastFitnessEventKey)
        } else {
            defaults.removeObject(forKey: Keys.lastFitnessEventKey)
        }
        if let lastMicroDayKey {
            defaults.set(lastMicroDayKey, forKey: Keys.lastMicroDayKey)
        } else {
            defaults.removeObject(forKey: Keys.lastMicroDayKey)
        }
        if let lastSeenAmbientBeatID {
            defaults.set(lastSeenAmbientBeatID, forKey: Keys.lastSeenAmbientBeatID)
        } else {
            defaults.removeObject(forKey: Keys.lastSeenAmbientBeatID)
        }
        defaults.set(discoveryPulse, forKey: Keys.discoveryPulse)
        if let discoveryKind {
            defaults.set(discoveryKind, forKey: Keys.discoveryKind)
        } else {
            defaults.removeObject(forKey: Keys.discoveryKind)
        }
        if let data = try? JSONEncoder().encode(ambientBeats) {
            defaults.set(data, forKey: Keys.ambientBeats)
        }
        if let lastAutoNote {
            defaults.set(lastAutoNote, forKey: Keys.lastAutoNote)
        } else {
            defaults.removeObject(forKey: Keys.lastAutoNote)
        }
        if let lastChangedNote {
            defaults.set(lastChangedNote, forKey: Keys.lastChangedNote)
        } else {
            defaults.removeObject(forKey: Keys.lastChangedNote)
        }

        saveLedger()
    }

    private func saveLedger() {
        if let data = try? JSONEncoder().encode(ledger) {
            defaults.set(data, forKey: Keys.ledger)
        }
    }
}
