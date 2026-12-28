import Foundation

/// How the island feeds itself. Effort sends boats out, the catch feeds people and the spare is traded for planks,
/// planks become homes and boats, homes bring people, and people crew the next boat.
struct HarborEconomy: Equatable {
    /// One per boat at sea. A boat nobody can crew stays at its mooring.
    var fishers = 0
    var hasSmoker = false
    var hasTrader = false
    /// Newcomers with a home ready but not enough fish to feed them yet.
    var waiting = 0
    /// Fish landed this week, and what became of the spare.
    var caught = 0.0
    /// What reached the stores this week.
    var netCaught = 0.0
    var traded = 0.0
    var weekTradePlanks = 0
    /// Every plank the trader has ever brought.
    var tradePlanks = 0
    /// There was a week of food in store when this week began, so spare fish go to the trader.
    var isTrading = false
    /// Fish each person eats a week.
    var appetite = HarborState.fishEatenPerVillager

    /// The most fish the stores hold: so many weeks of eating, more with every couple of fortress levels.
    var capacity = 0
    /// Goal weeks in a row, up to five. Each one makes the trader pay better; a miss costs two, not all of them.
    var momentum = 0
    /// How many of the workshops are boarded up, 0...1. Only after the stores ran out in a week that missed its goal.
    var closed = 0.0
    /// Fish the island eats before next week, and what a point brings home once the trader has had his share.
    var weeklyNeed = 0.0
    var netPerPoint = 0.0
    /// Points to go until every boarded workshop is open again.
    var pointsToReopen = 0

    /// What the buildings do between them, and the food they've brought in this week on top of the catch.
    var works = HarborWorks()
    var grown = 0.0

    /// The share of the weekly goal that keeps the stores level. Meeting the goal gets ahead; half a goal falls behind.
    /// It follows the player's own goal, so the village needs everyone about as much.
    static let holdShare = 0.7
    /// Even a tiny village has a shed.
    static let smallestStores = 100.0

    static let maxMomentum = 5
    static let momentumBonus = 0.1
    static func momentum(_ now: Int, met: Bool) -> Int { met ? min(now + 1, maxMomentum) : max(now - 2, 0) }

    /// Weeks of food the stores hold at a fortress level: 2 to begin with, 6 for the crowned citadel.
    static func storeWeeks(fortress level: Int) -> Int { 2 + min(max(level, 0), HarborFortress.levels.count) / 2 }

    /// How many workshops board up after so many lean weeks in a row.
    static func share(leanWeeks: Int) -> Double { leanWeeks <= 0 ? 0 : min(0.25 + 0.25 * Double(leanWeeks), 0.75) }
    /// Catching this much of a week's eating opens every workshop again.
    static let reopenShare = 0.5

    /// What the trader wants for one plank.
    static let fishPerPlank = 8.0
    /// The most fish the trader takes per point, so planks always come mostly from the player's own effort.
    static let maxTradedPerPoint = 2.5

    /// Past this many people, home gardens cover most of what each extra person eats. Without them a small weekly
    /// goal would run short of fish within months and trade would stop for good.
    static let gardensFrom = 24

    /// Fish everyone eats in a week.
    static func eaten(people: Int, appetite: Double) -> Double {
        appetite * (Double(min(people, gardensFrom)) + 0.1 * Double(max(people - gardensFrom, 0)))
    }

    /// Someone always stays ashore to build.
    static func crew(boats: Int, people: Int) -> Int { min(boats, max(people - 1, 0)) }

    /// How much of the catch goes to the trader, by how many weeks of food are in store when the week starts.
    /// Food first: nothing is sold while there's less than a week put by.
    static func tradeShare(weeksOfFood: Double) -> Double {
        switch weeksOfFood {
        case ..<1: 0
        case ..<2: 0.2
        case ..<4: 0.4
        default: 0.6
        }
    }

    enum Role: String, CaseIterable {
        case builder, fisher, trader, smoker, lookout

        func title(_ count: Int) -> String {
            let name = switch self {
            case .builder: "builder"
            case .fisher: "fisher"
            case .trader: "trader"
            case .smoker: "smoker"
            case .lookout: "lookout"
            }
            return "\(count) \(name)\(count == 1 ? "" : "s")"
        }
    }
}

/// What one workout brought in.
struct SessionHaul: Equatable {
    var caught = 0
    var traded = 0
    var planks = 0
    /// What the workout put on the island, biggest first.
    var built: [String] = []
    /// Small things that turned up along the way.
    var keepsakes: [String] = []
    var chests = 0
    /// People who moved in because of it.
    var newcomers: [String] = []

