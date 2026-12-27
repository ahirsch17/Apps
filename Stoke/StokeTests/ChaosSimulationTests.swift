import XCTest
@testable import Stoke

/// The "months of testing in seconds" tests.
///
/// For each random seed, the same sequence of workouts is lived twice:
/// - a perfect user who opens the app every single day and nothing ever goes wrong, and
/// - a chaotic user who skips days and whole weeks, force-quits the app, locks the phone, and hits Health
///   errors and permission failures while opening the app.
///
/// Once the chaos stops and the app is opened, both must end up with *identical* history, streaks, goals,
/// badges, and harbor. If missing days or hiccups can ever change what a user earned, this fails and prints the
/// seed so the exact run can be replayed.
@MainActor
final class ChaosSimulationTests: XCTestCase {

    private struct Plan {
        var sessions: [Session?]
    }

    private func makePlan(seed: UInt64, days: Int) -> Plan {
        var rng = SeededRNG(seed: seed &* 31 &+ 7)
        let sessions: [Session?] = (0..<days).map { _ in
            guard Double.random(in: 0..<1, using: &rng) < 0.45 else { return nil }
            let minutes = Int.random(in: 15...70, using: &rng)
            switch Int.random(in: 0..<3, using: &rng) {
            case 0: return .easy(minutes)
            case 1: return .tempo(minutes)
            default: return .brisk(minutes)
            }
        }
        return Plan(sessions: sessions)
    }

    private func perfectRun(plan: Plan, start: Date, weeklyTarget: Int, shipwreck: Bool = false) async -> World {
        let world = World(start: start, weeklyTarget: weeklyTarget)
        if shipwreck { world.store.chooseFounder(.builder, freshStart: true) }
        for session in plan.sessions { await world.playDay(session) }
        world.moveClock(to: Cal.at(hour: 20, on: world.clock.now))
        await world.openApp()
        return world
    }

    private enum Hiccup: CaseIterable {
        case none, none2, none3, locked, healthError, permissionError
    }

    private func chaoticRun(plan: Plan, start: Date, weeklyTarget: Int, seed: UInt64, hiccups: [Hiccup], shipwreck: Bool = false) async -> World {
        var rng = SeededRNG(seed: seed &* 97 &+ 13)
        let world = World(start: start, weeklyTarget: weeklyTarget)
        if shipwreck { world.store.chooseFounder(.builder, freshStart: true) }

        var awayUntilDay = -1
        for (index, session) in plan.sessions.enumerated() {
            let day = Cal.cal.startOfDay(for: world.clock.now)
            if let session {
                world.health.addWorkout(start: Cal.at(hour: 7, on: day), minutes: session.minutes, bpm: session.bpm)
            }
            let background = Cal.at(hour: 6, on: day)
            world.health.readings.append(HeartRateReading(bpm: 62, start: background, end: background))

            // Sometimes the user disappears for up to three weeks.
            if index > awayUntilDay, Double.random(in: 0..<1, using: &rng) < 0.03 {
                awayUntilDay = index + Int.random(in: 3...21, using: &rng)
            }
            let opens = index > awayUntilDay && Double.random(in: 0..<1, using: &rng) < 0.5

            if opens {
                world.moveClock(to: Cal.at(hour: Int.random(in: 8...22, using: &rng), on: day))
                if Double.random(in: 0..<1, using: &rng) < 0.2 { world.relaunch() }

                switch hiccups.randomElement(using: &rng)! {
                case .locked: world.phoneUnlocked = false
                case .healthError: world.health.readError = FakeHealth.Boom()
                case .permissionError: world.health.authError = FakeHealth.Boom()
                default: break
                }
                await world.openApp()
                world.phoneUnlocked = true
                world.health.readError = nil
                world.health.authError = nil
            }
            world.moveClock(to: Cal.at(hour: 7, on: Cal.addDays(1, to: day)))
        }

        // Chaos over: relaunch once and open normally, the same moment the perfect user does.
        world.relaunch()
        world.moveClock(to: Cal.at(hour: 20, on: world.clock.now))
        await world.openApp()
        return world
    }

