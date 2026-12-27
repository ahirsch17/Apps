import XCTest
@testable import HyroxPace

final class PlanTests: XCTestCase {
    private func plan(_ division: Division, _ goal: Int, _ change: (inout [Athlete]) -> Void = { _ in }) -> RacePlan {
        var people = PlanBuilder.startingAthletes(division)
        change(&people)
        return PlanBuilder.plan(division, athletes: people, goal: goal)
    }

    private func check(_ plan: RacePlan, _ label: String) {
        for kind in StationKind.allCases {
            let turns = plan[kind].turns
            XCTAssertEqual(turns.reduce(0) { $0 + $1.amount }, kind.total, accuracy: 0.0001, "\(label) \(kind)")
            XCTAssertTrue(turns.allSatisfy { $0.amount > 0 }, "\(label) \(kind)")
            XCTAssertGreaterThanOrEqual(plan[kind].seconds, plan.division.fastest(kind), "\(label) \(kind)")
        }
        XCTAssertTrue(plan.runs.allSatisfy { $0 >= plan.division.fastestRun }, label)
        XCTAssertNotNil(RacePlan(data: plan.encoded), label)
    }

    /// Every division, every minute from the fastest finish ever to two and a half hours.
    func testEveryGoalAddsUpExactly() {
        for division in Division.all {
            for goal in stride(from: division.fastestFinish, through: PlanBuilder.slowestGoal, by: 60) {
                let plan = plan(division, goal)
                XCTAssertEqual(plan.finish, goal, "\(division.name) \(goal)")
                check(plan, "\(division.name) \(goal)")
            }
        }
    }

    func testEveryMixOfStrengthsAddsUp() {
        for division in Division.all {
            for a in Level.allCases {
                for b in Level.allCases {
                    let plan = plan(division, division.middleFinish) { people in
                        people[0].running = a
                        people[0].stations = Array(repeating: a, count: 8)
                        if people.count == 2 { people[1].stations = Array(repeating: b, count: 8) }
                    }
                    XCTAssertEqual(plan.finish, division.middleFinish)
                    check(plan, "\(division.name) \(a) \(b)")
                }
            }
        }
    }

    func testTurnsAlwaysAddUp() {
        for kind in StationKind.allCases {
            for count in 1...kind.maxTurns {
                for starter in 0...1 {
                    for share in stride(from: 0.0, through: 1.0, by: 0.05) {
                        let turns = PlanBuilder.turns(kind, share: share, count: count, starter: starter)
                        XCTAssertEqual(turns.count, count)
                        XCTAssertEqual(turns.first?.who, starter)
                        XCTAssertTrue(turns.allSatisfy { $0.amount > 0 })
                        XCTAssertEqual(turns.reduce(0) { $0 + $1.amount }, kind.total, accuracy: 0.0001)
                        XCTAssertTrue(zip(turns, turns.dropFirst()).allSatisfy { $0.who != $1.who })
                    }
                }
            }
        }
    }

    func testTheStrongerPartnerDoesMoreAndStarts() {
        let even = plan(Division(pair: true, field: .men), 4500)
        XCTAssertEqual(even.share(.row), 0.5, accuracy: 0.001)
        let one = plan(Division(pair: true, field: .men), 4500) { $0[0][.row] = .strong }
        XCTAssertGreaterThan(one.share(.row), 0.55)
        XCTAssertEqual(one[.row].turns.first?.who, 0)
        let two = plan(Division(pair: true, field: .men), 4500) { $0[0][.row] = .strong; $0[1][.row] = .weak }
        XCTAssertGreaterThan(two.share(.row), one.share(.row))
        XCTAssertGreaterThan(two[.row].turns.count, one[.row].turns.count)
    }

    func testStrengthsMoveTimeWithoutMovingTheGoal() {
        let solo = Division(pair: false, field: .women)
        let usual = plan(solo, 5400)
        let runner = plan(solo, 5400) { $0[0].running = .strong }
        XCTAssertLessThan(runner.runs[0], usual.runs[0])
        XCTAssertEqual(runner.finish, usual.finish)
        // In doubles you run together, so one fast runner doesn't make the team faster.
        let pair = Division(pair: true, field: .women)
        XCTAssertEqual(plan(pair, 5400) { $0[0].running = .strong }.runs, plan(pair, 5400).runs)
        XCTAssertGreaterThan(plan(pair, 5400) { $0[0].running = .weak }.runs[0], plan(pair, 5400).runs[0])
    }

