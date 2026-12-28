import Foundation

/// One week, as the harbor sees it.
struct HarborWeek: Equatable, Codable {
    var points: Double
    var met: Bool
    /// False for a week that's over but waiting to close, and for the current week. Its landmark or shark waits.
    var closed: Bool = true
    /// The week's last day as yyyymmdd. Seeds that week's chests, so it must never change once the week exists.
    var key: Int = 0
    var activity: HarborActivity = .init()
    /// The week's goal. 0 when it isn't known (saved by an older version).
    var target: Int = 0

    init(points: Double, met: Bool, closed: Bool = true, key: Int = 0, activity: HarborActivity = .init(), target: Int = 0) {
        self.points = points
        self.met = met
        self.closed = closed
        self.key = key
        self.activity = activity
        self.target = target
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        points = try c.decode(Double.self, forKey: .points)
        met = try c.decode(Bool.self, forKey: .met)
        closed = try c.decodeIfPresent(Bool.self, forKey: .closed) ?? true
        key = try c.decodeIfPresent(Int.self, forKey: .key) ?? 0
        activity = try c.decodeIfPresent(HarborActivity.self, forKey: .activity) ?? .init()
        target = try c.decodeIfPresent(Int.self, forKey: .target) ?? 0
    }

    static func key(for periodEnd: Date, calendar: Calendar = .current) -> Int {
        let parts = calendar.dateComponents([.year, .month, .day], from: periodEnd)
        return (parts.year ?? 0) * 10_000 + (parts.month ?? 0) * 100 + (parts.day ?? 0)
    }
}

/// Something built plank by plank from everyday points.
struct HarborProject: Equatable, Identifiable {
    enum Kind: String, CaseIterable {
        case pier, netRack, hut, rowboat, dryingRack, fishingBoat, market, boardwalk, sailboat, quarry, lumberCamp
        /// Another storey or wing for a home that already stands.
        case homeUpgrade
        /// A building that belongs to one place; `feature` says which.
        case feature
    }

    let index: Int
    let kind: Kind
    let name: String
    let planks: Int
    /// For a home upgrade: the build it improves, and the level it reaches.
    var upgrades: Int? = nil
    var level = 1
    var feature: HarborFeature? = nil

    var id: Int { index }
    /// The first builds each mend something the last islanders left behind.
    var isRepair: Bool { index < HarborState.repairCount }
    var isBoat: Bool { kind == .rowboat || kind == .fishingBoat || kind == .sailboat }
    var isHome: Bool { kind == .hut }
}

/// The big build revealed for each week the goal is met.
struct HarborLandmark: Equatable, Identifiable {
    enum Kind: String, CaseIterable {
        case lighthouse, watchtower, boatyard, marketHall, smokehouse, harborWall, windmill, bellTower, townSquare, bridge
        /// One part of something huge; `wonder` says which.
        case wonder
        /// A shipwreck start's first landmark: the raft built from the wreck.
        case raft
    }

    let index: Int
    let kind: Kind
    let name: String
    let line: String
    var wonder: HarborWonder? = nil
    /// Which of the wonder's four parts this is, from 1.
    var part = 0

    var id: Int { index }
}

/// The whole harbor, worked out from history every time. Nothing here is saved, so it can't drift, double count,
/// or disagree with the week log: the same weeks always produce the same harbor.
struct HarborState: Equatable {
    static let villagersAtStart = 2
    /// A shipwreck start begins with one castaway; the raft brings the second.
    static let castawaysAtStart = 1
    static let maxSharks = 3
    /// Fish caught per point, before boats and sharks.
    static let fishPerPoint = 1.0
    static let fishPerBoatBonus = 0.25
    /// Past this many boats the bay is busy, and each extra one adds less.
    static let fullCatchBoats = 8
    static let fishPerExtraBoatBonus = 0.1
    /// The bay only holds so many fish: more boats than this catch no more, so stores stop piling up after a year.
    static let busyBayBoats = 40
    /// Each villager eats this many fish a week; the rest is the stockpile.
    static let fishEatenPerVillager = 4.0

