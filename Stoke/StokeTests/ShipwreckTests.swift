import XCTest
@testable import Stoke

/// A fresh start washes up on a bare beach: the first week builds a camp and a raft, with no sharks,
/// then the harbor opens with sharks and defenses. Existing islands never see any of it.
@MainActor
final class ShipwreckTests: XCTestCase {
    private func freshWorld(founder: HarborFounder = .fisher) -> World {
        let world = World(start: Cal.date(2026, 1, 7), weeklyTarget: 90) // a Wednesday
        world.store.chooseFounder(founder, freshStart: true)
        return world
    }

    // MARK: Day one

    func testDayOneIsABareBeachWithOneCastaway() async {
        let world = freshWorld()
        defer { world.tearDown() }
        await world.openApp()
        let harbor = world.store.harbor
        XCTAssertTrue(world.store.shipwreckStart)
        XCTAssertTrue(harbor.isCampStage)
        XCTAssertEqual(harbor.villagers, 1)
        XCTAssertEqual(harbor.camp?.built, [])
        XCTAssertEqual(harbor.camp?.isFireLit, false)
        XCTAssertEqual(harbor.nextLandmark.kind, .raft)
        XCTAssertEqual(harbor.fish, 0)
        XCTAssertEqual(harbor.completedProjects, [])
    }

    func testTheFirstFewMinutesOfTheFirstWorkoutLightTheCampfire() async {
        let world = freshWorld()
        defer { world.tearDown() }
        await world.openApp()
        XCTAssertEqual(world.store.harbor.camp?.isFireLit, false)

        // Five easy minutes streamed live from the Watch, before Health has synced anything.
        await world.streamLive(minutes: 5, bpm: Effort.easy)
        let camp = world.store.harbor.camp
        XCTAssertEqual(camp?.isFireLit, true, "Points so far: \(camp?.points ?? -1)")
        XCTAssertEqual(camp?.nextStep, .salvage)
        XCTAssertEqual(world.store.harbor.sharks, 0)
    }

    func testCampStepsComeInOrderAndNeverShrinkWhenTheWeekCloses() {
        let open = HarborState.compute(closedWeeks: [], currentWeekPoints: 30, currentWeekMet: false, shipwreck: true, currentWeekTarget: 90)
        XCTAssertEqual(open.camp?.built, [.campfire, .salvage, .leanTo])
        XCTAssertEqual(open.camp?.nextStep, .fishingSpot)
        XCTAssertEqual(open.camp?.pointsToGo(.fishingSpot), 10)

        let closed = HarborState.compute(closedWeeks: [HarborWeek(points: 30, met: false)], currentWeekPoints: 0, currentWeekMet: false, shipwreck: true)
        XCTAssertEqual(closed.camp?.built, [.campfire, .salvage, .leanTo], "The camp stays standing after week one.")
        XCTAssertFalse(closed.isCampStage)
        XCTAssertEqual(closed.landmarks, [])
    }

    // MARK: Week one

    func testAMissedFirstWeekBringsNoShark() async {
        let wrecked = freshWorld()
        let regular = World(start: Cal.date(2026, 1, 7), weeklyTarget: 90)
        regular.store.chooseFounder(.fisher)
        defer { wrecked.tearDown(); regular.tearDown() }

        // Wednesday to Saturday with a little effort but short of the goal, then Sunday closes the week.
        for world in [wrecked, regular] {
            await world.playDay(.easy(20))
            for _ in 0..<4 { await world.playDay() }
        }
        XCTAssertEqual(regular.store.harbor.sharks, 1, "A regular missed week brings a shark.")
        XCTAssertEqual(wrecked.store.harbor.sharks, 0, "The shipwreck week is a safe week.")
        XCTAssertFalse(wrecked.store.harbor.isCampStage, "Week two opens the harbor either way.")
        XCTAssertEqual(wrecked.store.harbor.landmarks, [])
        XCTAssertEqual(wrecked.store.harbor.villagers, 1, "Nothing was lost; the raft just hasn't sailed.")
        XCTAssertEqual(wrecked.store.harbor.camp?.launched, false)
    }

