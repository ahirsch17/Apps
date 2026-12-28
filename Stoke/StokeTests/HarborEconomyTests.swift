import XCTest
@testable import Stoke

/// Boats feed people, spare fish buy planks, planks bring homes and boats, homes bring crew. These hold the promises
/// around that loop: every founder is equal, nothing shown is taken back, and people are never lost.
final class HarborEconomyTests: XCTestCase {
    private func week(_ points: Double, met: Bool = true, _ key: Int, closed: Bool = true) -> HarborWeek {
        HarborWeek(points: points, met: met, closed: closed, key: key)
    }

    private func island(_ weeks: [HarborWeek], waiting: [HarborWeek] = [], now: Double = 0, met: Bool = false,
                        founder: HarborFounder? = .fisher, openDoorsThrough: Int = 0) -> HarborState {
        HarborState.compute(closedWeeks: weeks, unclosedWeeks: waiting, currentWeekPoints: now, currentWeekMet: met,
                            currentWeekKey: weeks.count + waiting.count + 1, founder: founder, playerID: "p",
                            openDoorsThrough: openDoorsThrough)
    }

    /// Mixed histories: strong weeks, light ones and misses.
    private func history(_ seed: Int, weeks: Int) -> [HarborWeek] {
        (1...weeks).map { k in
            let n = (k * 7919 + seed * 104_729) % 201
            return week(Double(n), met: n > 70, k)
        }
    }

    func testEveryFounderLaysTheSamePlanksForTheSameEffort() {
        for seed in 0..<40 {
            let weeks = history(seed, weeks: 30)
            let plain = island(weeks, now: 70, founder: nil).planksLaid
            for founder in HarborFounder.allCases {
                XCTAssertEqual(island(weeks, now: 70, founder: founder).planksLaid, plain, "\(founder), history \(seed)")
            }
        }
    }

    func testNothingShrinksAsAWeekFillsWaitsAndCloses() {
        for seed in 0..<40 {
            let weeks = history(seed, weeks: 12)
            var last = island(weeks)
            for points in stride(from: 5.5, through: 180, by: 17.5) {
                let next = island(weeks, now: points)
                XCTAssertGreaterThanOrEqual(next.planksLaid, last.planksLaid)
                XCTAssertGreaterThanOrEqual(next.villagers, last.villagers)
                XCTAssertGreaterThanOrEqual(next.fish, last.fish, "Trade never empties the store.")
                last = next
            }
            let waiting = island(weeks, waiting: [week(180.5, met: false, 13, closed: false)], now: 60)
            XCTAssertGreaterThanOrEqual(waiting.planksLaid, last.planksLaid)
            for met in [true, false] {
                let closed = island(weeks + [week(180.5, met: met, 13)], now: 60)
                XCTAssertGreaterThanOrEqual(closed.planksLaid, waiting.planksLaid, "History \(seed), met \(met)")
                XCTAssertGreaterThanOrEqual(closed.villagers, waiting.villagers)
            }
        }
    }

    func testEveryPointStillLaysItsOwnPlank() {
        let harbor = island((1...20).map { week(90, $0) }, now: 45)
        XCTAssertEqual(harbor.planksFromEffort, 20 * 90 + 45)
        XCTAssertGreaterThan(harbor.economy.tradePlanks, 0)
        XCTAssertLessThan(harbor.economy.tradePlanks, harbor.planksFromEffort / 3, "Trade helps; effort builds the island.")
    }

    func testFoodComesFirst() {
        let first = island([], now: 80)
        XCTAssertGreaterThan(first.economy.caught, 0)
        XCTAssertFalse(first.economy.isTrading)
        XCTAssertEqual(first.economy.tradePlanks, 0, "Nothing is stored yet, so nothing is sold in week one.")
        let second = island([week(80, 1)], now: 80)
        XCTAssertTrue(second.economy.isTrading)
        XCTAssertGreaterThan(second.economy.weekTradePlanks, 0)
        XCTAssertEqual(second.economy.weekTradePlanks, Int(second.economy.traded / HarborEconomy.fishPerPlank), accuracy: 1)
        XCTAssertEqual(HarborEconomy.tradeShare(weeksOfFood: 0.9), 0)
    }

