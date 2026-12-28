import XCTest
import simd
@testable import Stoke

/// Founders, chests, and side quests. Luck changes what you get, never whether you earn it, and every roll is
/// seeded from the player and the chest, so it comes out the same however the app is opened.
@MainActor
final class HarborRewardsTests: XCTestCase {
    private let zones = HeartRateZones.compute(age: 30, gender: .woman)

    // MARK: Founder bias

    func testEveryFounderEarnsTheSamePaceButBuildsADifferentHarbor() {
        let weeks = [HarborWeek(points: 140, met: true), HarborWeek(points: 90, met: false)]
        let harbors = HarborFounder.allCases.map {
            HarborState.compute(closedWeeks: weeks, currentWeekPoints: 55, currentWeekMet: false, founder: $0, playerID: "p")
        }
        for harbor in harbors {
            XCTAssertEqual(harbor.planksLaid, harbors[0].planksLaid, "Same effort, same planks, whoever founded the island.")
            XCTAssertEqual(harbor.completedProjects.count, harbors[0].completedProjects.count, "Same effort, same number of builds.")
            XCTAssertEqual(harbor.landmarks.count, harbors[0].landmarks.count)
        }
        let builds = harbors.map { $0.completedProjects.map(\.name) }
        XCTAssertEqual(Set(builds).count, HarborFounder.allCases.count, "Each founder's harbor looks different from week one.")
    }

    func testFounderBiasesMatchTheirPitch() {
        XCTAssertEqual(HarborState.project(at: 1, founder: .fisher).kind, .rowboat, "The fisher puts boats in the water first.")
        XCTAssertEqual(HarborState.landmark(at: 0, founder: .builder).kind, .boatyard, "The builder's first landmark is a yard, not the skyline.")
        XCTAssertEqual(HarborState.landmark(at: 4, founder: .builder).kind, .harborWall, "The walls come after a few goal weeks.")
        XCTAssertEqual(HarborState.landmark(at: 0, founder: .ranger).kind, .watchtower, "The ranger's first landmark watches for sharks.")
        XCTAssertEqual(HarborState.project(at: 2, founder: .ranger).name, "Treehouse")

        XCTAssertGreaterThan(HarborState.fishRate(boats: 1, sharks: 0, founder: .fisher), HarborState.fishRate(boats: 1, sharks: 0, founder: .builder))
        XCTAssertGreaterThan(HarborState.fishRate(boats: 1, sharks: 1, founder: .ranger), HarborState.fishRate(boats: 1, sharks: 1, founder: .builder))

        let missed = Array(repeating: HarborWeek(points: 30, met: false), count: 5)
        XCTAssertEqual(HarborState.compute(closedWeeks: missed, currentWeekPoints: 0, currentWeekMet: false, founder: .ranger).sharks, 2)
        XCTAssertEqual(HarborState.compute(closedWeeks: missed, currentWeekPoints: 0, currentWeekMet: false, founder: .fisher).sharks, 3)

        // Under 72 planks neither harbor has a boat yet, so only the raid differs.
        let raided = [HarborWeek(points: 60, met: false)]
        XCTAssertGreaterThan(
            HarborState.compute(closedWeeks: raided, currentWeekPoints: 0, currentWeekMet: false, founder: .builder).fish,
            HarborState.compute(closedWeeks: raided, currentWeekPoints: 0, currentWeekMet: false).fish,
            "The builder's raids take less of the stockpile.")
    }

    func testAnExistingPlayerPicksAFounderAndKeepsEverything() async {
        let world = World(start: Cal.date(2026, 3, 1), weeklyTarget: 100)
        defer { world.tearDown() }
        await world.playWeek([.tempo(40), .tempo(40), nil, .easy(30), nil, nil, nil])
        await world.playDay(.easy(20))
        let before = world.store.harbor
        XCTAssertNil(world.store.founder, "Nobody has picked yet.")
        XCTAssertGreaterThan(before.landmarks.count, 0)

        world.store.chooseFounder(.ranger)
        let after = world.store.harbor
        XCTAssertEqual(after.planksLaid, before.planksLaid, "Picking a founder never touches progress.")
        XCTAssertEqual(after.completedProjects.count, before.completedProjects.count)
        XCTAssertEqual(after.landmarks.count, before.landmarks.count)
        XCTAssertEqual(after.chests.map(\.id), before.chests.map(\.id))
        XCTAssertEqual(after.collection, before.collection)
        XCTAssertEqual(after.landmarks.first?.kind, .watchtower, "Only the look changes.")

        let id = world.store.playerID
        world.relaunch()
        XCTAssertEqual(world.store.founder, .ranger, "The pick is remembered.")
        XCTAssertEqual(world.store.playerID, id, "The player ID survives relaunches and updates.")
        await world.openApp()
        XCTAssertEqual(world.store.harbor.collection, after.collection)
    }