    /// One plain line for the recap, or nil when no boat went out.
    var line: String? {
        guard caught > 0 else { return nil }
        let catchLine = "The boats caught \(caught) fish."
        guard planks > 0 else { return catchLine }
        return catchLine + " The trader swapped \(traded) for \(planks) extra \(planks == 1 ? "plank" : "planks")."
    }
}

extension HarborState {
    /// Weeks everyone could eat from what's in store.
    var weeksOfFood: Double { Double(fish) / max(economy.weeklyNeed > 0 ? economy.weeklyNeed : HarborEconomy.eaten(people: villagers, appetite: economy.appetite), 1) }

    /// "2½ of 4 weeks of food": what's stored, and what there's room for.
    var foodLine: String {
        guard economy.weeklyNeed > 0, economy.capacity > 0 else { return weeksOfFood < 1 ? "less than a week of food" : "\(Int(weeksOfFood)) weeks of food" }
        let room = max(Int((Double(economy.capacity) / economy.weeklyNeed).rounded()), 1)
        if storesFraction >= 0.995 { return "full, \(room) weeks of food" }
        if fish <= 0 { return "empty" }
        guard weeksOfFood >= 0.95 else { return "less than a week of food" }
        // To the nearest half, so the words agree with the gauge beside them.
        let half = (weeksOfFood * 2).rounded() / 2
        return (half == half.rounded() ? "\(Int(half))" : "\(Int(half))½") + " of \(room) weeks of food"
    }

    /// How full the stores are, 0...1.
    var storesFraction: Double { economy.capacity > 0 ? min(Double(fish) / Double(economy.capacity), 1) : 0 }

    /// Points still needed this week for the stores to end it no emptier than they began.
    var pointsToHold: Int {
        guard economy.netPerPoint > 0, storesFraction < 0.995 else { return 0 }
        return max(Int(((economy.weeklyNeed - economy.netCaught) / economy.netPerPoint - 0.01).rounded(.up)), 0)
    }

    /// What the village asks of this week, in one line.
    var needLine: String {
        if economy.closed > 0 { return "\(economy.pointsToReopen) \(economy.pointsToReopen == 1 ? "point opens" : "points open") every workshop again." }
        if pointsToHold > 0 { return "\(pointsToHold) more \(pointsToHold == 1 ? "point" : "points") this week keeps the stores level." }
        if storesFraction >= 0.995 {
            guard let next = fortress.next else { return "The stores are full." }
            return HarborEconomy.storeWeeks(fortress: fortress.level + 1) > HarborEconomy.storeWeeks(fortress: fortress.level)
                ? "The stores are full. The \(next.name.lowercased()) holds another week." : "The stores are full."
        }
        return "Enough for this week. The rest fills the stores."
    }

    /// What a run of goal weeks is worth at the market.
    var momentumLine: String? {
        guard economy.momentum > 0 else { return nil }
        return "The trader pays \(Int((Double(economy.momentum) * HarborEconomy.momentumBonus * 100).rounded()))% more"
    }

    /// The one thing worth knowing about the island's economy right now.
    var economyLine: String {
        if economy.fishers == 0 { return "No boat out yet. Mend one and someone can go fishing." }
        if economy.closed > 0 { return "The stores ran out, so some workshops are boarded up. Nothing's lost. They open one by one as you move." }
        if economy.waiting > 0 {
            let who = economy.waiting == 1 ? "1 person is" : "\(economy.waiting) people are"
            return "\(who) waiting to move in. More fish, or this week's goal, lets them in."
        }
        if economy.isTrading { return "Every \(Int(HarborEconomy.fishPerPlank)) spare fish buy an extra plank." }
        return weeksOfFood < 1
            ? "Everyone eats first. With a week of food stored, the trader swaps the spare for planks."
            : "There's food in store. Next week the trader starts swapping spare fish for planks."
    }

    /// Who does what, most needed first. Everyone left over is family.
    var jobs: [(role: HarborEconomy.Role, count: Int)] {
        guard !isCampStage else { return [] }
        var free = villagers
        var jobs: [(role: HarborEconomy.Role, count: Int)] = []
        func hire(_ role: HarborEconomy.Role, _ wanted: Int) {
            let count = min(wanted, free)
            guard count > 0 else { return }
            free -= count
            jobs.append((role, count))
        }
        hire(.fisher, economy.fishers)
        // Bigger villages can spare more hands for building.
        hire(.builder, min(1 + villagers / 12, 3))
        if economy.hasTrader { hire(.trader, 1) }
        if economy.hasSmoker { hire(.smoker, 1) }
        if defenses.tier > 0 { hire(.lookout, 1) }
        return jobs
    }
}

