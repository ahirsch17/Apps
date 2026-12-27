import XCTest
@testable import Stoke

/// Garmin, Whoop and Hume only reach Apple Health once their own app is opened, sometimes after the week has closed.
/// A late workout has to count exactly as if it had been on time, and nothing already on screen may be taken back.
@MainActor
final class LateSyncTests: XCTestCase {

    /// Everything a workout leaves in Health, held until the band's app syncs.
    private struct Parcel {
        var arrives: Date
        var readings: [HeartRateReading]
        var workout: StrengthSession
    }

    private func garminRun(on day: Date, minutes: Int, arrives: Date, hard: Bool = true) -> Parcel {
        let start = Cal.at(hour: 7, on: day), end = start.addingTimeInterval(Double(minutes) * 60)
        return Parcel(arrives: arrives, readings: [HeartRateReading(bpm: hard ? 95 : 85, start: start, end: start),
                                                  HeartRateReading(bpm: hard ? 155 : 125, start: start.addingTimeInterval(60), end: start.addingTimeInterval(60))],
                      workout: StrengthSession(start: start, end: end))
    }

    private func deliver(_ parcels: inout [Parcel], to world: World) {
        for parcel in parcels where parcel.arrives <= world.clock.now {
            world.health.readings += parcel.readings
            world.health.cardioWorkouts.append(parcel.workout)
        }
        parcels.removeAll { $0.arrives <= world.clock.now }
    }

    private func background(_ world: World) {
        let t = Cal.at(hour: 6, on: world.clock.now)
        world.health.readings.append(HeartRateReading(bpm: 60, start: t, end: t))
    }

    /// Lives `days`, opening the app each evening.
    private func live(_ world: World, days: Int, parcels: inout [Parcel], quiet: Bool = false) async {
        for _ in 0..<days {
            if !quiet { background(world) }
            world.clock.now = Cal.at(hour: 20, on: world.clock.now)
            deliver(&parcels, to: world)
            await world.openApp()
            world.clock.now = Cal.at(hour: 7, on: Cal.addDays(1, to: world.clock.now))
        }
    }

    private let sunday = Cal.date(2026, 1, 4)

    /// Two worlds, same runs in week 2: one synced the same day, the other `late` days after the week ended.
    private func pair(late: Int, minutes: Int = 40) async -> (onTime: World, late: World) {
        var worlds: [World] = []
        for delay in [0, late] {
            let world = World(start: sunday, weeklyTarget: 100)
            var parcels = [1, 3].map { garminRun(on: Cal.addDays($0, to: sunday), minutes: 40, arrives: sunday) }
            for offset in [8, 10, 12] {
                let day = Cal.addDays(offset, to: sunday)
                parcels.append(garminRun(on: day, minutes: minutes, arrives: delay == 0 ? day : Cal.addDays(13 + late, to: sunday)))
            }
            await live(world, days: 14 + max(late, 1), parcels: &parcels)
            worlds.append(world)
        }
        return (worlds[0], worlds[1])
    }

    func testAWeekSyncedLateEndsUpTheSameAsOnTime() async {
        for late in [1, 2, 5] {
            let (onTime, lateWorld) = await pair(late: late)
            defer { onTime.tearDown(); lateWorld.tearDown() }
            let a = onTime.snapshot(), b = lateWorld.snapshot()
            XCTAssertEqual(b.weeks, a.weeks, "\(late) days late")
            XCTAssertTrue(b.weeks[1].met)
            XCTAssertEqual(b.streak, a.streak)
            XCTAssertEqual(b.weekNumber, a.weekNumber)
            XCTAssertEqual(b.weeklyTarget, a.weeklyTarget)
            XCTAssertEqual(b.landmarks, a.landmarks)
            XCTAssertEqual(b.badgeTiles, a.badgeTiles)
            XCTAssertEqual(b.planks, a.planks)
            XCTAssertEqual(b.chests, a.chests)
            XCTAssertEqual(lateWorld.recaps().map(\.summary), onTime.recaps().map(\.summary))
        }
    }

