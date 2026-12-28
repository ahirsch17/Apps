import simd
import XCTest
@testable import Stoke

/// One long workout has to keep changing the island from start to finish, whatever day someone signed up.
@MainActor
final class KeepBuildingTests: XCTestCase {
    private let saturday = Cal.date(2026, 12, 26, hour: 15)

    // MARK: The jog that built nothing

    /// Dec 26, 2026: signed up on a Saturday, got a one-day week with a goal of 12, and jogged for an hour.
    /// Everything stopped after ten minutes.
    private func oldInstall() async -> World {
        let world = World(start: saturday, onboard: false)
        world.store.completeOnboarding(age: 22, gender: .woman, activity: .light, weeklyTarget: 76)
        world.store.chooseFounder(.fisher, freshStart: true)
        world.defaults.removeObject(forKey: "goalRules")
        world.relaunch()
        await world.openApp()
        return world
    }

    func testAnInstallFromBeforeTheFixGetsItsWholeJogBuilt() async {
        let world = await oldInstall()
        defer { world.tearDown() }
        XCTAssertEqual(world.store.periodTarget, 12, "The goal it was shown stays, so nothing already won is taken back.")

        world.health.addWorkout(start: world.clock.now, minutes: 60, bpm: Effort.tempo)
        world.clock.now += 3600
        await world.openApp()
        let points = world.store.weekPoints
        XCTAssertGreaterThan(points, 110)
        let today = world.store.harbor
        XCTAssertTrue(world.store.goalMetThisWeek)
        XCTAssertFalse(today.isCampStage)
        XCTAssertEqual(today.planksFromEffort, Int(points) - 12)
        XCTAssertGreaterThanOrEqual(today.completedProjects.count, 4)

        // Sunday: first the week waits to close, then it closes. Nothing shown on Saturday may shrink either way.
        world.clock.now = Cal.date(2026, 12, 27, hour: 9)
        let waiting = world.store.harbor
        XCTAssertGreaterThanOrEqual(waiting.planksLaid, today.planksLaid)
        XCTAssertGreaterThanOrEqual(waiting.chests.count, today.chests.count)
        await world.openApp()
        let sunday = world.store.harbor
        XCTAssertEqual(world.store.closedWeeks.count, 1)
        XCTAssertGreaterThanOrEqual(sunday.planksLaid, today.planksLaid)
        XCTAssertGreaterThanOrEqual(sunday.completedProjects.count, today.completedProjects.count)
        XCTAssertGreaterThanOrEqual(Set(sunday.chests.map(\.id)).count, today.chests.count)
        XCTAssertEqual(sunday.landmarks.map(\.kind), [.raft])
        XCTAssertGreaterThanOrEqual(world.store.weeklyTarget, 130, "The next goal is a real week.")
    }

    // MARK: Short first weeks

    func testASaturdaySignUpGetsARealGoal() {
        let period = WeekPeriod.current(onboardingDate: saturday, now: saturday)
        XCTAssertEqual(period.dayCount, 1)
        XCTAssertEqual(ProgramStore.periodTarget(for: period, weeklyTarget: 134, week: 1), 70)
        for level in ActivityLevel.allCases {
            let full = OnboardingCalibrator.startingTarget(age: 30, activityLevel: level)
            let goal = ProgramStore.periodTarget(for: period, weeklyTarget: full, week: 1)
            XCTAssertGreaterThanOrEqual(goal, 25, "\(level)")
            XCTAssertLessThanOrEqual(goal, 110, "\(level): one session can still do it.")
        }
    }

    // MARK: Never a dead stretch

    func testAnHourAtTempoChangesTheIslandEveryFewMinutesFromAnyStartingPoint() {
        // A brand-new player, someone a month in, and someone a year in.
        for history in [0, 4, 52] {
            let weeks = (0..<history).map { HarborWeek(points: 150, met: true, key: 20260000 + $0, target: 130) }
            func island(_ points: Double) -> HarborState {
                HarborState.compute(closedWeeks: weeks, currentWeekPoints: points, currentWeekMet: points >= 130, currentWeekKey: 20270101,
                                    founder: .fisher, playerID: "p", shipwreck: true, currentWeekTarget: 130)
            }
            var last = island(0), changedAt = 0, longest = 0, changes = 0
            for minute in 1...60 {
                let now = island(Double(minute * 2))
                if Self.sight(now) != Self.sight(last) {
                    longest = max(longest, minute - changedAt)
                    changedAt = minute
                    changes += 1
                }
                last = now
            }
            XCTAssertLessThanOrEqual(longest, 8, "After \(history) weeks")
            XCTAssertGreaterThanOrEqual(changes, 8, "After \(history) weeks")
        }
    }