    private func assertSameOutcome(seed: UInt64, days: Int, start: Date, weeklyTarget: Int, hiccups: [Hiccup] = Hiccup.allCases, shipwreck: Bool = false) async {
        let plan = makePlan(seed: seed, days: days)
        let perfect = await perfectRun(plan: plan, start: start, weeklyTarget: weeklyTarget, shipwreck: shipwreck)
        let chaotic = await chaoticRun(plan: plan, start: start, weeklyTarget: weeklyTarget, seed: seed, hiccups: hiccups, shipwreck: shipwreck)
        defer { perfect.tearDown(); chaotic.tearDown() }

        let a = perfect.snapshot()
        let b = chaotic.snapshot()
        if b.weeks != a.weeks {
            let firstDiff = zip(a.weeks, b.weeks).enumerated().first { $0.element.0 != $0.element.1 }
            if let (i, pair) = firstDiff.map({ ($0.offset, $0.element) }) {
                XCTFail("Seed \(seed): first differing week is #\(i + 1).\n  perfect: \(pair.0)\n  chaotic: \(pair.1)")
            } else {
                XCTFail("Seed \(seed): perfect has \(a.weeks.count) weeks, chaotic has \(b.weeks.count).")
            }
        }
        XCTAssertEqual(b.weekNumber, a.weekNumber, "Week number differs. Seed \(seed).")
        XCTAssertEqual(b.weeklyTarget, a.weeklyTarget, "Goal differs. Seed \(seed).")
        XCTAssertEqual(b.streak, a.streak, "Streak differs. Seed \(seed).")
        XCTAssertEqual(b.bestStreak, a.bestStreak, "Best streak differs. Seed \(seed).")
        XCTAssertEqual(b.badgesEarned, a.badgesEarned, "Badges differ. Seed \(seed).")
        XCTAssertEqual(b.badgeTiles, a.badgeTiles, "Badge progress differs. Seed \(seed).")
        XCTAssertEqual(b.landmarks, a.landmarks, "Harbor landmarks differ. Seed \(seed).")
        XCTAssertEqual(b.planks, a.planks, "Harbor planks differ. Seed \(seed).")
        XCTAssertEqual(b.projects, a.projects, "Harbor builds differ. Seed \(seed).")
        XCTAssertEqual(b.sharks, a.sharks, "Sharks differ. Seed \(seed).")
        XCTAssertEqual(b.fish, a.fish, "Fish differ. Seed \(seed).")
        XCTAssertEqual(b.chests, a.chests, "Chests differ. Seed \(seed).")
        XCTAssertEqual(b.collection, a.collection, "Chest contents differ. Seed \(seed).")
        XCTAssertEqual(b.branchBuilds, a.branchBuilds, "Side-quest builds differ. Seed \(seed).")
        XCTAssertEqual(chaotic.store.weekPoints, perfect.store.weekPoints, accuracy: 0.01, "This week's points differ. Seed \(seed).")
        XCTAssertEqual(chaotic.store.shipwreckStart, shipwreck, "Shipwreck start flag. Seed \(seed).")
        XCTAssertEqual(chaotic.store.harbor.camp, perfect.store.harbor.camp, "Shipwreck camp differs. Seed \(seed).")
        XCTAssertEqual(chaotic.store.harbor.defenses, perfect.store.harbor.defenses, "Defenses differ. Seed \(seed).")

        // Whatever happened, the books must balance.
        XCTAssertEqual(Set(b.weeks.map(\.endDay)).count, b.weeks.count, "A week was archived twice. Seed \(seed).")
        XCTAssertTrue((WeekProgression.minimumTarget...WeekProgression.maximumTarget).contains(b.weeklyTarget))
        XCTAssertLessThanOrEqual(b.streak, b.bestStreak)
        XCTAssertEqual(chaotic.recaps().count, chaotic.history().count, "Every archived week has exactly one recap. Seed \(seed).")
    }

    // Isolating each kind of trouble, so a failure points straight at its cause.
    func testOnlySkippingDaysAndForceQuits() async {
        for seed in 1...6 { await assertSameOutcome(seed: UInt64(seed), days: 20 * 7, start: Cal.date(2026, 1, 7), weeklyTarget: 100, hiccups: [.none]) }
    }
    func testOnlyLockedPhone() async {
        for seed in 1...6 { await assertSameOutcome(seed: UInt64(seed), days: 20 * 7, start: Cal.date(2026, 1, 7), weeklyTarget: 100, hiccups: [.none, .locked]) }
    }
    func testOnlyHealthErrors() async {
        for seed in 1...6 { await assertSameOutcome(seed: UInt64(seed), days: 20 * 7, start: Cal.date(2026, 1, 7), weeklyTarget: 100, hiccups: [.none, .healthError]) }
    }
    func testOnlyPermissionPromptErrors() async {
        for seed in 1...6 { await assertSameOutcome(seed: UInt64(seed), days: 20 * 7, start: Cal.date(2026, 1, 7), weeklyTarget: 100, hiccups: [.none, .permissionError]) }
    }

    /// A fresh start from the wreck: the camp week, then the harbor with sharks and defenses, through every hiccup.
    func testShipwreckStartConvergesAcrossSeeds() async {
        for seed in 500...507 {
            await assertSameOutcome(seed: UInt64(seed), days: 16 * 7, start: Cal.date(2026, 1, 7 + seed % 4), weeklyTarget: 90, shipwreck: true)
        }
    }

    func testSixMonthsOfLifeAcrossManySeeds() async {
        for seed in 1...12 {
            await assertSameOutcome(seed: UInt64(seed), days: 26 * 7, start: Cal.date(2026, 1, 7), weeklyTarget: 100)
        }
    }

