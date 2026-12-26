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

    func testTheRecapLineSaysWhatTheWorkoutBroughtIn() {
        XCTAssertNil(SessionHaul().line)
        XCTAssertEqual(SessionHaul(caught: 40).line, "The boats caught 40 fish.")
        XCTAssertEqual(SessionHaul(caught: 40, traded: 16, planks: 2).line, "The boats caught 40 fish. The trader swapped 16 for 2 extra planks.")
        XCTAssertEqual(SessionHaul(caught: 40, traded: 8, planks: 1).line, "The boats caught 40 fish. The trader swapped 8 for 1 extra plank.")
    }
}