    func testBoatsNeedACrew() {
        XCTAssertEqual(HarborEconomy.crew(boats: 3, people: 2), 1, "Someone always stays ashore.")
        XCTAssertEqual(HarborEconomy.crew(boats: 3, people: 1), 0)
        XCTAssertEqual(HarborEconomy.crew(boats: 2, people: 9), 2)
        let harbor = island((1...10).map { week(100, $0) })
        XCTAssertEqual(HarborLayout.make(harbor).boats.filter(\.crewed).count, harbor.economy.fishers)
    }

    func testAGoalWeekLeavesNobodyWaitingHoweverSmallTheGoal() {
        for points in [20.0, 35, 60, 150] {
            for count in [1, 6, 26, 80] {
                let harbor = island((1...count).map { week(points, $0) })
                XCTAssertEqual(harbor.economy.waiting, 0, "\(points) points for \(count) weeks")
            }
        }
    }

    func testASmallWeeklyGoalStillTradesInTheLongRun() {
        let year = island((1...52).map { week(35, $0) }), two = island((1...104).map { week(35, $0) })
        XCTAssertGreaterThan(two.economy.tradePlanks, year.economy.tradePlanks)
        XCTAssertGreaterThan(two.weeksOfFood, 1)
    }

    func testAMissedWeekSlowsTradeButTakesNothingBuilt() {
        let good = (1...10).map { week(100, $0) }
        let missed = island(good + [week(0, met: false, 11)], now: 100)
        let kept = island(good + [week(100, 11)], now: 100)
        XCTAssertLessThan(missed.economy.caught, kept.economy.caught)
        let before = island(good)
        XCTAssertGreaterThanOrEqual(missed.villagers, before.villagers)
        XCTAssertGreaterThanOrEqual(missed.completedProjects.count, before.completedProjects.count)
    }

    func testIslandsFromBeforeFoodMatteredKeepEveryone() {
        for seed in 0..<30 {
            let weeks = history(seed, weeks: 20)
            let harbor = island(weeks, now: 30, openDoorsThrough: 21)
            XCTAssertEqual(harbor.economy.waiting, 0)
            XCTAssertEqual(harbor.villagers, HarborState.villagersAtStart + 2 * harbor.homes + harbor.landmarks.count)
        }
    }

    func testJobsNeverOutnumberPeople() {
        for count in 0...30 {
            let harbor = island(count == 0 ? [] : history(count, weeks: count), now: 40)
            XCTAssertLessThanOrEqual(harbor.jobs.reduce(0) { $0 + $1.count }, harbor.villagers)
            let layout = HarborLayout.make(harbor)
            XCTAssertLessThanOrEqual(layout.workers.count, HarborLayout.maxVillagersShown)
            for stop in layout.workers.flatMap(\.stops) { XCTAssertGreaterThan(stop.y, 0.03, "Nobody works in the sea.") }
        }
    }

    // MARK: Stores, runs of goal weeks, and running dry

    private func weeks(_ shares: [Double], goal: Int) -> [HarborWeek] {
        shares.enumerated().map { HarborWeek(points: $1 * Double(goal), met: $1 >= 1, key: $0 + 1, target: goal) }
    }

    private func village(_ shares: [Double], goal: Int, now: Double = 0, met: Bool = false, founder: HarborFounder? = .fisher, oldStoresThrough: Int = 0) -> HarborState {
        HarborState.compute(closedWeeks: weeks(shares, goal: goal), currentWeekPoints: now, currentWeekMet: met, currentWeekKey: shares.count + 1,
                            founder: founder, playerID: "p", currentWeekTarget: Double(goal), oldStoresThrough: oldStoresThrough)
    }

    private let goals = [40, 75, 110, 150, 220, 320]
    private let founders: [HarborFounder?] = [nil] + HarborFounder.allCases

    func testMeetingTheGoalAlwaysKeepsEveryWorkshopOpen() {
        for founder in founders { for goal in goals { for count in 1...60 {
            let state = village(Array(repeating: 1, count: count), goal: goal, founder: founder)
            XCTAssertEqual(state.economy.closed, 0, "\(goal) for \(count) weeks")
            if count > 12 { XCTAssertGreaterThan(state.weeksOfFood, 1, "\(founder as Any) \(goal), week \(count): meeting the goal gets ahead") }
        } } }
    }

