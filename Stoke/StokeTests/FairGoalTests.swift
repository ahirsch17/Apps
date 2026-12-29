import XCTest
@testable import Stoke

/// The weekly goal has to fit the person: never a few minutes' work for someone fit, never a treadmill that
/// speeds up until a steady person falls off.
@MainActor
final class FairGoalTests: XCTestCase {
    /// Plays full weeks through the real rules. Returns the goals shown and which were met.
    private func play(_ weeks: [Double], start: Int, floor: Int = 75) -> (goals: [Int], met: [Bool]) {
        var goal = start, number = 1, goals: [Int] = [], met: [Bool] = []
        for (i, earned) in weeks.enumerated() {
            let target = goal, recent = Array(weeks[max(i - 3, 0)...i])
            let before = i > 0 ? (weeks[i - 1], goals[i - 1], met[i - 1]) : nil
            goals.append(target)
            met.append(earned >= Double(target))
            if met[i] {
                goal = WeekProgression.nextTarget(current: goal, earned: earned, periodTarget: target, dayCount: 7, weekNumber: number, previousWeekEarned: before?.0,
                                                  previousWeekTarget: before?.1, previousWeekMet: before?.2, recentWeeks: recent).target
                number += 1
            } else {
                goal = WeekProgression.targetAfterMiss(current: goal, previousWeekMet: before?.2, recentWeeks: recent, floor: floor) ?? goal
            }
        }
        return (goals, met)
    }

    private func hits(_ met: [Bool]) -> Int { met.filter { $0 }.count }

    // MARK: Week to week

    func testASteadyPersonIsNeverPushedIntoMissing() {
        for points in [60.0, 100, 150, 220] {
            let year = play(Array(repeating: points, count: 52), start: Int(points * 0.85), floor: 50)
            XCTAssertEqual(hits(year.met), 52, "\(points) a week, goals \(year.goals)")
        }
    }

    func testOrdinaryUpsAndDownsMakeMostWeeks() {
        for seed in [13, 404, 1271, 2387] {
            let weeks = (0..<52).map { (week: Int) -> Double in
                let roll = Double((week * 7919 + seed) % 101) / 100
                return 120 + 60 * roll
            }
            let year = play(weeks, start: 130)
            print("FAIRGOAL wobble seed \(seed): \(hits(year.met))/52, last goal \(year.goals.last!)")
            XCTAssertGreaterThanOrEqual(hits(year.met), 36, "Seed \(seed)")
            XCTAssertGreaterThan(year.goals.last!, 110, "Still a real goal.")
        }
    }

    func testAGoalFarTooLowCatchesUpWithinWeeks() {
        let fit = play(Array(repeating: 300, count: 12), start: 134)
        print("FAIRGOAL fit 300: \(fit.goals)")
        XCTAssertGreaterThanOrEqual(fit.goals[7], 240)
        XCTAssertLessThanOrEqual(fit.goals.max()!, 270, "Never past what they really do.")
        XCTAssertEqual(hits(fit.met), 12)
    }

    func testAGoalFarTooHighComesDownWithinWeeks() {
        let year = play(Array(repeating: 120, count: 26), start: 189)
        print("FAIRGOAL 120 against 189: \(year.goals.prefix(10)), \(hits(year.met))/26")
        XCTAssertLessThanOrEqual(year.met.firstIndex(of: true)!, 5)
        XCTAssertGreaterThanOrEqual(hits(year.met), 21)
    }

    func testOneSickWeekBarelyMovesTheGoal() {
        XCTAssertNil(WeekProgression.targetAfterMiss(current: 130, previousWeekMet: true, recentWeeks: [150, 145, 155, 0]), "The usual week still supports it.")
        XCTAssertNil(WeekProgression.targetAfterMiss(current: 130, previousWeekMet: true, recentWeeks: [150, 20]), "Nor early on, with little to go by.")
    }

    func testMissesNeverEaseAGoalBelowTheHealthyMinimum() {
        let idle = play(Array(repeating: 10, count: 20), start: 134)
        XCTAssertEqual(idle.goals.last, WeekProgression.healthyMinimum)
        XCTAssertNil(WeekProgression.targetAfterMiss(current: 50, previousWeekMet: false, recentWeeks: [10, 10], floor: 75), "And never raise one that started lower.")
    }

    // MARK: Where it starts

    func testTheStartingGoalCountsRestDays() {
        for (days, points) in [(2, 60.0), (3, 40), (3, 60), (4, 40), (6, 30)] {
            let history = Array(repeating: points, count: days * 2) + Array(repeating: 0, count: 14 - days * 2)
            let real = Double(days) * points
            for level in [ActivityLevel.light, .moderate] {
                let goal = OnboardingCalibrator.suggestedWeeklyTarget(age: 35, activityLevel: level, healthDailyAverages: history, healthDataReliable: true)
                XCTAssertLessThanOrEqual(Double(goal), real * 1.05, "\(level), \(days) days of \(points)")
                XCTAssertGreaterThanOrEqual(Double(goal), real * 0.8)
            }
        }
    }

    func testNobodyFitStartsWithAFewMinutes() {
        for weekday in 4...10 {
            let day = Cal.date(2026, 1, weekday)
            let period = WeekPeriod.current(onboardingDate: day, now: day)
            let goal = ProgramStore.periodTarget(for: period, weeklyTarget: OnboardingCalibrator.startingTarget(age: 22, activityLevel: .light), week: 1)
            XCTAssertGreaterThanOrEqual(goal, 70, "January \(weekday)")
        }
    }

    // MARK: Walking