    let founder: HarborFounder?
    let lifetimePoints: Double
    let planksLaid: Int
    let completedProjects: [HarborProject]
    let currentProject: HarborProject
    /// Planks laid on the current project so far.
    let currentPlanks: Int
    /// How far into the next plank the points are, 0..<1.
    let nextPlankFraction: Double
    let landmarks: [HarborLandmark]
    let sharks: Int
    let fish: Int
    let villagers: Int
    let boats: Int
    let homes: Int
    /// True once this week's goal is met and its landmark stands.
    let thisWeekLandmarkBuilt: Bool
    /// Every chest earned so far, oldest week first.
    var chests: [HarborChest] = []
    var collection = HarborCollection()
    /// Side-quest buildings, in the order they went up.
    var branchBuilds: [HarborBranchBuild] = []
    /// This week's side quests.
    var quests: [SideQuestProgress] = SideQuest.allCases.map { SideQuestProgress(quest: $0, progress: 0) }
    /// The shipwreck camp, for players who started from a wreck. Nil for everyone else.
    var camp: ShipwreckCamp? = nil
    var defenses = HarborDefenses(points: 0)
    /// Animals that have moved in, one for each day with ten points or more.
    var animals: [HarborAnimal] = []
    /// Today's visitor, still at the shore. Nil once it has moved in.
    var visitor: HarborAnimal? = nil
    /// Who works, what they caught, and what the trader made of it.
    var economy = HarborEconomy()
    var fortress = HarborFortress()

    /// A shipwreck start before the camp is finished: only the camp is shown.
    var isCampStage: Bool { camp?.isActive == true && camp?.isFinished == false }

    var projectFraction: Double {
        guard currentProject.planks > 0 else { return 0 }
        return min(Double(currentPlanks) / Double(currentProject.planks), 1)
    }

    var planksToGo: Int { max(currentProject.planks - currentPlanks, 0) }

    /// How far into the next point the effort is, 0..<1: camp points until the camp is finished, planks after.
    var nextPointFraction: Double {
        guard isCampStage, let camp else { return nextPlankFraction }
        return camp.points - camp.points.rounded(.down)
    }

    var nextLandmark: HarborLandmark {
        if camp?.isActive == true, camp?.launched != true { return ShipwreckCamp.raftLandmark(founder: founder) }
        return Self.landmark(listIndex: landmarks.count, raftFirst: landmarks.first?.kind == .raft, founder: founder)
    }

    /// The landmark at a place in the list. After a raft, the usual order runs one place later.
    static func landmark(listIndex: Int, raftFirst: Bool, founder: HarborFounder?) -> HarborLandmark {
        guard raftFirst else { return landmark(at: listIndex, founder: founder) }
        if listIndex == 0 { return ShipwreckCamp.raftLandmark(founder: founder) }
        let base = landmark(at: listIndex - 1, founder: founder)
        return HarborLandmark(index: listIndex, kind: base.kind, name: base.name, line: base.line, wonder: base.wonder, part: base.part)
    }

    var duplicatePlanks: Int { collection.duplicatePlanks }

    /// Planks from heart-rate effort alone: one per point, before duplicates and the trader's planks.
    var planksFromEffort: Int { planksLaid - duplicatePlanks - economy.tradePlanks }

    /// Fish come in at a reduced rate while sharks circle.
    var fishRate: Double { Self.fishRate(boats: economy.fishers, sharks: sharks, founder: founder, defenses: defenses.tier) }

    /// Sharks take half the catch (a quarter against the ranger); each defense standing cuts what they take.
    static func fishRate(boats: Int, sharks: Int, founder: HarborFounder? = nil, defenses: Int = 0) -> Double {
        let near = Double(min(boats, fullCatchBoats)), far = Double(min(max(boats - fullCatchBoats, 0), busyBayBoats - fullCatchBoats))
        var base = fishPerPoint * (1 + fishPerBoatBonus * near + fishPerExtraBoatBonus * far)
        if founder == .fisher { base *= 1.2 }
        guard sharks > 0 else { return base }
        let taken = (founder == .ranger ? 0.25 : 0.5) * HarborDefenses.lossFactor[min(max(defenses, 0), 3)]
        return base * (1 - taken)
    }