    func testTheGoalOnScreenDoesntMoveWhenLateRunsArrive() async {
        let world = World(start: sunday, weeklyTarget: 100)
        defer { world.tearDown() }
        var parcels = [8, 10, 12].map { garminRun(on: Cal.addDays($0, to: sunday), minutes: 90, arrives: Cal.addDays(16, to: sunday)) }
        parcels += [1, 3].map { garminRun(on: Cal.addDays($0, to: sunday), minutes: 45, arrives: sunday) }
        await live(world, days: 15, parcels: &parcels)
        let shown = world.store.periodTarget
        XCTAssertFalse(world.history()[1].metTarget)
        await live(world, days: 3, parcels: &parcels)
        XCTAssertTrue(world.history()[1].metTarget)
        XCTAssertEqual(world.store.periodTarget, shown, "This week keeps the goal it was shown.")
        XCTAssertGreaterThan(world.store.weeklyTarget, shown, "Next week's is the one they earned.")
        world.relaunch()
        XCTAssertEqual(world.store.periodTarget, shown)
    }

    func testAWeekWithNothingAtAllThatTurnsOutToBeAFullOne() async {
        let world = World(start: sunday, weeklyTarget: 100)
        defer { world.tearDown() }
        var parcels = [1, 3].map { garminRun(on: Cal.addDays($0, to: sunday), minutes: 45, arrives: sunday) }
        await live(world, days: 7, parcels: &parcels)
        for offset in [8, 10, 12] { parcels.append(garminRun(on: Cal.addDays(offset, to: sunday), minutes: 45, arrives: Cal.addDays(20, to: sunday))) }
        await live(world, days: 13, parcels: &parcels, quiet: true)
        XCTAssertEqual(world.history().count, 1, "The silent week was set aside.")
        await live(world, days: 1, parcels: &parcels)
        XCTAssertEqual(world.history().map(\.metTarget), [true, true])
        XCTAssertEqual(world.store.consecutiveWeeksMet, 2)
        XCTAssertEqual(world.store.silentWeeksInARow, 0)
    }

    func testAGoalChangedByHandStaysPut() async {
        let world = World(start: sunday, weeklyTarget: 100)
        defer { world.tearDown() }
        var parcels = [8, 10, 12].map { garminRun(on: Cal.addDays($0, to: sunday), minutes: 90, arrives: Cal.addDays(16, to: sunday)) }
        parcels += [1, 3].map { garminRun(on: Cal.addDays($0, to: sunday), minutes: 45, arrives: sunday) }
        await live(world, days: 15, parcels: &parcels)
        world.store.updateWeeklyTarget(70)
        await live(world, days: 3, parcels: &parcels)
        XCTAssertTrue(world.history()[1].metTarget)
        XCTAssertEqual(world.store.weeklyTarget, 70)
        XCTAssertEqual(world.store.periodTarget, 70)
    }

    func testThreeWeeksLateIsHistoryAndChangesNothing() async {
        let world = World(start: sunday, weeklyTarget: 100)
        defer { world.tearDown() }
        var parcels = [garminRun(on: Cal.addDays(8, to: sunday), minutes: 110, arrives: Cal.addDays(13 + 21, to: sunday))]
        await live(world, days: 13 + 21, parcels: &parcels)
        let before = world.snapshot().weeks
        await live(world, days: 2, parcels: &parcels)
        XCTAssertEqual(Array(world.snapshot().weeks.prefix(before.count)), before)
    }

    func testHealthFailingOrLockedWhileLateRunsArriveLeavesEverythingAsItWas() async {
        let world = World(start: sunday, weeklyTarget: 100)
        defer { world.tearDown() }
        var parcels = [8, 10, 12].map { garminRun(on: Cal.addDays($0, to: sunday), minutes: 45, arrives: Cal.addDays(15, to: sunday)) }
        await live(world, days: 15, parcels: &parcels)
        let before = world.snapshot()
        world.clock.now = Cal.at(hour: 20, on: world.clock.now)
        deliver(&parcels, to: world)
        world.phoneUnlocked = false
        await world.openApp()
        XCTAssertEqual(world.snapshot().weeks, before.weeks)
        world.phoneUnlocked = true
        world.health.readError = FakeHealth.Boom()
        world.clock.now += 3600
        await world.openApp()
        XCTAssertEqual(world.snapshot().weeks, before.weeks)
        XCTAssertEqual(world.snapshot().streak, before.streak)
        // Then only some of the days can be read, and then all of them.
        world.health.readError = nil
        world.health.failReadsStartingBefore = Cal.addDays(9, to: Cal.cal.startOfDay(for: sunday))
        world.clock.now += 120
        await world.openApp()
        world.health.failReadsStartingBefore = nil
        world.clock.now += 120
        await world.openApp()
        XCTAssertTrue(world.history()[1].metTarget)
        XCTAssertEqual(world.history()[1].pointsEarned, 270, accuracy: 3, "All three runs.")
    }