    func testAWalkThatRaisesHeartRateEarnsAPointAMinute() {
        let zones = HeartRateZones.compute(age: 35, gender: .woman, restingHeartRate: 62)
        XCTAssertEqual(zones.pointsPerMinute(for: 118), 1, accuracy: 0.001)
        XCTAssertEqual(zones.pointsPerMinute(for: 95), 1, accuracy: 0.001, "Heart rate up a bit on a walk.")
        XCTAssertEqual(zones.pointsPerMinute(for: 72), 0, accuracy: 0.001)
        let start = Cal.date(2026, 1, 5, hour: 9)
        func walk(bpm: Double, minutes: Int, every seconds: Double) -> Double {
            let count = Int(Double(minutes) * 60 / seconds)
            let readings = (0...count).map { k in
                let at = start.addingTimeInterval(Double(k) * seconds)
                return HeartRateReading(bpm: bpm, start: at, end: k == count ? at : at.addingTimeInterval(seconds))
            }
            return HeartRateScoring.score(readings, zones: zones).points
        }
        XCTAssertEqual(walk(bpm: 105, minutes: 10, every: 5), 10, accuracy: 0.1, "Ten minutes on the treadmill.")
        XCTAssertGreaterThanOrEqual(walk(bpm: 105, minutes: 10, every: 5), HarborAnimal.pointsToStay)
        XCTAssertGreaterThanOrEqual(walk(bpm: 105, minutes: 10, every: 5), ShipwreckCamp.thresholds[.campfire] ?? 3)
        XCTAssertEqual(walk(bpm: 118, minutes: 60, every: 5), 60, accuracy: 0.1, "An hour's walk in a workout.")
        XCTAssertEqual(walk(bpm: 118, minutes: 60, every: 300), 12, accuracy: 0.1, "Background checks five minutes apart count for a minute each, not the gap.")
        let lone = HeartRateReading(bpm: 118, start: start, end: start.addingTimeInterval(5 * 60))
        XCTAssertEqual(HeartRateScoring.score([lone], zones: zones).points, 1, accuracy: 0.01, "One reading still vouches for a minute.")
    }

    func testALessAthleticWalkStillShowsProgress() {
        // Resting heart rate high, reserve small: a walk lifts the rate only into the 90s and 100s.
        let zones = HeartRateZones.compute(age: 60, gender: .woman, restingHeartRate: 80)
        XCTAssertEqual(zones.pointsPerMinute(for: 100), 1, accuracy: 0.001)
        XCTAssertEqual(zones.pointsPerMinute(for: 88), 0, accuracy: 0.001)
        let start = Cal.date(2026, 1, 5, hour: 9)
        let readings = (0...120).map { k -> HeartRateReading in
            let at = start.addingTimeInterval(Double(k) * 5)
            return HeartRateReading(bpm: 100, start: at, end: at.addingTimeInterval(5))
        }
        let points = HeartRateScoring.score(readings, zones: zones).points
        XCTAssertEqual(points, 10, accuracy: 0.1)
        XCTAssertGreaterThanOrEqual(points, HarborAnimal.pointsToStay)
    }

    func testTheRateNeverDropsAsEffortRises() {
        for resting in [nil, 45.0, 62, 85, 105] {
            let zones = HeartRateZones.compute(age: 60, gender: .woman, restingHeartRate: resting)
            var last = 0.0
            for bpm in stride(from: 40.0, to: zones.ceilingBpm - 8, by: 0.5) {
                let rate = zones.pointsPerMinute(for: bpm)
                XCTAssertGreaterThanOrEqual(rate, last - 1e-9, "\(bpm) with resting \(resting ?? 0)")
                last = rate
            }
        }
    }

    // MARK: Checkpoints

    func testCheckpointsLeadUpToTheGoalAndTheStretchGoalFollows() {
        XCTAssertEqual([0.0, 33, 34, 67, 101, 134].map { GoalMarks.checkpointsPassed(points: $0, target: 134) }, [0, 0, 1, 2, 3, 3])
        XCTAssertEqual(GoalMarks.checkpointsPassed(points: 50, target: 0), 0)
        XCTAssertEqual(GoalMarks.next(points: 134, target: 134), 201)
        let state = HarborState.compute(closedWeeks: [], currentWeekPoints: 60, currentWeekMet: false, shipwreck: true, currentWeekTarget: 134)
        XCTAssertTrue(state.milestones(weekPoints: 60, target: 134).contains { $0.name == "Halfway to your goal" && $0.at == 67 })
    }

    /// Her week: Saturday's old goal of 12, then a real one, and steady training from there.
    func testAnOldTwelvePointStartTurnsIntoARealGoalThatFits() async {
        let world = World(start: Cal.date(2026, 12, 26, hour: 15), onboard: false)
        defer { world.tearDown() }
        world.store.completeOnboarding(age: 22, gender: .woman, activity: .light, weeklyTarget: 76)
        world.defaults.removeObject(forKey: "goalRules")
        world.relaunch()
        await world.openApp()
        XCTAssertEqual(world.store.periodTarget, 12)
        await world.playDay(.tempo(60))
        for day in 0..<42 { await world.playDay([1, 3, 5].contains(day % 7) ? .tempo(35) : nil) }
        await world.openApp()
        let goals = world.store.closedWeeks.map(\.target)
        print("FAIRGOAL her weeks: \(goals), now \(world.store.weeklyTarget)")
        XCTAssertGreaterThanOrEqual(goals[1], 130)
        XCTAssertTrue(world.store.closedWeeks.allSatisfy(\.met))
        XCTAssertLessThanOrEqual(world.store.weeklyTarget, 189, "90% of the 210 she does.")
    }
}