    // MARK: Chests

    func testChestContentsAreSeededByPlayerAndChestOnly() {
        let a = HarborChest.make(.zone, 2, 20_260_307, "alice")
        let again = HarborChest.make(.zone, 2, 20_260_307, "alice")
        XCTAssertEqual(a, again, "The same chest always holds the same thing.")

        let aliceRolls = (0..<40).map { HarborChest.make(.zone, $0, 20_260_307, "alice").contents.map(\.id) }
        let bobRolls = (0..<40).map { HarborChest.make(.zone, $0, 20_260_307, "bob").contents.map(\.id) }
        XCTAssertNotEqual(aliceRolls, bobRolls, "Each person's chests are their own.")
        let otherWeek = (0..<40).map { HarborChest.make(.zone, $0, 20_260_314, "alice").contents.map(\.id) }
        XCTAssertNotEqual(aliceRolls, otherWeek)
    }

    func testChestsComeFromZoneTimeAndTheGoalNeverFromLuck() {
        let activity = HarborActivity(zoneMinutes: 95, intervalSessions: 0, longEasySessions: 1, strengthSessions: 0)
        let chests = HarborChest.earned(weekKey: 1, activity: activity, goalMet: true, playerID: "p")
        XCTAssertEqual(chests.filter { $0.kind == .zone }.count, 3, "Every 30 zone minutes earns a chest.")
        XCTAssertEqual(chests.filter { $0.kind == .longEasy }.count, 1)
        XCTAssertEqual(chests.filter { $0.kind == .weeklyGoal }.count, 1)
        XCTAssertEqual(HarborChest.earned(weekKey: 1, activity: HarborActivity(zoneMinutes: 29.9), goalMet: false, playerID: "p").count, 0)

        for n in 0..<200 {
            let goal = HarborChest.make(.weeklyGoal, 0, 10_000 + n, "p")
            XCTAssertEqual(goal.contents.count, 3, "The weekly chest is bigger.")
            XCTAssertGreaterThanOrEqual(goal.contents[0].rarity, .rare, "Its first piece is always rare or better.")
        }
    }

    func testRaritiesAppearAtSensibleRates() {
        var counts: [CollectibleRarity: Int] = [:]
        for n in 0..<4000 {
            for item in HarborChest.make(.zone, n, 7, "rates").contents { counts[item.rarity, default: 0] += 1 }
        }
        XCTAssertGreaterThan(counts[.common] ?? 0, counts[.rare] ?? 0)
        XCTAssertGreaterThan(counts[.rare] ?? 0, counts[.epic] ?? 0)
        XCTAssertGreaterThan(counts[.epic] ?? 0, counts[.legendary] ?? 0)
        XCTAssertGreaterThan(counts[.legendary] ?? 0, 0)
    }

    func testDuplicatesTurnIntoPlanksInAnyOrder() {
        let gull = CollectibleCatalog.byID["figureheads.gull"]!
        let phoenix = CollectibleCatalog.byID["figureheads.phoenix"]!
        let chests = [
            HarborChest(id: "a", kind: .zone, weekKey: 1, contents: [gull]),
            HarborChest(id: "b", kind: .zone, weekKey: 1, contents: [gull]),
            HarborChest(id: "c", kind: .weeklyGoal, weekKey: 1, contents: [phoenix, gull, phoenix]),
        ]
        let collection = HarborCollection(chests: chests)
        XCTAssertEqual(collection.uniqueCount, 2)
        XCTAssertEqual(collection.duplicatePlanks, 2 * CollectibleRarity.common.duplicatePlanks + CollectibleRarity.legendary.duplicatePlanks)
        XCTAssertEqual(HarborCollection(chests: chests.reversed()).duplicatePlanks, collection.duplicatePlanks, "Order never changes the total.")
        XCTAssertEqual(chests.firstCopySlots(), ["a#0", "c#0"])
        XCTAssertEqual(collection.count(in: .figureheads), 2)
    }

