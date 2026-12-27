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
    var traded = 0.0
    var weekTradePlanks = 0
    /// Every plank the trader has ever brought.
    var tradePlanks = 0
    /// There was a week of food in store when this week began, so spare fish go to the trader.
    var isTrading = false
    /// Fish each person eats a week.
    var appetite = HarborState.fishEatenPerVillager

    /// What the trader wants for one plank.
    static let fishPerPlank = 8.0
    /// The most fish the trader takes per point, so planks always come mostly from the player's own effort.
    static let maxTradedPerPoint = 2.5

    /// Past this many people, home gardens cover most of what each extra person eats. Without them a small weekly
    /// goal would run short of fish within months and trade would stop for good.
    static let gardensFrom = 24

    /// Fish everyone eats in a week.
    static func eaten(people: Int, appetite: Double) -> Double {
        appetite * (Double(min(people, gardensFrom)) + 0.25 * Double(max(people - gardensFrom, 0)))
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
    var weeksOfFood: Double { Double(fish) / max(HarborEconomy.eaten(people: villagers, appetite: economy.appetite), 1) }

    /// "Food for 3 weeks", in words that stay short however much is stored.
    var foodLine: String {
        switch weeksOfFood {
        case ..<1: "less than a week of food"
        case ..<2: "a week of food"
        case ..<9: "\(Int(weeksOfFood)) weeks of food"
        default: "plenty of food"
        }
    }

    /// The one thing worth knowing about the island's economy right now.
    var economyLine: String {
        if economy.fishers == 0 { return "No boat out yet. Mend one and someone can go fishing." }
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

/// Plays the economy forward through history. Trade is worked out on a plain island without founder perks, so the
/// same effort lays the same planks whoever settled it. Perks show in the player's own larder: more fish, smaller raids.
struct IslandWorks {
    struct Stores {
        var larder = 0.0
        var people: Int
        var waiting = 0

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
    private var plainTally = HarborState.BuildTally(founder: nil)

    private(set) var home: Stores
    private var plain: Stores
    private(set) var tradedFish = 0.0
    private var completed = 0
    private var nextBuildAt = 0
    private var crewChanged = true
    private var landmarks = 0
    private var weekShare = 0.0
    private var caught = 0.0
    private var countFrom = 0.0
    var openDoors = false

    init(founder: HarborFounder?, people: Int, raftFirst: Bool) {
        self.founder = founder
        self.raftFirst = raftFirst
        startingPeople = people
        tally = HarborState.BuildTally(founder: founder)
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

    /// One week's effort, a point at a time, so a boat finished on Tuesday fishes on Wednesday.
    mutating func play(points: Double, from start: Double, bonusPlanks: Int, landmarks: Int, sharks: Int, plainSharks: Int, defenses: Int, trades: Bool = true) {
        self.landmarks = landmarks
        nextBuildAt = 0
        crewChanged = true
        let ownAppetite = appetite(founder), plainAppetite = appetite(nil)
        weekShare = trades ? HarborEconomy.tradeShare(weeksOfFood: plain.larder / max(HarborEconomy.eaten(people: plain.people, appetite: plainAppetite), 1)) : 0
        var done = 0.0, ownRate = 0.0, plainRate = 0.0
        build(laid: HarborState.planks(for: start + done) + bonusPlanks + tradePlanks, ownAppetite: ownAppetite, plainAppetite: plainAppetite)
        while done < points {
            let step = min(1, points - done)
            if crewChanged {
                crewChanged = false
                ownRate = HarborState.fishRate(boats: HarborEconomy.crew(boats: tally.boats, people: home.people), sharks: sharks, founder: founder, defenses: defenses)
                plainRate = HarborState.fishRate(boats: HarborEconomy.crew(boats: plainTally.boats, people: plain.people), sharks: plainSharks, defenses: defenses)
            }
            let sold = step * min(plainRate * weekShare, HarborEconomy.maxTradedPerPoint)
            caught += step * ownRate
            tradedFish += sold
            home.larder = max(home.larder + step * ownRate - sold, 0)
            plain.larder += step * plainRate - sold
            done += step
            build(laid: HarborState.planks(for: start + done) + bonusPlanks + tradePlanks, ownAppetite: ownAppetite, plainAppetite: plainAppetite)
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
        home.larder = max(home.larder - HarborState.raidLoss(sharks: sharks, founder: founder, defenses: defenses) * (smoked ? 0.5 : 1), 0)
        plain.larder = max(plain.larder - HarborState.raidLoss(sharks: plainSharks, founder: nil, defenses: defenses) * (plainTally.racks > 0 ? 0.5 : 1), 0)
    }

    mutating func eat() {
        home.larder = max(home.larder - HarborEconomy.eaten(people: home.people, appetite: appetite(founder)), 0)
        plain.larder = max(plain.larder - HarborEconomy.eaten(people: plain.people, appetite: appetite(nil)), 0)
    }

    /// From here on is "this week".
    mutating func startCounting() {
        caught = 0
        countFrom = tradedFish
        weekShare = 0
    }

    mutating func economy(completed: Int, landmarks: Int, defenses: Int) -> HarborEconomy {
        self.landmarks = landmarks
        return HarborEconomy(
            fishers: HarborEconomy.crew(boats: boats(completed), people: home.people),
            hasSmoker: tally.racks > 0 || stands(.smokehouse, founder: founder),
            hasTrader: completed > 0,
            waiting: home.waiting,
            caught: caught,
            traded: tradedFish - countFrom,
            weekTradePlanks: tradePlanks - Self.planks(forFish: countFrom),
            tradePlanks: tradePlanks,
            isTrading: weekShare > 0,
            appetite: appetite(founder)
        )
    }
}