/// Plays the economy forward through history. Trade is worked out on a plain island without founder perks or choices, so
/// the same effort lays the same planks whoever settled it and whatever they build first. Perks show in the player's own larder: more fish, smaller raids.
struct IslandWorks {
    struct Stores {
        var larder = 0.0
        var people: Int
        var waiting = 0

        /// Puts a catch away. Full stores take no more, but a full store never shrinks because of it.
        mutating func store(_ fish: Double, capacity: Double) {
            if fish <= 0 { larder = max(larder + fish, 0) } else if larder < capacity { larder = min(larder + fish, capacity) }
        }

        /// Homes and landmarks bring people, but nobody moves in to go hungry.
        mutating func settle(_ target: Int, appetite: Double, freely: Bool) {
            while people < target, freely || larder >= HarborEconomy.eaten(people: people + 1, appetite: appetite) { people += 1 }
            waiting = max(target - people, 0)
        }
    }

    private let founder: HarborFounder?
    private let startingPeople: Int
    private let raftFirst: Bool
    private var tally: HarborState.BuildTally
    private var plainTally = HarborState.BuildTally(order: HarborBuildOrder())

    private(set) var home: Stores
    private var plain: Stores
    /// Fish sold, and what they were worth: after a run of goal weeks the trader gives more for each.
    private var soldFish = 0.0
    private var soldBefore = 0.0
    private(set) var tradedFish = 0.0
    private var completed = 0
    private var nextBuildAt = 0
    private var crewChanged = true
    private var landmarks = 0
    private var weekShare = 0.0
    private var caught = 0.0
    private var grown = 0.0
    private var done = 0.0
    private var countFrom = 0.0
    var openDoors = false
    /// Planks carried over from an earlier build of the app. See `IslandKeep`.
    var keptPlanks = 0

    mutating func keep(people: Int, completed: Int) {
        guard people > home.people else { return }
        tally.advance(to: completed)
        home.people = people
        home.waiting = max(startingPeople + landmarks + 2 * tally.homes - people, 0)
    }
    /// Weeks from before the stores had a limit. Their trade stays exactly as it was, so no plank is taken back.
    var oldStores = false
    private(set) var momentum = 0
    private var leanWeeks = 0
    private var fortress = 0
    private var stored = 0.0
    private var netRate = 0.0
    /// Fish a point brought to the stores as the week began, and the week's goal.
    private var startRate = 0.0
    private var goal = 0.0
    private var lastNeed = 0.0

    init(order: HarborBuildOrder, people: Int, raftFirst: Bool) {
        founder = order.founder
        self.raftFirst = raftFirst
        startingPeople = people
        tally = HarborState.BuildTally(order: order)
        home = Stores(people: people)
        plain = Stores(people: people)
    }

    /// Counted in whole planks, with a hair of tolerance so 8 fish always make one.
    static func planks(forFish fish: Double) -> Int { Int((fish / HarborEconomy.fishPerPlank + 1e-9).rounded(.down)) }

    var tradePlanks: Int { Self.planks(forFish: tradedFish) }

    mutating func boats(_ count: Int) -> Int { tally.advance(to: count); return tally.boats }
    mutating func homes(_ count: Int) -> Int { tally.advance(to: count); return tally.homes }

    private func stands(_ kind: HarborLandmark.Kind, founder: HarborFounder?) -> Bool {
        let built = landmarks - (raftFirst ? 1 : 0)
        return (0..<min(max(built, 0), 10)).contains { HarborState.landmark(at: $0, founder: founder).kind == kind }
    }

    /// The windmill's bread makes the fish go further.
    private func appetite(_ founder: HarborFounder?) -> Double {
        HarborState.fishEatenPerVillager * (stands(.windmill, founder: founder) ? 0.75 : 1)
    }

    /// What the village goes through in a week: food for everyone and stock for the workshops. It follows the goal, so
    /// meeting it always gets ahead. When a week's goal isn't known, it's what everyone eats.
    private var need: Double {
        guard goal > 0, startRate > 0 else { return HarborEconomy.eaten(people: home.people, appetite: appetite(founder)) }
        return HarborEconomy.holdShare * (stands(.windmill, founder: founder) ? 0.9 : 1) * goal * startRate
    }

    private var homeCapacity: Double {
        max(Double(HarborEconomy.storeWeeks(fortress: fortress)) * need, HarborEconomy.smallestStores) * (oldStores ? 1 : 1 + tally.works.share(.keeps))
    }