    /// Fish one raid takes from the stockpile: each shark a villager's share twice over, less what defenses stop.
    static func raidLoss(sharks: Int, founder: HarborFounder?, defenses: Int) -> Double {
        let raidShare = founder == .builder ? 0.5 : 1.0
        return Double(sharks) * fishEatenPerVillager * 2 * raidShare * HarborDefenses.lossFactor[min(max(defenses, 0), 3)]
    }

    static func maxSharks(for founder: HarborFounder?) -> Int {
        founder == .ranger ? 2 : maxSharks
    }

    /// - Parameters:
    ///   - closedWeeks: finished weeks, oldest first. Silent (paused) weeks are never in here.
    ///   - unclosedPoints: points from earlier days whose week hasn't closed yet, when their weeks aren't known.
    ///   - unclosedWeeks: earlier weeks waiting to close. They lay planks and earn zone chests now; the landmark or shark waits.
    ///   - currentWeekPoints: points so far this week, including live samples.
    ///   - currentWeekMet: this week's goal is met and counts (earlier weeks are closed, so the goal isn't stale).
    ///   - founder: biases what gets built and how fish and sharks behave. Never how many planks effort lays.
    ///   - playerID: seeds every chest, so contents are unique per person and identical on every launch.
    ///   - shipwreck: the player started from a wreck. Their first points build the camp and the rest the harbor.
    ///     The first week brings no sharks, and its goal launches the raft as the first landmark.
    ///   - currentWeekTarget: this week's goal: the raft's progress, a small first camp, and the marks past the goal.
    ///   - openDoorsThrough: weeks up to this key never make newcomers wait for food. Set for islands that were
    ///     lived on before food mattered, so nobody already there goes missing.
    ///   - oldStoresThrough: weeks up to this key had stores without a limit. Their trade is worked out the old way, so
    ///     the planks they brought stay.
    static func compute(
        closedWeeks: [HarborWeek],
        unclosedPoints: Double = 0,
        unclosedWeeks: [HarborWeek] = [],
        currentWeekPoints: Double,
        currentWeekMet: Bool,
        currentWeekKey: Int = 0,
        currentActivity: HarborActivity = .init(),
        founder: HarborFounder? = nil,
        playerID: String = "",
        shipwreck: Bool = false,
        currentWeekTarget: Double = 0,
        openDoorsThrough: Int = 0,
        oldStoresThrough: Int = 0
    ) -> HarborState {
        // A shipwreck's first week is the earliest week known: closed, waiting to close, or this one.
        enum WreckWeek { case none, closed, waiting, current }
        let wreckWeek: WreckWeek = !shipwreck ? .none
            : !closedWeeks.isEmpty ? .closed
            : !unclosedWeeks.isEmpty ? .waiting
            : .current
        let wreckPoints: Double = switch wreckWeek {
        case .none: 0
        case .closed: max(closedWeeks[0].points, 0)
        case .waiting: max(unclosedWeeks[0].points, 0)
        case .current: max(currentWeekPoints, 0)
        }
        let wreckTarget: Double = switch wreckWeek {
        case .none: 0
        case .closed: Double(closedWeeks[0].target)
        case .waiting: Double(unclosedWeeks[0].target)
        case .current: currentWeekTarget
        }
        let campCost = ShipwreckCamp.cost(target: wreckTarget)
        /// First-week points left over once the camp stood. They build the harbor like any others.
        let pastCamp = max(wreckPoints - campCost, 0)
        let raftLaunched = (wreckWeek == .closed && closedWeeks[0].met) || (wreckWeek == .current && currentWeekMet)

        var lifetime = 0.0
        // Points that build the harbor: everything but a shipwreck's camp.
        var harborLifetime = 0.0
        var landmarkCount = 0
        var sharks = 0
        // What the sharks would be without a founder's perk, for the trade every founder shares.
        var plainSharks = 0
        var chests: [HarborChest] = []
        // Tallied as chests are earned. Recounting every chest for every week made a year of history slow to draw.
        var collection = HarborCollection()
        var bonusPlanks = 0
        var branchTiers: [HarborBranch: Int] = [:]
        var branchBuilds: [HarborBranchBuild] = []
        let sharkCap = maxSharks(for: founder)
        let startingVillagers = shipwreck ? castawaysAtStart : villagersAtStart

        var works = IslandWorks(founder: founder, people: startingVillagers, raftFirst: raftLaunched)
        func earn(week: HarborWeek, key: Int, goalMet: Bool, quests: Bool = true) {
            let earned = HarborChest.earned(weekKey: key, activity: week.activity, goalMet: goalMet, marks: goalMet ? GoalMarks.reached(points: week.points, target: week.target) : 0, playerID: playerID)
            chests += earned
            collection.add(earned)
            bonusPlanks = collection.duplicatePlanks
            // Side quests open with the harbor, once a shipwreck's camp is finished.
            guard quests else { return }
            for quest in SideQuest.allCases where quest.isDone(in: week.activity) {
                let tier = branchTiers[quest.branch, default: 0]
                branchBuilds.append(HarborBranchBuild(branch: quest.branch, tier: tier))
                branchTiers[quest.branch] = tier + 1
            }
        }

        for (index, week) in closedWeeks.enumerated() {
            let isWreck = wreckWeek == .closed && index == 0
            let points = isWreck ? pastCamp : max(week.points, 0)
            // Sharks that arrived after earlier misses cut this week's catch; defenses built so far cut what they take.
            let defending = HarborDefenses.tier(for: harborLifetime + points)
            let key = week.key != 0 ? week.key : index + 1
            lifetime += max(week.points, 0)
            earn(week: week, key: key, goalMet: week.met, quests: !isWreck || pastCamp > 0)
            // The camp itself doesn't fish.
            if points > 0 || !isWreck {
                works.openDoors = key <= openDoorsThrough
                works.oldStores = key <= oldStoresThrough
                works.play(points: points, from: harborLifetime, bonusPlanks: bonusPlanks, landmarks: landmarkCount, sharks: sharks, plainSharks: plainSharks, defenses: defending, goal: Double(week.target))
                harborLifetime += points
            }
            if week.met {
                landmarkCount += 1
                sharks = 0
                plainSharks = 0
                works.meetGoal(landmarks: landmarkCount, firstCatch: isWreck)
            } else if !isWreck {
                sharks = min(sharks + 1, sharkCap)
                plainSharks = min(plainSharks + 1, maxSharks(for: nil))
                works.raid(sharks: sharks, plainSharks: plainSharks, defenses: defending)
            }
            if points > 0 || !isWreck { works.eat(met: week.met) } else { works.eat() }
        }

        // A waiting week whose goal is known keeps the chests it showed; only its landmark waits for the week to close.
        // Each open week is played with the duplicates known by its own end, just as it will be once it closes.
        var bonusByOpenWeek: [Int] = []
        for (index, week) in unclosedWeeks.enumerated() {
            defer { bonusByOpenWeek.append(bonusPlanks) }
            earn(week: week, key: week.key != 0 ? week.key : 100_000 + index, goalMet: week.target > 0 && week.points >= Double(week.target), quests: !(wreckWeek == .waiting && index == 0) || pastCamp > 0)
        }
        let current = HarborWeek(points: currentWeekPoints, met: currentWeekMet, closed: false, key: currentWeekKey, activity: currentActivity, target: Int(currentWeekTarget))
        earn(week: current, key: currentWeekKey != 0 ? currentWeekKey : 999_999, goalMet: currentWeekMet, quests: wreckWeek != .current || pastCamp > 0)

        let waiting = max(unclosedPoints, 0) + unclosedWeeks.reduce(0) { $0 + max($1.points, 0) }
        let thisWeek = max(currentWeekPoints, 0) + waiting
        let thisWeekForHarbor = thisWeek - (wreckWeek == .waiting || wreckWeek == .current ? wreckPoints - pastCamp : 0)
        harborLifetime += thisWeekForHarbor
        let defenses = HarborDefenses(points: harborLifetime)
        // The first week still open starts from settled history, so its trade is final. Weeks after it might still
        // gain a shark or an empty larder when it closes, so theirs waits: planks shown must never be taken back.
        works.openDoors = openDoorsThrough > 0 && currentWeekKey <= openDoorsThrough
        works.oldStores = oldStoresThrough > 0 && currentWeekKey <= oldStoresThrough
        var laidSoFar = harborLifetime - thisWeekForHarbor
        var tradeIsFinal = unclosedPoints <= 0
        func playOpen(_ points: Double, bonus: Int, goal: Double) {
            works.play(points: points, from: laidSoFar, bonusPlanks: bonus, landmarks: landmarkCount, sharks: sharks, plainSharks: plainSharks,
                       defenses: HarborDefenses.tier(for: laidSoFar + points), goal: goal, trades: tradeIsFinal)
            laidSoFar += points
        }
        if unclosedPoints > 0 { playOpen(unclosedPoints, bonus: bonusPlanks, goal: 0) }
        for (index, week) in unclosedWeeks.enumerated() {
            playOpen(wreckWeek == .waiting && index == 0 ? pastCamp : max(week.points, 0), bonus: bonusByOpenWeek[index], goal: Double(week.target))
            tradeIsFinal = false
        }
        works.startCounting()
        playOpen(wreckWeek == .current ? pastCamp : max(currentWeekPoints, 0), bonus: bonusPlanks, goal: currentWeekTarget)
        lifetime += thisWeek
        if currentWeekMet {
            landmarkCount += 1
            sharks = 0
            works.meetGoal(landmarks: landmarkCount, firstCatch: wreckWeek == .current)
        }

        let camp: ShipwreckCamp? = wreckWeek == .none ? nil : ShipwreckCamp(
            founder: founder,
            isActive: wreckWeek != .closed,
            points: wreckPoints,
            cost: campCost,
            launched: raftLaunched,
            raftFraction: raftLaunched ? 1
                : wreckWeek == .current && currentWeekTarget > 0 ? min(wreckPoints / currentWeekTarget, 0.95)
                : min(wreckPoints / 80, 0.9)
        )
        let raftFirst = raftLaunched

        let laid = planks(for: harborLifetime) + bonusPlanks + works.tradePlanks
        let completed = projectsCompleted(planks: laid)
        let spent = (0..<completed).reduce(0) { $0 + plankCost(at: $1) }

        return HarborState(
            founder: founder,
            lifetimePoints: lifetime,
            planksLaid: laid,
            completedProjects: (0..<completed).map { project(at: $0, founder: founder) },
            currentProject: project(at: completed, founder: founder),
            currentPlanks: laid - spent,
            nextPlankFraction: harborLifetime - Double(planks(for: harborLifetime)) * pointsPerPlank,
            landmarks: (0..<landmarkCount).map { landmark(listIndex: $0, raftFirst: raftFirst, founder: founder) },
            sharks: sharks,
            fish: Int(works.home.larder.rounded(.down)),
            villagers: works.home.people,
            boats: works.boats(completed),
            homes: works.homes(completed),
            thisWeekLandmarkBuilt: currentWeekMet,
            chests: chests,
            collection: collection,
            branchBuilds: branchBuilds,
            quests: SideQuest.allCases.map { SideQuestProgress(quest: $0, progress: $0.progress(in: currentActivity)) },
            camp: camp,
            defenses: defenses,
            economy: works.economy(completed: completed, landmarks: landmarkCount, defenses: defenses.tier, sharks: sharks, points: harborLifetime, met: currentWeekMet),
            fortress: HarborFortress(points: harborLifetime)
        )
    }