    func testMeetingTheFirstGoalLaunchesTheRaftWithTheFirstCatchAndASecondVillager() {
        let met = HarborState.compute(closedWeeks: [], currentWeekPoints: 100, currentWeekMet: true, founder: .builder, shipwreck: true, currentWeekTarget: 95)
        XCTAssertEqual(met.landmarks.map(\.kind), [.raft])
        XCTAssertEqual(met.landmarks.first?.name, "Plank boat", "The founder flavors the first build.")
        XCTAssertEqual(met.villagers, 2)
        XCTAssertEqual(met.fish, Int(ShipwreckCamp.firstCatch), "The camp doesn't fish; the raft brings the first catch.")
        XCTAssertEqual(met.camp?.launched, true)
        XCTAssertTrue(met.thisWeekLandmarkBuilt, "The raft is week one's reveal.")

        // Once the week closes the raft stays, and the regular landmarks follow in their usual order.
        let after = HarborState.compute(closedWeeks: [HarborWeek(points: 100, met: true)], currentWeekPoints: 0, currentWeekMet: false, founder: .builder, shipwreck: true)
        XCTAssertEqual(after.landmarks.map(\.kind), [.raft])
        XCTAssertEqual(after.nextLandmark.kind, HarborState.landmark(at: 0, founder: .builder).kind)
        XCTAssertEqual(after.nextLandmark.index, 1)
        XCTAssertFalse(after.isCampStage)
    }

    func testFounderDoesNotChangeThePaceOfTheCamp() {
        let camps = ([nil] + HarborFounder.allCases.map(Optional.some)).map {
            HarborState.compute(closedWeeks: [], currentWeekPoints: 26, currentWeekMet: false, founder: $0, shipwreck: true, currentWeekTarget: 90).camp
        }
        XCTAssertEqual(Set(camps.map { $0?.built.count }), [3])
        XCTAssertEqual(Set(camps.map { $0.map { ShipwreckCamp.name(.raft, founder: $0.founder) } ?? "" }).count, 4, "Each founder builds their own raft.")
    }

    // MARK: Week two and on

    func testDefenseTiersFollowHarborPoints() {
        XCTAssertEqual(HarborDefenses.tier(for: 0), 0)
        XCTAssertEqual(HarborDefenses.tier(for: 39.9), 0)
        XCTAssertEqual(HarborDefenses.tier(for: 40), 1)
        XCTAssertEqual(HarborDefenses.tier(for: 150), 2)
        XCTAssertEqual(HarborDefenses.tier(for: 349), 2)
        XCTAssertEqual(HarborDefenses.tier(for: 350), 3)
        XCTAssertEqual(HarborDefenses(points: 200).built, [.lookout, .nets])
        XCTAssertEqual(HarborDefenses(points: 200).next, .signalTower)
        XCTAssertEqual(HarborDefenses(points: 200).pointsToNext, 150)
    }

    func testEachDefenseCutsRaidsAndTheSharksShare() {
        for founder in [nil] + HarborFounder.allCases.map(Optional.some) {
            for sharks in 1...3 {
                let raids = (0...3).map { HarborState.raidLoss(sharks: sharks, founder: founder, defenses: $0) }
                let rates = (0...3).map { HarborState.fishRate(boats: 2, sharks: sharks, founder: founder, defenses: $0) }
                XCTAssertEqual(raids, raids.sorted(by: >), "Raids shrink with each defense.")
                XCTAssertEqual(Set(raids).count, 4, "Every tier makes a difference.")
                XCTAssertEqual(rates, rates.sorted(), "The catch grows with each defense.")
                XCTAssertLessThan(rates[3], HarborState.fishRate(boats: 2, sharks: 0, founder: founder), "Sharks still cost something.")
            }
        }
        // Defenses do nothing when no shark is circling.
        XCTAssertEqual(HarborState.fishRate(boats: 1, sharks: 0, defenses: 3), HarborState.fishRate(boats: 1, sharks: 0))
    }