    /// How many workshops are boarded up after this much has come in. A village in good spirits keeps more of them open.
    private func shut(caught: Double, toReopen: Double) -> Double {
        guard leanWeeks > 0, caught < toReopen else { return 0 }
        return HarborEconomy.share(leanWeeks: leanWeeks) * (1 - tally.works.share(.cheers)) * (1 - caught / max(toReopen, 1))
    }

    /// The trader's side of things never sees the newer towers, so the same effort still lays the same planks.
    private static func plainDefenses(_ count: Int) -> Int { min(count, 3) }

    private func ownFishRate(sharks: Int, defenses: Int) -> Double {
        HarborState.fishRate(boats: HarborEconomy.crew(boats: tally.boats, people: home.people), sharks: sharks, founder: founder, defenses: defenses, guarded: tally.works.share(.guards))
    }

    /// What farms, gardens and better gear add to each point, once the week's need is met. They're how a good week gets
    /// further ahead, never a way to live off half a goal.
    private var growth: Double { oldStores || goal <= 0 || done < goal ? 0 : startRate * tally.works.share(.feeds) }

    /// One week's effort, a point at a time, so a boat finished on Tuesday fishes on Wednesday.
    mutating func play(points: Double, from start: Double, bonusPlanks: Int, landmarks: Int, sharks: Int, plainSharks: Int, defenses: Int, goal: Double = 0, trades: Bool = true) {
        self.landmarks = landmarks
        fortress = HarborFortress.level(for: start)
        // A week still waiting to close may not know its goal yet. The last one is the best guess.
        if goal > 0 { self.goal = goal }
        nextBuildAt = 0
        crewChanged = true
        // Each week stands on its own catch. Carrying it over would let one good week feed every week after it.
        caught = 0
        grown = 0
        let ownAppetite = appetite(founder), plainAppetite = appetite(nil)
        let boost = oldStores ? 1 : 1 + HarborEconomy.momentumBonus * Double(momentum)
        // What the trader would take. While a week waits to close he takes nothing, but the village needs as much as ever.
        let usualShare = HarborEconomy.tradeShare(weeksOfFood: plain.larder / max(HarborEconomy.eaten(people: plain.people, appetite: plainAppetite), 1))
        weekShare = trades ? usualShare : 0
        done = 0
        var ownRate = 0.0, plainRate = 0.0
        build(laid: HarborState.planks(for: start + done) + bonusPlanks + tradePlanks + keptPlanks, ownAppetite: ownAppetite, plainAppetite: plainAppetite)
        do {
            // Sharks aren't counted: they make a week harder, not the village hungrier.
            let own = HarborState.fishRate(boats: HarborEconomy.crew(boats: tally.boats, people: home.people), sharks: 0, founder: founder)
            let shared = HarborState.fishRate(boats: HarborEconomy.crew(boats: plainTally.boats, people: plain.people), sharks: 0)
            startRate = max(own - min(shared * usualShare, HarborEconomy.maxTradedPerPoint), 0)
            let withSharks = ownFishRate(sharks: sharks, defenses: defenses)
            let sharedWithSharks = HarborState.fishRate(boats: HarborEconomy.crew(boats: plainTally.boats, people: plain.people), sharks: plainSharks, defenses: Self.plainDefenses(defenses))
            netRate = max(withSharks - min(sharedWithSharks * weekShare, HarborEconomy.maxTradedPerPoint), 0)
            // A week of food stays a week of food when boats, people or the goal change what a week takes.
            let now = need
            if lastNeed > 0, !oldStores { home.larder = min(home.larder * now / lastNeed, homeCapacity) }
            if lastNeed > 0 { lastNeed = now }
        }
        // Nothing below changes what a week takes, so the size of the stores is worked out once.
        let room = homeCapacity
        while done < points {
            let step = min(1, points - done)
            if crewChanged {
                crewChanged = false
                ownRate = ownFishRate(sharks: sharks, defenses: defenses)
                plainRate = HarborState.fishRate(boats: HarborEconomy.crew(boats: plainTally.boats, people: plain.people), sharks: plainSharks, defenses: Self.plainDefenses(defenses))
            }
            let extra = growth
            let sold = step * min(plainRate * weekShare, HarborEconomy.maxTradedPerPoint)
            caught += step * ownRate
            soldFish += sold
            tradedFish += sold * boost
            let before = home.larder
            grown += step * extra
            home.store(step * (ownRate + extra) - sold, capacity: room)
            stored += home.larder - before
            plain.larder += step * plainRate - sold
            netRate = ownRate + extra - sold / step
            done += step
            build(laid: HarborState.planks(for: start + done) + bonusPlanks + tradePlanks + keptPlanks, ownAppetite: ownAppetite, plainAppetite: plainAppetite)
        }
    }