    /// A harbor drawn from counts alone, for a friend's link or a preview. Nothing is scored.
    static func display(
        builds: Int,
        landmarks: Int,
        villagers: Int? = nil,
        fish: Int? = nil,
        founder: HarborFounder? = nil
    ) -> HarborState {
        let completed = max(builds, 0)
        let projects = (0..<completed).map { project(at: $0, founder: founder) }
        let landmarkList = (0..<max(landmarks, 0)).map { landmark(at: $0, founder: founder) }
        let homes = projects.filter(\.isHome).count
        let boats = projects.filter(\.isBoat).count
        let people = villagers ?? villagersAtStart + 2 * homes + landmarkList.count
        return HarborState(
            founder: founder,
            lifetimePoints: 0,
            planksLaid: projects.reduce(0) { $0 + $1.planks },
            completedProjects: projects,
            currentProject: project(at: completed, founder: founder),
            currentPlanks: 0,
            nextPlankFraction: 0,
            landmarks: landmarkList,
            sharks: 0,
            fish: fish ?? completed * 12,
            villagers: people,
            boats: boats,
            homes: homes,
            thisWeekLandmarkBuilt: false,
            economy: HarborEconomy(
                fishers: HarborEconomy.crew(boats: boats, people: people),
                hasSmoker: projects.contains { $0.kind == .dryingRack } || landmarkList.contains { $0.kind == .smokehouse },
                hasTrader: completed > 0
            ),
            fortress: HarborFortress(points: Double(projects.reduce(0) { $0 + $1.planks }))
        )
    }