    func testAcrossDaylightSavingAndYearEnd() async {
        for seed in 100...104 {
            await assertSameOutcome(seed: UInt64(seed), days: 20 * 7, start: Cal.date(2025, 11, 2), weeklyTarget: 80)
        }
        for seed in 200...203 {
            await assertSameOutcome(seed: UInt64(seed), days: 16 * 7, start: Cal.date(2026, 2, 25), weeklyTarget: 120)
        }
    }

    func testEveryInstallWeekdayBehaves() async {
        for day in 4...10 { // Sun through Sat
            await assertSameOutcome(seed: UInt64(300 + day), days: 10 * 7, start: Cal.date(2026, 1, day), weeklyTarget: 90)
        }
    }

    func testHighAndLowGoals() async {
        await assertSameOutcome(seed: 401, days: 24 * 7, start: Cal.date(2026, 1, 7), weeklyTarget: 30)
        await assertSameOutcome(seed: 402, days: 24 * 7, start: Cal.date(2026, 1, 7), weeklyTarget: 205)
    }

    /// Two full years: the goal climbs to its ceiling, the harbor keeps growing, and badges cycle.
    /// Perfect and chaotic users must still agree on every number at the end.
    func testTwoYearsEndToEnd() async {
        await assertSameOutcome(seed: 777, days: 104 * 7, start: Cal.date(2026, 1, 7), weeklyTarget: 100)
    }

    /// A user who does a little every day for two years: the whole progression ladder, checked step by step.
    func testTheWholeLadderOverTwoYears() async {
        let world = World(start: Cal.date(2026, 1, 4), weeklyTarget: 60) // a Sunday: every week is a full 7 days
        defer { world.tearDown() }

        var previousTarget = world.store.weeklyTarget
        var previousWeeks = 0
        var previousBadges = 0
        var previousPlanks = 0
        var previousLandmarks = 0
        for week in 0..<104 {
            // 3 tempo days a week = 3 x 55 min x 2 pt = 330 pts: above every goal up to the 320 ceiling.
            for day in 0..<7 { await world.playDay([1, 3, 5].contains(day) ? .tempo(55) : nil) }

            let snap = world.snapshot()
            XCTAssertGreaterThanOrEqual(snap.weeks.count, previousWeeks, "History only ever grows (week \(week)).")
            XCTAssertGreaterThanOrEqual(snap.weeklyTarget, previousTarget, "Goal never drops while every week is met.")
            XCTAssertLessThanOrEqual(snap.weeklyTarget, WeekProgression.maximumTarget)
            XCTAssertGreaterThanOrEqual(snap.badgesEarned, previousBadges)
            XCTAssertGreaterThan(snap.planks, previousPlanks, "Every active week lays planks (week \(week)).")
            XCTAssertGreaterThanOrEqual(snap.landmarks, previousLandmarks, "Landmarks are never lost (week \(week)).")
            XCTAssertEqual(snap.sharks, 0, "No missed weeks, no sharks (week \(week)).")
            previousPlanks = snap.planks
            previousLandmarks = snap.landmarks
            previousTarget = snap.weeklyTarget
            previousWeeks = snap.weeks.count
            previousBadges = snap.badgesEarned
        }

        let end = world.snapshot()
        XCTAssertEqual(end.weeklyTarget, WeekProgression.maximumTarget, "The goal climbs to its ceiling and stays there.")
        XCTAssertTrue(end.weeks.dropFirst().allSatisfy(\.met))
        XCTAssertEqual(end.streak, end.weeks.count)
        XCTAssertGreaterThanOrEqual(end.badgesEarned, 5)
        // The last day ended Saturday night: it's Sunday morning and week 104 waits for the next refresh to close it.
        XCTAssertEqual(end.weeks.count, 103)
        XCTAssertFalse(world.store.goalMetThisWeek, "A new week has started.")
        XCTAssertEqual(end.landmarks, end.weeks.filter(\.met).count, "Week 104's landmark comes when it closes.")
        XCTAssertEqual(world.store.harbor.planksFromEffort, end.weeks.reduce(0) { $0 + $1.points } + Int(world.store.weekPoints.rounded()), accuracy: end.weeks.count + 1)
        XCTAssertEqual(end.planks, world.store.harbor.planksFromEffort + world.store.harbor.duplicatePlanks + world.store.harbor.economy.tradePlanks)
        XCTAssertGreaterThan(world.store.harbor.chests.count, 103, "Two years of goal weeks earn a chest every week, plus zone chests.")
        // Nothing in the world is left half-saved after all of that.
        world.relaunch()
        XCTAssertEqual(world.snapshot(), end)

        await world.openApp()
        let closed = world.snapshot()
        XCTAssertEqual(closed.weeks.count, 104)
        XCTAssertEqual(closed.landmarks, closed.weeks.filter(\.met).count)
        XCTAssertEqual(Array(closed.chests.prefix(end.chests.count)), end.chests, "Closing the week keeps every chest's id.")
        XCTAssertEqual(closed.chests.count, end.chests.count, "Week 104's goal chest was already there while it waited.")
    }
}