    func testDefendedHarborLosesLessToARaidThanAnUndefendedOne() {
        // Same goal record; one player put in more effort, enough for nets. Their raids cost less per shark.
        let light = HarborState.compute(closedWeeks: [HarborWeek(points: 100, met: true), HarborWeek(points: 20, met: false)],
                                        currentWeekPoints: 0, currentWeekMet: false, shipwreck: true)
        let heavy = HarborState.compute(closedWeeks: [HarborWeek(points: 100, met: true), HarborWeek(points: 160, met: false)],
                                        currentWeekPoints: 0, currentWeekMet: false, shipwreck: true)
        XCTAssertEqual(light.sharks, 1)
        XCTAssertEqual(heavy.sharks, 1)
        XCTAssertEqual(light.defenses.tier, 0, "The first week's points don't build defenses.")
        XCTAssertEqual(heavy.defenses.tier, 2)
        XCTAssertGreaterThan(heavy.fishRate, light.fishRate)
    }

    func testNoDefensesOrCampInTheFirstWeek() {
        let harbor = HarborState.compute(closedWeeks: [], currentWeekPoints: 400, currentWeekMet: false, shipwreck: true, currentWeekTarget: 500)
        XCTAssertEqual(harbor.defenses.tier, 0)
        XCTAssertEqual(harbor.planksLaid, 0, "The first week builds the camp, not the harbor.")
        XCTAssertEqual(harbor.sharks, 0)
    }

    // MARK: Existing players

    func testExistingPlayersKeepTheirIslandAndNeverGetTheWreck() async {
        let world = World(start: Cal.date(2026, 1, 7), weeklyTarget: 90)
        defer { world.tearDown() }
        await world.playDay(.tempo(40))
        for _ in 0..<4 { await world.playDay() }
        await world.playWeek([.tempo(40), .tempo(40), nil, .easy(30), nil, nil, nil])
        let before = world.snapshot()
        let harborBefore = world.store.harbor
        XCTAssertGreaterThan(harborBefore.planksLaid, 0)

        // The founder pick for an existing island, even if something asks for a fresh start.
        world.store.chooseFounder(.ranger, freshStart: true)
        world.relaunch()
        await world.openApp()

        XCTAssertFalse(world.store.shipwreckStart)
        XCTAssertNil(world.store.harbor.camp)
        let after = world.snapshot()
        XCTAssertEqual(after.weeks, before.weeks)
        XCTAssertEqual(after.planks, before.planks)
        XCTAssertEqual(after.landmarks, before.landmarks)
        XCTAssertEqual(world.store.harbor.villagers, harborBefore.villagers)
    }

    func testNotChoosingAFreshStartLeavesTheFlagOff() async {
        let world = World(start: Cal.date(2026, 1, 7), weeklyTarget: 90)
        defer { world.tearDown() }
        world.store.chooseFounder(.builder)
        XCTAssertFalse(world.store.shipwreckStart)
        XCTAssertNil(world.store.harbor.camp)
        XCTAssertEqual(world.store.harbor.villagers, HarborState.villagersAtStart)
    }

    func testTheFreshStartIsRememberedAcrossLaunches() async {
        let world = freshWorld()
        defer { world.tearDown() }
        world.relaunch()
        await world.openApp()
        XCTAssertTrue(world.store.shipwreckStart)
        XCTAssertTrue(world.store.harbor.isCampStage)
    }

    func testWithoutTheWreckTheHarborIsComputedExactlyAsBefore() {
        let weeks = [HarborWeek(points: 120, met: true), HarborWeek(points: 30, met: false), HarborWeek(points: 140, met: true)]
        let plain = HarborState.compute(closedWeeks: weeks, currentWeekPoints: 44, currentWeekMet: false, founder: .fisher)
        let flagged = HarborState.compute(closedWeeks: weeks, currentWeekPoints: 44, currentWeekMet: false, founder: .fisher, shipwreck: false, currentWeekTarget: 90)
        XCTAssertEqual(plain.planksLaid, flagged.planksLaid)
        XCTAssertEqual(plain.landmarks, flagged.landmarks)
        XCTAssertEqual(plain.fish, flagged.fish)
        XCTAssertEqual(plain.villagers, flagged.villagers)
        XCTAssertNil(flagged.camp)
        XCTAssertEqual(plain.landmarks.first?.kind, HarborState.landmark(at: 0, founder: .fisher).kind)
    }
}
