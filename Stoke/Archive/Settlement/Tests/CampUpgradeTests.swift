import XCTest
@testable import Stoke

/// Levels, the Campfire gate, the fence and banner, the "coming up" list, and weekly side challenges.
@MainActor
final class CampUpgradeTests: XCTestCase {
    private let day = Cal.cal.startOfDay(for: Cal.date(2026, 1, 7))

    private func fresh() -> (SettlementStore, UserDefaults, String) {
        let suite = "stoke.tests.upgrades.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        return (SettlementStore(defaults: defaults), defaults, suite)
    }

    private func give(_ camp: SettlementStore, wood: Double, stone: Double, dayOffset: Int = 0) {
        camp.recordHauls([Cal.addDays(dayOffset, to: day): DailyHaul(wood: wood, stone: stone)])
    }

    // MARK: Getting started

    func testThereAreSeveralSmallUpgradesToBuyBeforeTheFirstGoalWeek() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        give(camp, wood: 45, stone: 0)
        let ready = camp.upgradeOptions.filter(\.isReady)
        XCTAssertGreaterThanOrEqual(ready.count, 3, "Campfire, fence and banner should all be buyable on day one.")
        XCTAssertEqual(camp.permits, 0, "...with no build permit needed.")
        let total = ready.reduce(0) { $0 + $1.cost.wood }
        XCTAssertLessThanOrEqual(total, Int(SettlementRules.dailyWoodCap), "One good day pays for the whole starter set.")
    }

    func testUpgradingSpendsResourcesAndRaisesTheLevel() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        give(camp, wood: 20, stone: 0)
        XCTAssertEqual(camp.campLevel, 1)
        XCTAssertTrue(camp.upgrade(.building(0)))
        XCTAssertEqual(camp.campLevel, 2)
        XCTAssertEqual(camp.woodOnHand, 5)
        XCTAssertFalse(camp.upgrade(.building(0)), "Can't afford level 3 (and it needs two buildings).")
        XCTAssertEqual(camp.campLevel, 2)
    }

    func testNothingCanBeBoughtWithoutEnoughResources() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        give(camp, wood: 5, stone: 0)
        for option in camp.upgradeOptions { XCTAssertFalse(camp.upgrade(option.target), "\(option.title)") }
        XCTAssertEqual(camp.woodOnHand, 5)
        XCTAssertEqual(camp.stoneOnHand, 0)
    }

    // MARK: Gates

    func testABuildingCannotOutrankTheCampfire() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        give(camp, wood: 45, stone: 30); give(camp, wood: 45, stone: 30, dayOffset: 1)
        camp.grantWeekPermit(periodEnd: day)
        XCTAssertEqual(camp.buildNext(), .shelter)
        let shelter = camp.upgradeOptions.first { $0.target == .building(1) }
        XCTAssertEqual(shelter?.block, .needsCampLevel(2))
        XCTAssertFalse(camp.upgrade(.building(1)))

        XCTAssertTrue(camp.upgrade(.building(0)))
        XCTAssertTrue(camp.upgrade(.building(1)), "Allowed once the Campfire is level 2.")
        XCTAssertEqual(camp.level(ofPlaced: 1), 2)
    }

    func testCampfireLevelThreeNeedsTwoBuildingsStanding() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        give(camp, wood: 45, stone: 30); give(camp, wood: 45, stone: 30, dayOffset: 1)
        XCTAssertTrue(camp.upgrade(.building(0)))
        XCTAssertEqual(camp.upgradeOptions.first { $0.target == .building(0) }?.block, .needsBuildings(2))
        XCTAssertFalse(camp.upgrade(.building(0)))
    }

    func testANewBuildingCanBeLockedUntilTheCampfireIsHighEnough() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        for offset in 0..<6 { give(camp, wood: 45, stone: 30, dayOffset: offset) }
        for week in 0..<3 { camp.grantWeekPermit(periodEnd: Cal.addDays(week * 7, to: day)) }
        XCTAssertEqual(camp.buildNext(), .shelter)
        XCTAssertEqual(camp.buildNext(), .lodge)
        XCTAssertEqual(camp.nextKind, .well)
        XCTAssertTrue(camp.nextBuildIsLocked)
        XCTAssertFalse(camp.canBuildNext, "Permit and resources are there, but the Well needs camp level 2.")
        XCTAssertNil(camp.buildNext())
        XCTAssertEqual(camp.permits, 1, "The permit is kept, not lost.")

        XCTAssertTrue(camp.upgrade(.building(0)))
        XCTAssertTrue(camp.canBuildNext)
        XCTAssertEqual(camp.buildNext(), .well)
    }

    func testFenceAndBannerLevelsAreGatedByTheCampfire() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        for offset in 0..<4 { give(camp, wood: 45, stone: 30, dayOffset: offset) }
        XCTAssertTrue(camp.upgrade(.extra(.palisade)))
        XCTAssertTrue(camp.upgrade(.extra(.palisade)), "Level 2 fence needs camp level 1.")
        XCTAssertFalse(camp.upgrade(.extra(.palisade)), "Level 3 needs camp level 2.")
        XCTAssertEqual(camp.level(of: .palisade), 2)
        XCTAssertTrue(camp.upgrade(.extra(.banner)))
        XCTAssertFalse(camp.upgrade(.extra(.banner)), "Level 2 banner needs camp level 2.")
        XCTAssertTrue(camp.upgrade(.building(0)))
        XCTAssertTrue(camp.upgrade(.extra(.palisade)))
        XCTAssertTrue(camp.upgrade(.extra(.banner)))
    }

    func testEveryUpgradeCostsMoreThanTheOneBeforeAndNothingIsFree() {
        for kind in BuildingKind.allCases {
            var previous = 0
            for level in 2...max(CampUpgrades.maxLevel(of: kind), 2) {
                let cost = CampUpgrades.cost(of: kind, toLevel: level)
                XCTAssertGreaterThan(cost.wood + cost.stone, 0)
                XCTAssertGreaterThan(cost.wood + cost.stone, previous, "\(kind) level \(level)")
                previous = cost.wood + cost.stone
            }
        }
        for extra in CampExtra.allCases {
            var previous = 0
            for level in 1...extra.maxLevel {
                let cost = extra.cost(toLevel: level)
                XCTAssertGreaterThan(cost.wood + cost.stone, previous, "\(extra) level \(level)")
                previous = cost.wood + cost.stone
            }
        }
    }

    // MARK: Persistence

    func testLevelsFenceAndBannerSurviveARelaunch() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        // Extra days of haul so soft cost escalation still leaves room for fence + banner.
        for offset in 0..<4 { give(camp, wood: 45, stone: 30, dayOffset: offset) }
        camp.grantWeekPermit(periodEnd: day)
        _ = camp.buildNext()
        XCTAssertTrue(camp.upgrade(.building(0)))
        XCTAssertTrue(camp.upgrade(.building(1)))
        XCTAssertTrue(camp.upgrade(.extra(.palisade)))
        XCTAssertTrue(camp.upgrade(.extra(.banner)))

        let reloaded = SettlementStore(defaults: d)
        XCTAssertEqual(reloaded.levels, [2, 2])
        XCTAssertEqual(reloaded.level(of: .palisade), 1)
        XCTAssertEqual(reloaded.level(of: .banner), 1)
        XCTAssertEqual(reloaded.spentWood, camp.spentWood)
        XCTAssertEqual(reloaded.look.levels, [2, 2])
    }

    func testACampSavedBeforeLevelsExistedStartsEveryBuildingAtLevelOne() {
        let (_, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        d.set(["shelter", "garden", "well"], forKey: "settlement.built")
        let camp = SettlementStore(defaults: d)
        XCTAssertEqual(camp.levels, [1, 1, 1, 1])
        XCTAssertEqual(camp.placedBuildings.count, camp.levels.count)
    }

    func testLevelListStaysTheSameLengthAsTheCamp() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        for offset in 0..<10 { give(camp, wood: 45, stone: 30, dayOffset: offset) }
        for week in 0..<4 { camp.grantWeekPermit(periodEnd: Cal.addDays(week * 7, to: day)) }
        while camp.upgrade(.building(0)) {}
        while camp.buildNext() != nil { XCTAssertEqual(camp.levels.count, camp.placedBuildings.count) }
        XCTAssertEqual(camp.levels.count, camp.placedBuildings.count)
    }

    func testDeletingAllDataClearsLevels() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        give(camp, wood: 45, stone: 30)
        _ = camp.upgrade(.building(0)); _ = camp.upgrade(.extra(.palisade))
        camp.resetAll()
        XCTAssertEqual(camp.levels, [1])
        XCTAssertEqual(camp.level(of: .palisade), 0)
        XCTAssertTrue(camp.claimedChallenges.isEmpty)
    }

    // MARK: Coming up

    func testComingUpListsWhatIsNextAndWhatItNeeds() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        let list = camp.comingUp
        XCTAssertEqual(list.first?.kind, .shelter)
        XCTAssertEqual(list.map(\.kind), [.shelter, .garden, .well, .workshop, .cabin, .farm, .cottage])
        XCTAssertEqual(list.first { $0.kind == .well }?.campLevelNeeded, 2)
        XCTAssertEqual(list.first { $0.kind == .well }?.isUnlocked, false)
        XCTAssertEqual(list.first { $0.kind == .shelter }?.isUnlocked, true)
        XCTAssertEqual(Set(list.map(\.id)).count, list.count)
    }

    func testTheFullCampNeverDeadlocksOnUnlocks() {
        // Everything stays reachable: upgrade the Campfire whenever allowed, and the camp always fills.
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        for step in 0..<60 {
            give(camp, wood: 45, stone: 30, dayOffset: step)
            camp.grantWeekPermit(periodEnd: Cal.addDays(step * 7, to: day))
            while camp.upgrade(.building(0)) {}
            _ = camp.buildNext()
        }
        XCTAssertTrue(camp.plotsFull)
        XCTAssertTrue(camp.comingUp.isEmpty)
        XCTAssertGreaterThanOrEqual(camp.campLevel, 4)
    }

    // MARK: Side challenges

    func testEachWeekGetsOneChallengeOfEveryDifficultyAndWeeksDiffer() {
        var seen = Set<String>()
        for week in 0..<9 {
            let start = Cal.addDays(week * 7, to: Cal.date(2026, 1, 4))
            let lineup = SideChallenge.lineup(weekStart: start)
            XCTAssertEqual(lineup.map(\.tier), [.easy, .medium, .hard])
            XCTAssertEqual(lineup, SideChallenge.lineup(weekStart: start), "Same week, same challenges.")
            seen.formUnion(lineup.map(\.rawValue))
        }
        XCTAssertEqual(seen.count, SideChallenge.allCases.count, "Over time every challenge shows up.")
    }

    func testChallengeProgressRules() {
        func days(_ points: [Double]) -> [ChallengeDay] { points.map { ChallengeDay(points: $0) } }
        XCTAssertEqual(SideChallenge.threeDays.progress(days: days([20, 0, 30, 15, 0, 0, 0])).current, 3)
        XCTAssertEqual(SideChallenge.threeDays.progress(days: days([14, 0, 30, 0, 0, 0, 0])).current, 1, "14 points isn't an active day.")
        XCTAssertEqual(SideChallenge.fiveDays.progress(days: days([20, 20, 20, 0, 20, 0, 0])).current, 4)
        XCTAssertEqual(SideChallenge.backToBack.progress(days: days([20, 0, 20, 20, 0, 0, 0])).current, 2)
        XCTAssertEqual(SideChallenge.backToBack.progress(days: days([20, 0, 20, 0, 20, 0, 0])).current, 1)
        XCTAssertEqual(SideChallenge.bigDay.progress(days: days([39, 0, 0, 0, 0, 0, 0])).current, 0)
        XCTAssertEqual(SideChallenge.bigDay.progress(days: days([40, 0, 0, 0, 0, 0, 0])).current, 1)

        let burst = ChallengeDay(points: 30, zoneMinutes: ["zone4": 3, "zone5": 2])
        let almost = ChallengeDay(points: 30, zoneMinutes: ["zone4": 4])
        XCTAssertEqual(SideChallenge.burst.progress(days: [almost]).current, 0)
        XCTAssertEqual(SideChallenge.burst.progress(days: [burst]).current, 1)
        XCTAssertEqual(SideChallenge.doubleBurst.progress(days: [burst, almost, burst]).current, 2)
        XCTAssertEqual(SideChallenge.hardWeek.progress(days: [burst, burst, burst, burst]).current, 20)

        let lift = ChallengeDay(points: 20, zoneMinutes: ["lift": 20])
        XCTAssertEqual(SideChallenge.liftDay.progress(days: [lift]).current, 1)
        let shortLift = ChallengeDay(points: 20, zoneMinutes: ["lift": 9])
        XCTAssertEqual(SideChallenge.liftDay.progress(days: [shortLift]).current, 0, "Under 10 minutes doesn't count.")
        XCTAssertEqual(SideChallenge.liftDay.progress(days: [ChallengeDay(points: 20, zoneMinutes: ["lift": 10])]).current, 1)
        XCTAssertEqual(SideChallenge.liftDay.progress(days: [ChallengeDay(points: 20)]).current, 0)

        let easy = ChallengeDay(points: 30, zoneMinutes: ["zone2": 35])
        XCTAssertEqual(SideChallenge.steadyFire.progress(days: [easy, easy]).current, 60, "Capped at the goal.")
        XCTAssertEqual(SideChallenge.steadyFire.progress(days: [easy]).current, 35)
    }

    func testFinishingAChallengePaysBonusResourcesOnce() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        let week = Cal.date(2026, 1, 4)
        let challenge = SideChallenge.lineup(weekStart: week)[0]
        let finishing = completingDays(for: challenge)
        XCTAssertEqual(camp.woodOnHand, 0)
        camp.settleChallenges(weekStart: week, days: finishing)
        XCTAssertEqual(camp.woodOnHand, challenge.reward.wood)
        XCTAssertEqual(camp.stoneOnHand, challenge.reward.stone)
        XCTAssertEqual(camp.lastGain?.wood, challenge.reward.wood)

        camp.settleChallenges(weekStart: week, days: finishing)
        XCTAssertEqual(camp.woodOnHand, challenge.reward.wood, "Paid once only.")
    }

    func testAPaidChallengeStaysDoneWhenHealthLaterReadsLess() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        let week = Cal.date(2026, 1, 4)
        let challenge = SideChallenge.lineup(weekStart: week)[0]
        camp.settleChallenges(weekStart: week, days: completingDays(for: challenge))
        let after = camp.settleChallenges(weekStart: week, days: Array(repeating: ChallengeDay(), count: 7))
        XCTAssertTrue(after.first { $0.challenge == challenge }!.isDone)
        XCTAssertEqual(camp.woodOnHand, challenge.reward.wood, "Nothing is taken back.")
    }

    func testChallengeRewardsSurviveARelaunchAndCountAsSpendable() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        let week = Cal.date(2026, 1, 4)
        let challenge = SideChallenge.lineup(weekStart: week)[0]
        camp.settleChallenges(weekStart: week, days: completingDays(for: challenge))
        let reloaded = SettlementStore(defaults: d)
        XCTAssertEqual(reloaded.woodOnHand, challenge.reward.wood)
        reloaded.settleChallenges(weekStart: week, days: completingDays(for: challenge))
        XCTAssertEqual(reloaded.woodOnHand, challenge.reward.wood, "Not paid twice after relaunch.")
    }

    func testChallengesNeverChangeTheWeeklyGoalNumbers() async {
        let world = World(start: Cal.date(2026, 1, 4), weeklyTarget: 100)
        defer { world.tearDown() }
        let target = world.store.periodTarget
        for day in 0..<7 { await world.playDay([1, 3, 5].contains(day) ? .tempo(40) : nil) }
        XCTAssertEqual(world.store.challengeStatuses.count, 3)
        XCTAssertEqual(world.store.periodTarget, target)
        let done = world.store.challengeStatuses.filter(\.isDone)
        let paid = done.reduce(0) { $0 + $1.challenge.reward.wood }
        // bonusWood also includes the onboarding starter kit, opened crates, gatherer yield, and daily chores.
        let starter = world.store.settlement.claimedChallenges["starter"]?.wood ?? 0
        let daily = world.store.settlement.claimedChallenges
            .filter { $0.key.hasPrefix("daily:") }
            .reduce(0) { $0 + $1.value.wood }
        let surprise = world.store.settlement.surprises.filter(\.opened).reduce(0) { $0 + $1.kind.payout.wood }
        let gatherers = Int(world.store.settlement.gathererYield.values.reduce(0) { $0 + $1.wood }.rounded())
        XCTAssertEqual(
            world.store.settlement.bonusWood,
            paid + starter + daily + surprise + gatherers,
            "Challenge payouts land in bonus wood without touching the weekly goal."
        )
        XCTAssertEqual(done.filter(\.claimed).count, done.count, "Finished challenges are paid.")
    }

    /// Seven days that finish `challenge` (one big hard day, a lift, and so on).
    private func completingDays(for challenge: SideChallenge) -> [ChallengeDay] {
        switch challenge {
        case .threeDays: return Array(repeating: ChallengeDay(points: 20), count: 3) + Array(repeating: ChallengeDay(), count: 4)
        case .fiveDays: return Array(repeating: ChallengeDay(points: 20), count: 5) + Array(repeating: ChallengeDay(), count: 2)
        case .backToBack: return [ChallengeDay(points: 20), ChallengeDay(points: 20)] + Array(repeating: ChallengeDay(), count: 5)
        case .liftDay: return [ChallengeDay(points: 20, zoneMinutes: ["liftCredit": 30])] + Array(repeating: ChallengeDay(), count: 6)
        case .burst: return [ChallengeDay(points: 30, zoneMinutes: ["zone4": 6])] + Array(repeating: ChallengeDay(), count: 6)
        case .doubleBurst: return Array(repeating: ChallengeDay(points: 30, zoneMinutes: ["zone4": 6]), count: 2) + Array(repeating: ChallengeDay(), count: 5)
        case .bigDay: return [ChallengeDay(points: 60)] + Array(repeating: ChallengeDay(), count: 6)
        case .steadyFire: return Array(repeating: ChallengeDay(points: 20, zoneMinutes: ["zone2": 30]), count: 2) + Array(repeating: ChallengeDay(), count: 5)
        case .hardWeek: return Array(repeating: ChallengeDay(points: 30, zoneMinutes: ["zone5": 10]), count: 2) + Array(repeating: ChallengeDay(), count: 5)
        }
    }
}