    func testOneMissedWeekInFourIsAbsorbed() {
        for founder in founders { for goal in goals {
            for count in 12...52 {
                XCTAssertEqual(village((0..<count).map { $0 % 4 == 3 ? 0 : 1.1 }, goal: goal, founder: founder).economy.closed, 0, "\(goal), week \(count)")
            }
        } }
    }

    func testHalfAGoalForMonthsRunsTheStoresDryWhateverTheGoal() {
        for goal in goals {
            // Later towers and a few storehouses buy a few more weeks. They never make half a goal enough.
            let slack = village(Array(repeating: 1.05, count: 12) + Array(repeating: 0.5, count: 24), goal: goal)
            XCTAssertGreaterThan(slack.economy.closed, 0, "\(goal)")
            XCTAssertEqual(slack.economy.momentum, 0)
        }
    }

    func testComingBackOpensTheWorkshopsAPointAtATimeAndWellBeforeTheGoal() {
        for goal in goals {
            let shares = Array(repeating: 1.05, count: 12) + Array(repeating: 0.05, count: 6)
            let dry = village(shares, goal: goal)
            XCTAssertGreaterThan(dry.economy.closed, 0)
            XCTAssertLessThan(dry.economy.pointsToReopen, Int(Double(goal) * 0.6), "\(goal)")
            func shut(_ state: HarborState) -> Int { HarborLayout.make(state).placements.filter(\.closed).count }
            XCTAssertGreaterThan(shut(dry), 0)
            let dryLayout = HarborLayout.make(dry)
            var standing = Set(dryLayout.placements.map(\.id))
            var shutIDs = Set(dryLayout.placements.filter(\.closed).map(\.id))
            for points in stride(from: 1.0, through: Double(goal), by: 1) {
                let layout = HarborLayout.make(village(shares, goal: goal, now: points))
                let now = Set(layout.placements.filter(\.closed).map(\.id))
                // A workshop finished while the stores are dry may board on the day it lands. One already open stays open.
                XCTAssertTrue(now.intersection(standing).isSubset(of: shutIDs), "\(goal) at \(points)")
                standing.formUnion(layout.placements.map(\.id))
                shutIDs = now
            }
            XCTAssertEqual(shut(village(shares, goal: goal, now: Double(dry.economy.pointsToReopen + 1))), 0, "\(goal): the number shown is the number it takes")
            XCTAssertEqual(shut(village(shares, goal: goal, now: 1, met: true)), 0)
        }
    }

    func testRunningDryTakesNothingThatWasBuilt() {
        let good = Array(repeating: 1.05, count: 12)
        var last = village(good, goal: 150)
        for lean in 1...12 {
            let now = village(good + Array(repeating: 0.2, count: lean), goal: 150)
            XCTAssertGreaterThanOrEqual(now.planksLaid, last.planksLaid)
            XCTAssertGreaterThanOrEqual(now.villagers, last.villagers)
            XCTAssertGreaterThanOrEqual(now.fortress.level, last.fortress.level)
            let ids = Set(HarborLayout.make(now).placements.map(\.id))
            for id in HarborLayout.make(last).placements.map(\.id) where id.hasPrefix("project-") { XCTAssertTrue(ids.contains(id)) }
            last = now
        }
    }

    func testABetterFortressHoldsMoreFood() {
        XCTAssertEqual(HarborEconomy.storeWeeks(fortress: 0), 2)
        XCTAssertEqual(HarborEconomy.storeWeeks(fortress: 8), 6)
        for level in 0..<8 { XCTAssertGreaterThanOrEqual(HarborEconomy.storeWeeks(fortress: level + 1), HarborEconomy.storeWeeks(fortress: level)) }
        for goal in goals { for count in 0...80 {
            let state = village(Array(repeating: 1.3, count: count), goal: goal)
            XCTAssertLessThanOrEqual(state.fish, state.economy.capacity + 1, "\(goal), week \(count)")
        } }
    }