    // MARK: - Build order

    /// One point lays one plank, so the meter moves with every minute of effort.
    static let pointsPerPlank = 1.0

    static func planks(for lifetimePoints: Double) -> Int {
        // A hair of tolerance so 40.0 points computed as 39.9999 still lays plank 40.
        Int(((lifetimePoints + 1e-9) / pointsPerPlank).rounded(.down))
    }

    static func projectsCompleted(planks: Int) -> Int {
        guard planks < buildTotals[buildTotals.count - 1] else {
            return buildTotals.count - 1 + (planks - buildTotals[buildTotals.count - 1]) / topCost
        }
        // The last total the planks cover.
        var low = 0, high = buildTotals.count - 1
        while low < high {
            let middle = (low + high + 1) / 2
            if buildTotals[middle] <= planks { low = middle } else { high = middle - 1 }
        }
        return low
    }

    /// Planks it takes to finish the first `count` builds.
    static func planksNeeded(forBuilds count: Int) -> Int {
        count < buildTotals.count ? buildTotals[count] : buildTotals[buildTotals.count - 1] + (count - buildTotals.count + 1) * topCost
    }

    static func plankCost(at index: Int) -> Int {
        guard index >= planCosts.count else { return planCosts[index] }
        return min(firstPlaceCost + (index - planCosts.count) / HarborChapter.buildsEach * placeCostStep, topCost)
    }