    /// Finishes what the planks so far allow, and lets in whoever that brings.
    private mutating func build(laid: Int, ownAppetite: Double, plainAppetite: Double) {
        // Most points change nothing but the larder. Only recount for a finished build or someone at the door.
        guard laid >= nextBuildAt || home.waiting > 0 || plain.waiting > 0 else { return }
        if laid >= nextBuildAt {
            completed = HarborState.projectsCompleted(planks: laid)
            nextBuildAt = HarborState.planksNeeded(forBuilds: completed + 1)
        }
        crewChanged = true
        tally.advance(to: completed)
        plainTally.advance(to: completed)
        let base = startingPeople + landmarks
        home.settle(base + 2 * tally.homes, appetite: ownAppetite, freely: openDoors)
        plain.settle(base + 2 * plainTally.homes, appetite: plainAppetite, freely: openDoors)
    }

    /// A goal week never leaves anyone at the door.
    mutating func meetGoal(landmarks: Int, firstCatch: Bool) {
        self.landmarks = landmarks
        if firstCatch {
            home.larder += ShipwreckCamp.firstCatch
            plain.larder += ShipwreckCamp.firstCatch
        }
        let base = startingPeople + landmarks
        home.settle(base + 2 * tally.homes, appetite: 0, freely: true)
        plain.settle(base + 2 * plainTally.homes, appetite: 0, freely: true)
    }

    /// Sharks take from the larder. Smoked fish hangs out of reach, so racks halve it.
    mutating func raid(sharks: Int, plainSharks: Int, defenses: Int) {
        let smoked = tally.racks > 0 || stands(.smokehouse, founder: founder)
        home.larder = max(home.larder - HarborState.raidLoss(sharks: sharks, founder: founder, defenses: defenses, guarded: tally.works.share(.guards)) * (smoked ? 0.5 : 1), 0)
        plain.larder = max(plain.larder - HarborState.raidLoss(sharks: plainSharks, founder: nil, defenses: Self.plainDefenses(defenses)) * (plainTally.racks > 0 ? 0.5 : 1), 0)
    }

    /// The week closes: everyone eats, the stores keep what fits, and a miss with nothing left boards up workshops.
    /// Meeting the goal always keeps every door open.
    mutating func eat(met: Bool = true, points: Double = 0) {
        let need = need
        lastNeed = need
        let ranOut = home.larder < need
        home.larder = min(max(home.larder - need, 0), homeCapacity)
        plain.larder = max(plain.larder - HarborEconomy.eaten(people: plain.people, appetite: appetite(nil)), 0)
        guard !oldStores else { return }
        momentum = HarborEconomy.momentum(momentum, met: met)
        leanWeeks = met || !ranOut ? 0 : leanWeeks + 1
    }

    /// From here on is "this week".
    mutating func startCounting() {
        caught = 0
        grown = 0
        stored = 0
        countFrom = tradedFish
        soldBefore = soldFish
        weekShare = 0
    }

    mutating func economy(completed: Int, landmarks: Int, defenses: Int, sharks: Int, points: Double, met: Bool) -> HarborEconomy {
        self.landmarks = landmarks
        fortress = max(fortress, HarborFortress.level(for: points))
        let need = need, toReopen = need * HarborEconomy.reopenShare
        let crew = HarborEconomy.crew(boats: boats(completed), people: home.people)
        let rate = HarborState.fishRate(boats: crew, sharks: sharks, founder: founder, defenses: defenses, guarded: tally.works.share(.guards))
        let closed = met ? 0 : shut(caught: caught, toReopen: toReopen)
        var economy = HarborEconomy(
            fishers: HarborEconomy.crew(boats: boats(completed), people: home.people),
            hasSmoker: tally.racks > 0 || stands(.smokehouse, founder: founder),
            hasTrader: completed > 0,
            waiting: home.waiting,
            caught: caught,
            traded: soldFish - soldBefore,
            weekTradePlanks: tradePlanks - Self.planks(forFish: countFrom),
            tradePlanks: tradePlanks,
            isTrading: weekShare > 0,
            appetite: appetite(founder)
        )
        economy.netCaught = stored
        economy.works = tally.works
        economy.grown = grown
        economy.capacity = Int(homeCapacity)
        economy.momentum = met ? HarborEconomy.momentum(momentum, met: true) : momentum
        economy.closed = closed
        economy.weeklyNeed = need
        economy.netPerPoint = netRate > 0 ? netRate : rate
        economy.pointsToReopen = closed > 0 ? max(Int(((toReopen - caught) / max(rate, 0.1)).rounded(.up)), 1) : 0
        return economy
    }
}