    /// What can be seen standing: finished things only, not a half-built wall.
    private static func sight(_ state: HarborState) -> [String] {
        HarborLayout.make(state).placements.compactMap {
            switch $0.item {
            case .scaffold, .raftFrame, .crate, .ruin, .ruinedLandmark, .plot: nil
            default: "\($0.id) \($0.item)"
            }
        } + ["boats \(state.boats)"]
    }

    func testEveryPointCountsTowardSomethingThroughTheWholeFirstWeek() {
        for target in [12.0, 30, 70, 140] {
            var last = -1.0
            for points in stride(from: 0.0, through: 300, by: 1) {
                let state = HarborState.compute(closedWeeks: [], currentWeekPoints: points, currentWeekMet: points >= target, shipwreck: true, currentWeekTarget: target)
                let progress = min(points, state.camp?.cost ?? 0) + Double(state.planksFromEffort)
                XCTAssertEqual(progress, points, "Goal \(target)")
                XCTAssertGreaterThan(progress, last)
                last = progress
            }
        }
    }

    // MARK: Small things

    func testKeepsakesHaveRoomAndNeverMoveOrShrink() {
        XCTAssertEqual(HarborKeepsakes.mainSpots.count, HarborKeepsakes.mainSpotCount)
        for (i, a) in HarborKeepsakes.mainSpots.enumerated() {
            XCTAssertGreaterThan(HarborLayout.groundHeight(x: a.x, z: a.y), 0.05)
            for b in HarborKeepsakes.mainSpots.dropFirst(i + 1) { XCTAssertGreaterThan(simd_distance(a, b), 0.3) }
            for slot in HarborLayout.landSlots { XCTAssertGreaterThan(simd_distance(a, slot), 0.4) }
        }
        var before: [Int: HarborKeepsakes.Placed] = [:]
        for points in stride(from: 0.0, through: 2500, by: 15) {
            let now = Dictionary(uniqueKeysWithValues: HarborKeepsakes.placed(points: points, stage: Int(points / 400)).map { ($0.index, $0) })
            for (index, old) in before {
                XCTAssertEqual(now[index]?.spot, old.spot)
                XCTAssertEqual(now[index]?.kind, old.kind)
                XCTAssertGreaterThanOrEqual(now[index]?.level ?? 0, old.level)
                XCTAssertGreaterThanOrEqual(now[index]?.look ?? 0, old.look)
            }
            before = now
        }
        XCTAssertGreaterThan(before.count, HarborKeepsakes.mainSpotCount, "They spread onto new land.")
    }

    /// Years in, with every spot full, the next one still has a name and still changes something.
    func testSmallThingsNeverRunOut() {
        for stage in [0, 2, 6] {
            for n in stride(from: 0, through: 1200, by: 1) {
                XCTAssertNotNil(HarborKeepsakes.name(n, stage: stage), "\(n) at stage \(stage)")
                let each = HarborKeepsakes.pointsEach
                XCTAssertNotEqual(HarborKeepsakes.placed(points: Double(n) * each, stage: stage), HarborKeepsakes.placed(points: Double(n + 1) * each, stage: stage), "\(n) at stage \(stage)")
            }
        }
    }

    // MARK: Past the goal

    func testMarksPastTheGoalEachBringAChest() {
        XCTAssertEqual(GoalMarks.next(points: 10, target: 100), 100)
        XCTAssertEqual(GoalMarks.next(points: 100, target: 100), 150)
        XCTAssertEqual(GoalMarks.next(points: 260, target: 100), 300)
        XCTAssertNil(GoalMarks.next(points: 5000, target: 100))
        func chests(_ points: Double) -> Int {
            HarborState.compute(closedWeeks: [], currentWeekPoints: points, currentWeekMet: points >= 100, currentWeekKey: 20270102, playerID: "p", currentWeekTarget: 100)
                .chests.filter { $0.kind == .extraMile }.count
        }
        XCTAssertEqual([99, 100, 149, 150, 200].map(chests), [0, 0, 0, 1, 2])
    }