    /// Boats and homes among the first `count` builds, counted forward as the harbor grows.
    struct BuildTally {
        let kinds: [HarborProject.Kind]
        private(set) var count = 0
        private(set) var boats = 0
        private(set) var homes = 0
        private(set) var racks = 0

        init(founder: HarborFounder?) {
            kinds = HarborState.plan(for: founder).map(\.0)
        }

        mutating func advance(to target: Int) {
            if target < count { count = 0; boats = 0; homes = 0; racks = 0 }
            while count < target {
                let kind = count < kinds.count ? kinds[count] : HarborState.kind(of: HarborChapter.order[(count - kinds.count) % HarborChapter.buildsEach])
                if kind == .rowboat || kind == .fishingBoat || kind == .sailboat { boats += 1 }
                if kind == .hut { homes += 1 }
                if kind == .dryingRack { racks += 1 }
                count += 1
            }
        }
    }

    /// Plank cost by position. Shared by every founder so the same effort finishes the same number of builds.
    private static let planCosts = [12, 16, 20, 24, 28, 32, 40, 44, 48, 52, 60]
    /// Each new place asks a little more than the last.
    private static let firstPlaceCost = 64
    private static let placeCostStep = 6
    private static let topCost = 130
    /// Planks needed for the first `n` builds, far enough ahead that every cost has reached the top.
    private static let buildTotals: [Int] = (0..<400).reduce(into: [0]) { $0.append($0[$0.count - 1] + plankCost(at: $1)) }

    /// How many of the first builds are repairs to the abandoned village.
    static let repairCount = 11
    static let maxHomeLevel = 3

    /// Repairs finished so far.
    var repairs: Int { min(completedProjects.count, Self.repairCount) }