    func testALockedRefreshDoesntHideThisWeeksLandmark() async {
        let world = World(start: sunday, weeklyTarget: 60)
        defer { world.tearDown() }
        var parcels = [0, 1, 7, 8].map { garminRun(on: Cal.addDays($0, to: sunday), minutes: 60, arrives: sunday) }
        await live(world, days: 10, parcels: &parcels)
        XCTAssertEqual(world.store.harbor.landmarks.count, 2)
        world.phoneUnlocked = false
        await world.openApp()
        XCTAssertEqual(world.store.harbor.landmarks.count, 2)
    }

    func testOpeningTheAppAgainAndAgainAfterwardsChangesNothing() async {
        let (onTime, late) = await pair(late: 2)
        defer { onTime.tearDown(); late.tearDown() }
        let settled = late.snapshot()
        for hour in 8...19 {
            late.clock.now = Cal.at(hour: hour, on: late.clock.now)
            if hour.isMultiple(of: 3) { late.relaunch() }
            await late.openApp()
            XCTAssertEqual(late.snapshot(), settled)
        }
    }

    // MARK: Killed partway

    /// Copies the disk before every setting the app writes, so each copy is a phone that died at that exact moment.
    private final class DyingDefaults: UserDefaults {
        nonisolated(unsafe) var beforeWrite: (() -> Void)?
        override func set(_ value: Any?, forKey key: String) { beforeWrite?(); super.set(value, forKey: key) }
        override func set(_ value: Int, forKey key: String) { beforeWrite?(); super.set(value, forKey: key) }
        override func set(_ value: Bool, forKey key: String) { beforeWrite?(); super.set(value, forKey: key) }
        override func set(_ value: Double, forKey key: String) { beforeWrite?(); super.set(value, forKey: key) }
        override func removeObject(forKey key: String) { beforeWrite?(); super.removeObject(forKey: key) }
    }

    func testKilledAtAnyMomentWhileCountingLateRunsEndsUpTheSame() async {
        var dying: DyingDefaults!
        let world = World(start: sunday, weeklyTarget: 100, makeDefaults: { dying = DyingDefaults(suiteName: $0)!; return dying })
        defer { world.tearDown() }
        // Three weeks in, both of the last two change: the first late week pulls the second along.
        var parcels = [1, 3].map { garminRun(on: Cal.addDays($0, to: sunday), minutes: 45, arrives: sunday) }
        parcels += [8, 10, 12, 15, 17].map { garminRun(on: Cal.addDays($0, to: sunday), minutes: 60, arrives: Cal.addDays(22, to: sunday)) }
        await live(world, days: 22, parcels: &parcels)
        let shownGoal = world.store.periodTarget
        world.clock.now = Cal.at(hour: 20, on: world.clock.now)
        deliver(&parcels, to: world)

        var copies: [World.DiskCopy] = []
        dying.beforeWrite = { MainActor.assumeIsolated { copies.append(world.copyDisk()) } }
        await world.openApp()
        dying.beforeWrite = nil
        let expected = world.snapshot()
        XCTAssertTrue(expected.weeks.allSatisfy(\.met))
        XCTAssertGreaterThan(copies.count, 40)

        for (index, copy) in copies.enumerated() {
            let survivor = World(killedAt: copy)
            await survivor.openApp()
            XCTAssertEqual(survivor.snapshot(), expected, "Killed before write \(index)")
            XCTAssertEqual(survivor.store.periodTarget, shownGoal, "Killed before write \(index)")
            survivor.clock.now += 3600
            await survivor.openApp()
            XCTAssertEqual(survivor.snapshot(), expected, "Killed before write \(index), opened twice")
            survivor.tearDown()
        }
    }