    func testARunOfGoalWeeksPaysMoreAndAMissCostsTwoNotAll() {
        XCTAssertEqual(HarborEconomy.momentum(5, met: true), 5)
        XCTAssertEqual(HarborEconomy.momentum(5, met: false), 3)
        XCTAssertEqual(HarborEconomy.momentum(1, met: false), 0)
        let run = village(Array(repeating: 1.05, count: 20), goal: 150)
        let broken = village((0..<20).map { $0 % 3 == 2 ? 0.95 : 1.1 }, goal: 150)
        XCTAssertEqual(run.lifetimePoints, broken.lifetimePoints, accuracy: 40)
        XCTAssertGreaterThan(run.economy.tradePlanks, broken.economy.tradePlanks)
    }

    func testThePointsToHoldTheStoresReallyHoldThem() {
        for founder in founders { for goal in [75, 150, 220] {
            let shares = Array(repeating: 1.0, count: 9) + [0.6, 0.6]
            let start = village(shares, goal: goal, founder: founder)
            let hold = start.pointsToHold
            XCTAssertGreaterThan(hold, goal / 3)
            XCTAssertLessThanOrEqual(hold, goal, "Meeting the goal is always enough.")
            XCTAssertEqual(village(shares, goal: goal, now: Double(hold) + 1, founder: founder).pointsToHold, 0, "\(founder as Any) \(goal)")
        } }
    }

    /// A finished week waits a day or two to close. The stores can't jump about while it does.
    func testStoresHoldStillWhileFinishedWeeksWaitToClose() {
        for founder in founders { for goal in goals {
            let past = weeks(Array(repeating: 1.0, count: 12) + [0.6], goal: goal)
            func state(_ waiting: [HarborWeek]) -> HarborState {
                HarborState.compute(closedWeeks: past, unclosedWeeks: waiting, currentWeekPoints: 0, currentWeekMet: false, currentWeekKey: 20,
                                    founder: founder, playerID: "p", currentWeekTarget: Double(goal))
            }
            let before = state([])
            let one = state([HarborWeek(points: 0, met: false, closed: false, key: 14, target: goal)])
            let two = state([HarborWeek(points: 0, met: false, closed: false, key: 14, target: goal), HarborWeek(points: 0, met: false, closed: false, key: 15)])
            for waiting in [one, two] {
                XCTAssertEqual(waiting.weeksOfFood, before.weeksOfFood, accuracy: 0.05, "\(founder as Any) \(goal)")
                XCTAssertEqual(waiting.economy.capacity, before.economy.capacity, accuracy: 2)
            }
        } }
    }

    /// Islands from before stores had a limit keep every plank, and every founder still lays the same ones after.
    func testOlderIslandsKeepTheirPlanksWhenTheRulesChange() {
        for seed in 0..<20 {
            let past = history(seed, weeks: 20)
            func at(_ through: Int, _ founder: HarborFounder?) -> Int {
                HarborState.compute(closedWeeks: past, currentWeekPoints: 50, currentWeekMet: false, currentWeekKey: 21, founder: founder, playerID: "p", oldStoresThrough: through).planksLaid
            }
            XCTAssertGreaterThanOrEqual(at(10, .fisher), at(21, .fisher), "Runs of goal weeks only ever add.")
            for founder in founders { XCTAssertEqual(at(10, founder), at(10, nil)) }
        }
        let old = village(Array(repeating: 1.05, count: 6) + Array(repeating: 0.1, count: 9), goal: 150, oldStoresThrough: 16)
        XCTAssertEqual(old.economy.closed, 0, "Nobody comes back to a boarded-up village for weeks before the rule.")
    }

    func testTheRecapLineSaysWhatTheWorkoutBroughtIn() {
        XCTAssertNil(SessionHaul().line)
        XCTAssertEqual(SessionHaul(caught: 40).line, "The boats caught 40 fish.")
        XCTAssertEqual(SessionHaul(caught: 40, traded: 16, planks: 2).line, "The boats caught 40 fish. The trader swapped 16 for 2 extra planks.")
        XCTAssertEqual(SessionHaul(caught: 40, traded: 8, planks: 1).line, "The boats caught 40 fish. The trader swapped 8 for 1 extra plank.")
    }
}