    func testDuplicatePlanksAddToTheHarbor() {
        let weeks = (0..<30).map { HarborWeek(points: 120, met: true, key: 20_250_000 + $0, activity: HarborActivity(zoneMinutes: 240)) }
        let harbor = HarborState.compute(closedWeeks: weeks, currentWeekPoints: 0, currentWeekMet: false, playerID: "dupes")
        XCTAssertGreaterThan(harbor.duplicatePlanks, 0, "Hundreds of chests from a 44-piece catalog must repeat.")
        XCTAssertEqual(harbor.planksFromEffort, 30 * 120)
        XCTAssertEqual(harbor.planksLaid, 30 * 120 + harbor.duplicatePlanks + harbor.economy.tradePlanks)
        XCTAssertEqual(harbor.chests.count, 30 * (8 + 1))
    }

    func testTheSameHistoryAlwaysRollsTheSameChests() {
        let weeks = (0..<12).map { HarborWeek(points: 90, met: $0 % 3 != 0, key: 20_260_100 + $0, activity: HarborActivity(zoneMinutes: Double(40 + $0 * 9), longEasySessions: $0 % 2)) }
        let one = HarborState.compute(closedWeeks: weeks, currentWeekPoints: 20, currentWeekMet: false, currentWeekKey: 20_260_300, currentActivity: HarborActivity(zoneMinutes: 61), playerID: "same")
        let two = HarborState.compute(closedWeeks: weeks, currentWeekPoints: 20, currentWeekMet: false, currentWeekKey: 20_260_300, currentActivity: HarborActivity(zoneMinutes: 61), playerID: "same")
        XCTAssertEqual(one, two)
        let more = HarborState.compute(closedWeeks: weeks, currentWeekPoints: 50, currentWeekMet: false, currentWeekKey: 20_260_300, currentActivity: HarborActivity(zoneMinutes: 95), playerID: "same")
        XCTAssertEqual(Array(more.chests.prefix(one.chests.count)), one.chests, "A new chest never reshuffles chests already earned.")
    }

    func testChestsSurviveRelaunchAndAnyRefreshOrder() async {
        let start = Cal.date(2026, 3, 1)
        let sessions: [Session?] = [.tempo(45), .easy(50), nil, .brisk(35), .easy(60), nil, .tempo(30)]

        let steady = World(start: start, playerID: "same-person")
        defer { steady.tearDown() }
        await steady.playWeek(sessions)
        await steady.playWeek(sessions)
        await steady.playDay(.easy(31))

        let messy = World(start: start, playerID: "same-person")
        defer { messy.tearDown() }
        for (i, session) in (sessions + sessions).enumerated() {
            await messy.playDay(session, openApp: i % 3 == 0)
            if i % 4 == 1 { messy.relaunch() }
        }
        await messy.playDay(.easy(31))
        await messy.openApp()
        await messy.openApp()

        XCTAssertFalse(steady.store.harbor.chests.isEmpty)
        XCTAssertEqual(messy.snapshot().chests, steady.snapshot().chests)
        XCTAssertEqual(messy.snapshot().collection, steady.snapshot().collection)
        XCTAssertEqual(messy.store.harbor.planksLaid, steady.store.harbor.planksLaid)

        let before = steady.snapshot()
        steady.relaunch()
        XCTAssertEqual(steady.snapshot().collection, before.collection, "Drawn right away at launch from saved history.")
        await steady.openApp()
        XCTAssertEqual(steady.snapshot(), before)

        let stranger = World(start: start, playerID: "someone-else")
        defer { stranger.tearDown() }
        await stranger.playWeek(sessions)
        await stranger.playWeek(sessions)
        await stranger.playDay(.easy(31))
        XCTAssertEqual(stranger.snapshot().chests, steady.snapshot().chests, "Same effort, same chests earned.")
        XCTAssertNotEqual(stranger.snapshot().collection, steady.snapshot().collection, "Different person, different contents.")
    }

    func testOpeningAChestOnlyShowsIt() async {
        let world = World(start: Cal.date(2026, 3, 1))
        defer { world.tearDown() }
        // Brisk, so it's zone time but not an easy session: two zone chests and no long-haul chest.
        await world.playDay(.brisk(65))
        let pending = world.store.pendingChests
        XCTAssertEqual(pending.map(\.kind), [.zone, .zone, .weeklyGoal, .extraMile], "195 points also met the week's goal of 100 and passed the mark at 150.")
        let harbor = world.store.harbor
        world.store.markChestsOpened([pending[0].id])
        XCTAssertEqual(world.store.pendingChests.map(\.id), pending.dropFirst().map(\.id))
        XCTAssertEqual(world.store.harbor, harbor, "Opening changes nothing but what's been seen.")
        world.relaunch()
        XCTAssertEqual(world.store.pendingChests.count, 3, "Opened chests stay opened.")
    }