    func testHandSetPartsSurviveANewGoal() {
        var mine = plan(Division(pair: true, field: .mixed), 4800)
        mine[.row].seconds = 250
        mine[.row].timeIsMine = true
        mine[.farmers].turns = [Turn(who: 1, amount: 200)]
        mine[.farmers].turnsAreMine = true
        let faster = PlanBuilder.rebuilt(mine, division: mine.division, athletes: mine.athletes, goal: 4500)
        XCTAssertEqual(faster.finish, 4500)
        XCTAssertEqual(faster[.row].seconds, 250)
        XCTAssertEqual(faster[.farmers].turns, [Turn(who: 1, amount: 200)])
        // Going solo has to drop the partner everywhere.
        let solo = Division(pair: false, field: .women)
        let alone = PlanBuilder.rebuilt(mine, division: solo, athletes: PlanBuilder.startingAthletes(solo), goal: 5400)
        XCTAssertTrue(alone.stations.allSatisfy { $0.turns.allSatisfy { $0.who == 0 } })
        XCTAssertEqual(alone.finish, 5400)
    }

    func testRunsSetByHandStillReachTheGoal() {
        var mine = plan(Division(pair: false, field: .men), 5400)
        mine.runs = Array(repeating: 330, count: 8)
        mine.runsAreMine = true
        PlanBuilder.fit(&mine)
        XCTAssertEqual(mine.finish, 5400)
        XCTAssertEqual(mine.runs, Array(repeating: 330, count: 8))
        mine.transitionsAreMine = true
        PlanBuilder.fit(&mine)
        XCTAssertEqual(mine.finish, 5400)
    }

    func testAlexAndTysRaceIsUnchanged() {
        let plan = RacePlan.example
        check(plan, "example")
        XCTAssertEqual(ProgressFormatting.clock(plan.finish), "1:19:31")
        XCTAssertEqual(plan.afterRun, 20)
        XCTAssertEqual(plan.afterStation, 15)
        XCTAssertEqual(plan[.ski].turns.map(\.amount), [275, 450, 275])
        XCTAssertEqual(plan[.ski].turns.map(\.who), [1, 0, 1])
        XCTAssertEqual(plan.workSeconds(0) + plan.workSeconds(1), 1970)
    }

    func testWeightsMatchTheRulebook() {
        let light = [102, 78, 16, 10, 4], middle = [152, 103, 24, 20, 6], heavy = [202, 153, 32, 30, 9]
        for division in Division.all {
            let expected = division.field == .mixed ? middle
                : division.field == .women ? (division.isPro ? middle : light)
                : (division.isPro ? heavy : middle)
            XCTAssertEqual(StationKind.allCases.compactMap(division.kilos), expected, division.name)
        }
        XCTAssertEqual(Division.all.count, 9)
        XCTAssertEqual(Division(pair: true, field: .mixed, pro: true), Division(pair: true, field: .mixed))
        XCTAssertNotEqual(Division(pair: false, field: .mixed).field, .mixed)
    }

    /// Each row of the table should add up to a finish inside the bracket it came from.
    func testTypicalSplitsAddUp() {
        for division in Division.all {
            for goal in stride(from: 3600, through: 7200, by: 300) {
                XCTAssertEqual(PlanBuilder.typical(division, finish: goal).finish, Double(goal), accuracy: 0.5)
            }
        }
        let mixed = PlanBuilder.typical(Division(pair: true, field: .mixed), finish: 4948)
        XCTAssertEqual(mixed.stations[StationKind.pull.rawValue], 243, accuracy: 2)
    }

    func testBrokenPlansAreRefused() {
        XCTAssertNil(RacePlan(data: Data("nope".utf8)))
        var short = RacePlan.example
        short[.row].turns.removeLast()
        XCTAssertNil(RacePlan(data: short.encoded))
        var stranger = RacePlan.example
        stranger[.row].turns[0].who = 5
        XCTAssertNil(RacePlan(data: stranger.encoded))
    }
}