    // MARK: Months of it

    /// Months of runs, each synced up to twelve days late, with the app killed, the phone locked and Health failing now
    /// and then. No points are lost, syncing late never costs a week, and nothing shown is ever taken back.
    func testMonthsOfLateSyncsLoseNothing() async {
        for seed in 1...20 {
            var rng = SeededRNG(seed: UInt64(seed) &* 131)
            let first = Cal.addDays(seed % 7, to: sunday), days = 16 * 7
            var prompt: [Parcel] = [], tardy: [Parcel] = []
            for offset in 0..<days where Double.random(in: 0..<1, using: &rng) < 0.4 {
                let day = Cal.addDays(offset, to: first)
                let run = garminRun(on: day, minutes: Int.random(in: 20...80, using: &rng), arrives: day, hard: Bool.random(using: &rng))
                prompt.append(run)
                var late = run
                late.arrives = Cal.addDays(Int.random(in: 0...12, using: &rng), to: day)
                tardy.append(late)
            }
            let onTime = World(start: first, weeklyTarget: 90), late = World(start: first, weeklyTarget: 90)
            defer { onTime.tearDown(); late.tearDown() }
            await live(onTime, days: days + 13, parcels: &prompt)

            var landmarks = 0, chests: Set<String> = [], planks = 0, goal: (week: Date, target: Int)?
            for day in 0..<(days + 13) {
                background(late)
                late.clock.now = Cal.at(hour: 20, on: late.clock.now)
                deliver(&tardy, to: late)
                let isLast = day == days + 12
                if isLast || Double.random(in: 0..<1, using: &rng) < 0.8 {
                    if Double.random(in: 0..<1, using: &rng) < 0.15 { late.relaunch() }
                    let trouble = isLast ? 9 : Int.random(in: 0..<10, using: &rng)
                    if trouble == 0 { late.phoneUnlocked = false }
                    if trouble == 1 { late.health.readError = FakeHealth.Boom() }
                    await late.openApp()
                    late.phoneUnlocked = true
                    late.health.readError = nil
                    // While an old week can't be read it waits, and its landmark with it. That's for `ResilienceTests`.
                    guard trouble > 1 else {
                        late.clock.now = Cal.at(hour: 7, on: Cal.addDays(1, to: late.clock.now))
                        continue
                    }

                    let harbor = late.store.harbor, now = Set(harbor.chests.map(\.id)), where_ = "Seed \(seed), day \(day)"
                    XCTAssertGreaterThanOrEqual(harbor.landmarks.count, landmarks, "A landmark was taken back. \(where_)")
                    XCTAssertTrue(chests.isSubset(of: now), "A chest was taken back: \(chests.subtracting(now)). \(where_)")
                    XCTAssertGreaterThanOrEqual(harbor.planksLaid, planks, "Planks were taken back. \(where_)")
                    landmarks = harbor.landmarks.count; chests = now; planks = harbor.planksLaid
                    let week = late.store.currentPeriod.end
                    if let goal, goal.week == week { XCTAssertEqual(late.store.periodTarget, goal.target, "The goal moved mid-week. \(where_)") }
                    goal = (week, late.store.periodTarget)
                }
                late.clock.now = Cal.at(hour: 7, on: Cal.addDays(1, to: late.clock.now))
            }

            let a = onTime.snapshot().weeks, b = late.snapshot().weeks
            XCTAssertEqual(b.map(\.endDay), a.map(\.endDay), "Seed \(seed)")
            XCTAssertEqual(b.map(\.points), a.map(\.points), "Points were lost. Seed \(seed)")
            for week in b { XCTAssertEqual(week.met, week.points >= week.periodTarget, "\(week). Seed \(seed)") }
            XCTAssertGreaterThanOrEqual(b.filter(\.met).count, a.filter(\.met).count, "Syncing late cost a week. Seed \(seed)")
            XCTAssertEqual(late.recaps().count, late.history().count, "Seed \(seed)")
            XCTAssertLessThanOrEqual(late.store.consecutiveWeeksMet, late.store.bestWeekStreak)
        }
    }
}