    // MARK: Side quests

    func testIntervalsAreDetectedFromHeartRate() {
        let health = FakeHealth()
        let start = Cal.date(2026, 3, 2)
        health.addIntervals(start: start, reps: 4)
        let activity = HarborActivity.detect(readings: health.readings, strength: [], zones: zones, window: start..<start.addingTimeInterval(86_400))
        XCTAssertEqual(activity.intervalSessions, 1)
        XCTAssertEqual(activity.longEasySessions, 0)

        let steady = FakeHealth()
        steady.addWorkout(start: start, minutes: 30, bpm: Effort.brisk)
        XCTAssertEqual(HarborActivity.detect(readings: steady.readings, strength: [], zones: zones, window: start..<start.addingTimeInterval(86_400)).intervalSessions, 0,
                       "A steady hard effort is not intervals.")

        let two = FakeHealth()
        two.addIntervals(start: start, reps: 2)
        XCTAssertEqual(HarborActivity.detect(readings: two.readings, strength: [], zones: zones, window: start..<start.addingTimeInterval(86_400)).intervalSessions, 0)
    }

    func testLongEasySessionsNeedFortyFiveMinutesInOneGo() {
        let start = Cal.date(2026, 3, 2)
        let day = start..<start.addingTimeInterval(86_400)
        let long = FakeHealth()
        long.addWorkout(start: start, minutes: 50, bpm: Effort.easy)
        XCTAssertEqual(HarborActivity.detect(readings: long.readings, strength: [], zones: zones, window: day).longEasySessions, 1)

        let split = FakeHealth()
        split.addWorkout(start: start, minutes: 25, bpm: Effort.easy)
        split.addWorkout(start: start.addingTimeInterval(3600), minutes: 25, bpm: Effort.easy)
        let activity = HarborActivity.detect(readings: split.readings, strength: [], zones: zones, window: day)
        XCTAssertEqual(activity.longEasySessions, 0, "Two short walks are not one long one.")
        XCTAssertGreaterThanOrEqual(activity.zoneMinutes, 50, "But all of it is zone time.")
    }

    func testStrengthSessionsComeFromRecordedWorkouts() {
        let start = Cal.date(2026, 3, 2)
        let lifts = [
            StrengthSession(start: start, end: start.addingTimeInterval(40 * 60)),
            StrengthSession(start: start.addingTimeInterval(10 * 60), end: start.addingTimeInterval(45 * 60)),
            StrengthSession(start: start.addingTimeInterval(5 * 3600), end: start.addingTimeInterval(5 * 3600 + 5 * 60)),
        ]
        let activity = HarborActivity.detect(readings: [], strength: lifts, zones: zones, window: start..<start.addingTimeInterval(86_400))
        XCTAssertEqual(activity.strengthSessions, 1, "Two apps logging one lift count once; a 5-minute stop doesn't count.")
    }

    func testAWeekOfQuestsUnlocksEachBranch() async {
        let world = World(start: Cal.date(2026, 3, 1))
        defer { world.tearDown() }
        for day in 0..<3 {
            let date = Cal.addDays(day, to: Cal.date(2026, 3, 1))
            world.health.addIntervals(start: Cal.at(hour: 7, on: date), reps: 4)
        }
        world.health.addWorkout(start: Cal.at(hour: 17, on: Cal.date(2026, 3, 4)), minutes: 50, bpm: Effort.easy)
        world.health.addLift(start: Cal.at(hour: 12, on: Cal.date(2026, 3, 2)), minutes: 40, bpm: Effort.lifting)
        world.health.addLift(start: Cal.at(hour: 12, on: Cal.date(2026, 3, 5)), minutes: 40, bpm: Effort.lifting)
        world.moveClock(to: Cal.at(hour: 20, on: Cal.date(2026, 3, 5)))
        await world.openApp()

        let quests = world.store.harbor.quests
        XCTAssertTrue(quests.allSatisfy(\.done), "\(quests)")
        XCTAssertEqual(Set(world.store.harbor.branchBuilds.map(\.branch)), Set(HarborBranch.allCases))
        let layout = HarborLayout.make(world.store.harbor)
        XCTAssertEqual(layout.placements.filter { if case .islet = $0.item { return true }; return false }.count, 3)
        for placement in layout.placements {
            if case .branch = placement.item {
                XCTAssertGreaterThan(placement.position.y, 0.05, "Branch builds stand on their islet.")
            }
        }
    }