    private static func plan(for founder: HarborFounder?) -> [(HarborProject.Kind, String)] {
        switch founder {
        case nil:
            [(.pier, "Fishing pier"), (.netRack, "Net rack"), (.hut, "First hut"), (.rowboat, "Rowboat"),
             (.dryingRack, "Drying racks"), (.hut, "Second hut"), (.fishingBoat, "Fishing boat"), (.market, "Market stall"),
             (.boardwalk, "Boardwalk"), (.hut, "Third hut"), (.sailboat, "Sailboat")]
        case .fisher:
            [(.pier, "Fishing pier"), (.rowboat, "Rowboat"), (.netRack, "Net rack"), (.hut, "First hut"),
             (.fishingBoat, "Fishing boat"), (.dryingRack, "Drying racks"), (.hut, "Second hut"), (.market, "Fish market"),
             (.sailboat, "Sailboat"), (.boardwalk, "Boardwalk"), (.hut, "Third hut")]
        case .builder:
            [(.pier, "Stone quay"), (.quarry, "Quarry"), (.hut, "Stone cottage"), (.boardwalk, "Paved road"),
             (.rowboat, "Rowboat"), (.hut, "Stone house"), (.market, "Mason's yard"), (.dryingRack, "Drying racks"),
             (.fishingBoat, "Fishing boat"), (.hut, "Stone hall"), (.sailboat, "Sailboat")]
        case .ranger:
            [(.pier, "Log jetty"), (.lumberCamp, "Lumber camp"), (.hut, "Treehouse"), (.rowboat, "Canoe"),
             (.dryingRack, "Smoking racks"), (.hut, "Forest lodge"), (.netRack, "Net rack"), (.fishingBoat, "Fishing boat"),
             (.boardwalk, "Rope bridge"), (.hut, "Second treehouse"), (.sailboat, "Sailboat")]
        }
    }

    fileprivate static func kind(of slot: HarborChapter.Slot) -> HarborProject.Kind {
        switch slot {
        case .feature: .feature
        case .home: .hut
        case .boat: .fishingBoat
        case .upgrade: .homeUpgrade
        }
    }

    /// After the repairs the island grows one place at a time (see `HarborChapter`), forever.
    static func project(at index: Int, founder: HarborFounder? = nil) -> HarborProject {
        let entries = plan(for: founder)
        if index < entries.count {
            return HarborProject(index: index, kind: entries[index].0, name: entries[index].1, planks: planCosts[index])
        }
        let n = index - entries.count
        let (chapter, round, step) = HarborChapter.locate(n)
        let slot = HarborChapter.order[step]
        /// How many of this kind this place has had, this one included.
        let nth = HarborChapter.order.prefix(step + 1).filter { $0 == slot }.count
        let place = n / HarborChapter.buildsEach
        let cost = plankCost(at: index)
        switch slot {
        case .feature(let k):
            let feature = chapter.features[k]
            return HarborProject(index: index, kind: .feature, name: HarborChapter.ordinal(feature.name, round: round), planks: cost, feature: feature)
        case .home:
            return HarborProject(index: index, kind: .hut, name: "\(chapter.home) \(round * homesPerPlace + nth)", planks: cost)
        case .boat:
            let k = place * boatsPerPlace + nth - 1
            let names = HarborChapter.boatNames
            return HarborProject(index: index, kind: .fishingBoat, name: "The \(names[k % names.count])" + (k < names.count ? "" : " \(k / names.count + 1)"), planks: cost)
        case .upgrade:
            let (home, level) = upgradeTarget(place * upgradesPerPlace + nth - 1)
            let target = homeIndex(home, founder: founder)
            return HarborProject(index: index, kind: .homeUpgrade, name: "\(project(at: target, founder: founder).name), level \(level)",
                                 planks: cost, upgrades: target, level: level)
        }
    }

    private static let homesPerPlace = HarborChapter.order.filter { $0 == .home }.count
    private static let boatsPerPlace = HarborChapter.order.filter { $0 == .boat }.count
    private static let upgradesPerPlace = HarborChapter.order.filter { $0 == .upgrade }.count

    /// Which home the `k`th upgrade improves. The first three homes reach the top level first, then each newer home in turn.
    private static func upgradeTarget(_ k: Int) -> (home: Int, level: Int) {
        if k < 6 { return (k % 3, 2 + k / 3) }
        return (3 + (k - 6) / 2, 2 + (k - 6) % 2)
    }