    func testChangingTheGoalAfterMeetingItTakesNothingBack() async {
        let world = World(start: Cal.date(2027, 1, 4), weeklyTarget: 60)
        defer { world.tearDown() }
        world.store.chooseFounder(.fisher, freshStart: true)
        await world.openApp()
        world.health.addWorkout(start: world.clock.now, minutes: 60, bpm: Effort.tempo)
        world.clock.now += 3600
        await world.openApp()
        let before = world.store.harbor
        XCTAssertTrue(world.store.goalMetThisWeek)
        world.store.updateWeeklyTarget(200)
        XCTAssertEqual(world.store.harbor, before)
        world.relaunch()
        await world.openApp()
        XCTAssertEqual(world.store.harbor, before)
        world.clock.now = Cal.date(2027, 1, 10, hour: 9)
        await world.openApp()
        XCTAssertEqual(world.store.closedWeeks.map(\.met), [true])
        XCTAssertGreaterThanOrEqual(world.store.periodTarget, 200, "The new goal starts the next week.")
        XCTAssertGreaterThanOrEqual(world.store.harbor.chests.count, before.chests.count)
    }

    // MARK: What's next

    func testComingUpMatchesWhatActuallyHappens() {
        for start in [0.0, 20, 47, 90] {
            func island(_ points: Double) -> HarborState {
                HarborState.compute(closedWeeks: [], currentWeekPoints: points, currentWeekMet: points >= 100, founder: .fisher, playerID: "p", shipwreck: true, currentWeekTarget: 100)
            }
            for milestone in island(start).milestones(weekPoints: start, target: 100) where milestone.name != "Bonus chest" && !GoalMarks.checkpoints.contains(where: { $0.name == milestone.name }) {
                let before = Self.names(island(milestone.at - 0.5)), after = Self.names(island(milestone.at + 0.01))
                XCTAssertTrue(after.count > before.count || after.contains(milestone.name), "\(milestone.name) at \(milestone.at)")
                XCTAssertTrue(after.contains(milestone.name), "\(milestone.name) at \(milestone.at) from \(start)")
            }
        }
    }

    private static func names(_ state: HarborState) -> [String] {
        var names = state.completedProjects.map(\.name) + state.defenses.built.map(\.name) + state.landmarks.map(\.name)
        names += HarborFortress.levels.prefix(state.fortress.level).map { "Fortress: \($0.name.lowercased())" }
        if let camp = state.camp { names += camp.built.map(camp.name) }
        return names + (0..<HarborKeepsakes.earned(points: state.defenses.points)).compactMap { HarborKeepsakes.name($0, stage: HarborLayout.landStage(of: state)) }
    }

    func testTheRecapListsEverythingTheWorkoutBuilt() async {
        let world = World(start: Cal.date(2027, 1, 4), weeklyTarget: 134)
        defer { world.tearDown() }
        world.store.chooseFounder(.fisher, freshStart: true)
        await world.openApp()
        world.health.addWorkout(start: world.clock.now, minutes: 60, bpm: Effort.tempo)
        world.clock.now += 3600
        await world.openApp()
        _ = world.store.harbor
        let haul = world.store.haul(fromSession: world.store.weekPoints, activity: world.store.currentWeekActivity)
        XCTAssertTrue(haul.built.contains("Campfire"))
        XCTAssertTrue(haul.built.contains("Fishing pier"))
        XCTAssertGreaterThanOrEqual(haul.built.count, 8)
        XCTAssertGreaterThanOrEqual(haul.keepsakes.count, 5)
        XCTAssertGreaterThanOrEqual(haul.chests, 2)
    }

    func testAWatchProfileFromAnOlderPhoneStillReads() throws {
        let old = #"{"age":22,"gender":"woman","weekPoints":5,"weekTarget":70,"weekEnds":0}"#
        XCTAssertNil(try JSONDecoder().decode(WatchProfile.self, from: Data(old.utf8)).milestones)
    }
}