    func testLateBuildsAndLandmarksStandOnLandNearby() {
        let weeks = (0..<40).map { HarborWeek(points: 160, met: true, key: 20260101 + $0) }
        for founder in HarborFounder.allCases {
            let harbor = HarborState.compute(closedWeeks: weeks, currentWeekPoints: 0, currentWeekMet: false, founder: founder, playerID: "p")
            XCTAssertGreaterThan(harbor.landmarks.count, HarborLayout.landmarkSlots.count)
            let layout = HarborLayout.make(harbor)
            XCTAssertGreaterThan(layout.landStage, 2, "Builds past the first island raise new land.")
            let standing = layout.placements.filter { $0.id.hasPrefix("project-") || $0.id.hasPrefix("landmark-") || $0.id.hasPrefix("wonder-") }
            // Ten landmarks with a place each, then wonders that take four goals to raise.
            XCTAssertEqual(standing.filter { $0.id.hasPrefix("landmark-") }.count, HarborLayout.landmarkSlots.count)
            XCTAssertEqual(standing.filter { $0.id.hasPrefix("wonder-") }.count, (harbor.landmarks.count - HarborLayout.landmarkSlots.count + 3) / 4)
            for placement in layout.placements where placement.item != .project(.pier) {
                switch placement.item {
                case .project, .home, .feature, .landmark, .wonder, .scaffold:
                    XCTAssertGreaterThan(placement.position.y, 0.05, "\(placement.id) stands on land, not in the sea.")
                    XCTAssertLessThan(max(abs(placement.position.x), abs(placement.position.z)), HarborLand.half(stage: layout.landStage), "\(placement.id) is on the grass.")
                default: break
                }
            }
            for (i, one) in standing.enumerated() {
                let spot = SIMD2(one.position.x, one.position.z)
                for other in standing[(i + 1)...] {
                    XCTAssertGreaterThan(simd_distance(spot, SIMD2(other.position.x, other.position.z)), one.id.hasPrefix("wonder-") || other.id.hasPrefix("wonder-") ? 0.7 : 0.58, "\(one.id) and \(other.id) don't overlap.")
                }
                for branch in HarborBranch.allCases {
                    XCTAssertGreaterThan(simd_distance(spot, HarborLand.isletCenter(branch, stage: layout.landStage)), HarborLand.isletHalf + 0.5, "\(one.id) clears the side-quest islets.")
                }
            }
        }
    }

    func testStepsNeverEarnChestsOrQuests() async {
        let world = World(start: Cal.date(2026, 3, 1))
        defer { world.tearDown() }
        for day in 0..<7 {
            world.health.stepsByDay[Cal.cal.startOfDay(for: Cal.addDays(day, to: Cal.date(2026, 3, 1)))] = 25_000
        }
        await world.playWeek(Array(repeating: nil, count: 7))
        await world.openApp()
        XCTAssertTrue(world.store.harbor.chests.isEmpty)
        XCTAssertTrue(world.store.harbor.branchBuilds.isEmpty)
        XCTAssertEqual(world.store.harbor.planksLaid, 0)
    }

    // MARK: Friends

    func testFriendsSeeCollectionCountsNotRawPoints() async {
        let world = World(start: Cal.date(2026, 3, 1))
        defer { world.tearDown() }
        await world.playDay(.tempo(70))
        world.store.chooseFounder(.builder)
        let snapshot = world.store.familySnapshot()
        XCTAssertEqual(snapshot.founder, "builder")
        let owned = snapshot.collectionCounts.reduce(0) { $0 + $1.owned }
        XCTAssertEqual(owned, world.store.harbor.collection.uniqueCount)
        XCTAssertEqual(snapshot.collectionCounts.first { $0.set == .figureheads }?.total, 12)

        let decoded = FamilyLink.url(for: snapshot).flatMap(FamilyLink.snapshot(from:))
        XCTAssertEqual(decoded?.collection, snapshot.collection)

        var forged = snapshot
        forged.collection = ["figureheads": 999, "bogus": 4]
        forged.founder = "pirate"
        let clean = forged.sanitized()
        XCTAssertEqual(clean?.collection?["figureheads"], 12)
        XCTAssertNil(clean?.collection?["bogus"])
        XCTAssertNil(clean?.founder)
    }
}