    /// Build index of the `n`th home. Every plan repairs three, then each place adds its own.
    private static func homeIndex(_ n: Int, founder: HarborFounder?) -> Int {
        let entries = plan(for: founder)
        let planned = entries.indices.filter { entries[$0].0 == .hut }
        guard n >= planned.count else { return planned[n] }
        let later = n - planned.count
        let steps = HarborChapter.order.indices.filter { HarborChapter.order[$0] == .home }
        return entries.count + later / homesPerPlace * HarborChapter.buildsEach + steps[later % homesPerPlace]
    }

    // MARK: - What just changed

    /// The one line shown when a build finishes: what's fixed, who it's for, and any new land.
    var finishedLine: String? {
        guard let done = completedProjects.last else { return nil }
        var line: String
        if done.isHome {
            line = "\(done.name) \(done.isRepair ? "repaired" : "built"). "
                + (economy.waiting == 0 ? "2 people moved in." : "People move in once there's enough fish.")
        } else if done.kind == .homeUpgrade {
            line = "\(done.name). More room for the family."
        } else {
            line = "\(done.name) \(done.isRepair ? "repaired" : "built")."
        }
        if done.index == Self.repairCount - 1 { line += " The whole village is mended. Next: \(HarborChapter.all[0].inline)." }
        if done.index >= Self.repairCount {
            let here = HarborChapter.locate(done.index - Self.repairCount)
            if here.step == HarborChapter.buildsEach - 1 {
                line += " \(here.chapter.name) is finished. Next: \(HarborChapter.locate(done.index - Self.repairCount + 1).chapter.inline)."
            }
        }
        let before = HarborLayout.landStage(completed: Array(completedProjects.dropLast()), current: done, landmarks: landmarks)
        let now = HarborLayout.landStage(of: self)
        if now > before { line += " " + HarborLand.growthLine(stage: now) }
        return line
    }

    private static let landmarkInfo: [HarborLandmark.Kind: (String, String)] = [
        .lighthouse: ("Lighthouse", "Boats find their way home after dark."),
        .watchtower: ("Watchtower", "Lookouts spot sharks before they reach the nets."),
        .boatyard: ("Boatyard", "Bigger hulls for deeper water."),
        .marketHall: ("Market hall", "Traders sail in for your catch."),
        .smokehouse: ("Smokehouse", "The catch keeps through lean weeks."),
        .harborWall: ("Harbor wall", "Calm water inside, whatever the sea does."),
        .windmill: ("Windmill", "Bread for everyone, so the fish go further."),
        .bellTower: ("Bell tower", "Rings when the boats come in."),
        .townSquare: ("Town square", "Somewhere for everyone to gather."),
        .bridge: ("Stone bridge", "The harbor reaches the next cove."),
    ]

    private static func landmarkOrder(for founder: HarborFounder?) -> [HarborLandmark.Kind] {
        switch founder {
        case nil: [.lighthouse, .watchtower, .boatyard, .marketHall, .smokehouse, .harborWall, .windmill, .bellTower, .townSquare, .bridge]
        case .fisher: [.lighthouse, .boatyard, .smokehouse, .marketHall, .watchtower, .harborWall, .windmill, .bellTower, .townSquare, .bridge]
        case .builder: [.harborWall, .lighthouse, .bellTower, .townSquare, .bridge, .watchtower, .boatyard, .marketHall, .smokehouse, .windmill]
        case .ranger: [.watchtower, .lighthouse, .windmill, .smokehouse, .boatyard, .marketHall, .harborWall, .bellTower, .townSquare, .bridge]
        }
    }

    static func landmark(at index: Int, founder: HarborFounder? = nil) -> HarborLandmark {
        let order = landmarkOrder(for: founder)
        if index < order.count, let info = landmarkInfo[order[index]] {
            return HarborLandmark(index: index, kind: order[index], name: info.0, line: info.1)
        }
        let (wonder, round, part) = HarborWonder.locate(index - order.count)
        let left = HarborWonder.parts - part
        return HarborLandmark(
            index: index, kind: .wonder, name: HarborChapter.ordinal(wonder.partNames[part - 1], round: round),
            line: left == 0 ? "Four weekly goals, and it's finished." : left == 1 ? "One more weekly goal finishes it." : "\(left) more weekly goals finish it.",
            wonder: wonder, part: part
        )
    }
}
