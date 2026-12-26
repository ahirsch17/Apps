import XCTest
@testable import Stoke

@MainActor
final class LivingCampTests: XCTestCase {
    private let day = Cal.cal.startOfDay(for: Cal.date(2026, 1, 7))

    private func fresh() -> (SettlementStore, UserDefaults, String) {
        let suite = "stoke.tests.living.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        return (SettlementStore(defaults: defaults), defaults, suite)
    }

    func testCampStagesClimbWithLevelAndBuildings() {
        XCTAssertEqual(CampStage.of(campLevel: 1, buildingsStanding: 0), .camp)
        XCTAssertEqual(CampStage.of(campLevel: 2, buildingsStanding: 2), .outpost)
        XCTAssertEqual(CampStage.of(campLevel: 4, buildingsStanding: 5), .village)
        XCTAssertLessThan(CampStage.camp, .outpost)
        XCTAssertLessThan(CampStage.outpost, .village)
    }

    func testHardEffortMintsaForgeLeaningChestOncePerDay() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        let first = camp.settleSurprises(
            weekStart: day, today: day, easyMinutes: 5, hardMinutes: 14, weekPoints: 20
        )
        XCTAssertEqual(first.count, 1)
        XCTAssertEqual(first[0].source, .hardSession)
        XCTAssertTrue([LootKind.forgeScrap, .emberTorch, .rareMap].contains(first[0].kind))

        let again = camp.settleSurprises(
            weekStart: day, today: day, easyMinutes: 5, hardMinutes: 40, weekPoints: 20
        )
        XCTAssertTrue(again.isEmpty, "One heat chest per day.")
    }

    func testSteadyEffortMintsAGardenLeaningSatchel() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        let drops = camp.settleSurprises(
            weekStart: day, today: day, easyMinutes: 40, hardMinutes: 0, weekPoints: 10
        )
        XCTAssertEqual(drops.count, 1)
        XCTAssertEqual(drops[0].source, .steadySession)
        XCTAssertTrue([LootKind.seedPouch, .softWool, .rareMap].contains(drops[0].kind))
    }

    func testWeeklyCrateAppearsAfterEnoughWeekPoints() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        XCTAssertTrue(
            camp.settleSurprises(weekStart: day, today: day, easyMinutes: 0, hardMinutes: 0, weekPoints: 10).isEmpty
        )
        let drops = camp.settleSurprises(
            weekStart: day, today: day, easyMinutes: 0, hardMinutes: 0, weekPoints: 45
        )
        XCTAssertEqual(drops.map(\.source), [.weekCrate])
    }

    func testOpeningASurprisePaysOnceAndSurvivesRelaunch() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        let drops = camp.settleSurprises(
            weekStart: day, today: day, easyMinutes: 0, hardMinutes: 15, weekPoints: 0
        )
        let drop = try! XCTUnwrap(drops.first)
        XCTAssertEqual(camp.woodOnHand, 0)
        XCTAssertNotNil(camp.openSurprise(drop.id))
        XCTAssertEqual(camp.woodOnHand, drop.kind.payout.wood)
        XCTAssertEqual(camp.stoneOnHand, drop.kind.payout.stone)
        XCTAssertNil(camp.openSurprise(drop.id), "Already open.")

        let reloaded = SettlementStore(defaults: d)
        XCTAssertEqual(reloaded.woodOnHand, drop.kind.payout.wood)
        XCTAssertEqual(reloaded.surprises.first?.opened, true)
    }

    func testVisitorFindIsOncePerFriendPerWeek() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        XCTAssertNotNil(camp.visitorFind(friendID: "alex", weekStart: day, now: day))
        XCTAssertNil(camp.visitorFind(friendID: "alex", weekStart: day, now: day))
        XCTAssertNotNil(camp.visitorFind(friendID: "sam", weekStart: day, now: day))
    }

    func testExistingShelterBannerPalisadeSurviveNewLivingCampFields() {
        let (_, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        d.set(["shelter"], forKey: "settlement.built")
        d.set([1, 1], forKey: "settlement.levels")
        d.set(["palisade": 1, "banner": 1], forKey: "settlement.extras")
        let camp = SettlementStore(defaults: d)
        XCTAssertEqual(camp.built, [.shelter])
        XCTAssertEqual(camp.level(of: .palisade), 1)
        XCTAssertEqual(camp.level(of: .banner), 1)
        XCTAssertEqual(camp.look.stage, .camp)
        XCTAssertTrue(camp.surprises.isEmpty)
    }

    func testLootPoolsLeanWithEffortType() {
        var hardForge = 0
        var steadyGarden = 0
        for i in UInt64(1)...80 {
            let hard = SurpriseRules.loot(for: .hardSession, easyMinutes: 0, hardMinutes: 15, seed: i)
            if hard == .forgeScrap || hard == .emberTorch { hardForge += 1 }
            let steady = SurpriseRules.loot(for: .steadySession, easyMinutes: 40, hardMinutes: 0, seed: i)
            if steady == .seedPouch || steady == .softWool { steadyGarden += 1 }
        }
        XCTAssertGreaterThan(hardForge, 50)
        XCTAssertGreaterThan(steadyGarden, 50)
    }

    func testFamilySnapshotCarriesCampForAVisit() {
        let snap = FamilySnapshot(
            id: "x", name: "Alex", percent: 80, earned: 80, target: 100, streak: 2, weekNumber: 3,
            weekEnd: day.timeIntervalSince1970, litDays: 3, days: 7, buildings: 1, sentAt: day.timeIntervalSince1970,
            campKinds: ["campfire", "shelter"], campLevels: [2, 1], palisade: 1, banner: 1, stage: "outpost"
        )
        let url = try! XCTUnwrap(FamilyLink.url(for: snap))
        let roundTrip = try! XCTUnwrap(FamilyLink.snapshot(from: url))
        XCTAssertEqual(roundTrip.campKinds, ["campfire", "shelter"])
        XCTAssertEqual(roundTrip.palisade, 1)
        XCTAssertEqual(roundTrip.stage, "outpost")
    }

    func testGatherersNeedPalisadeBeforeYieldLands() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        // Enough wood for shelter (30) + palisade (12).
        camp.recordHauls([day: DailyHaul(wood: 45, stone: 10)])
        camp.grantWeekPermit(periodEnd: day)
        XCTAssertEqual(camp.buildNext(), .shelter)
        XCTAssertEqual(camp.benefits.helpers, 1)
        XCTAssertEqual(camp.benefits.security, 0)
        let none = camp.claimGathererYield(days: [day])
        XCTAssertEqual(none.wood, 0)
        XCTAssertEqual(none.stone, 0)

        XCTAssertTrue(camp.upgrade(.extra(.palisade)))
        let paid = camp.claimGathererYield(days: [day])
        XCTAssertGreaterThan(paid.wood, 0, "Fence lets gatherers leave supplies.")
        XCTAssertEqual(camp.woodOnHand > 0, true)
    }

    func testStrongerFenceCanRaiseAlreadyClaimedYield() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        let yesterday = Cal.cal.date(byAdding: .day, value: -1, to: day)!
        camp.recordHauls([
            yesterday: DailyHaul(wood: 45, stone: 30),
            day: DailyHaul(wood: 45, stone: 30),
        ])
        camp.grantWeekPermit(periodEnd: day)
        XCTAssertEqual(camp.buildNext(), .shelter)
        XCTAssertTrue(camp.upgrade(.extra(.palisade))) // L1 = 40%
        _ = camp.claimGathererYield(days: [day])
        let key = SettlementStore.dayKey(for: day)
        let afterL1 = camp.gathererYield[key]?.wood ?? 0
        XCTAssertGreaterThan(afterL1, 0)
        XCTAssertTrue(camp.upgrade(.extra(.palisade))) // L2 = 60%
        _ = camp.claimGathererYield(days: [day])
        let afterL2 = camp.gathererYield[key]?.wood ?? 0
        XCTAssertGreaterThan(afterL2, afterL1, "Better fence raises the take for today.")
    }

    func testCampBenefitsPayoffCopyMentionsGatherers() {
        XCTAssertTrue(CampBenefits.payoff(kind: .shelter, toLevel: 1).localizedCaseInsensitiveContains("gatherer"))
        XCTAssertTrue(CampBenefits.payoff(extra: .palisade, toLevel: 1).localizedCaseInsensitiveContains("supplies"))
    }

    func testStarterKitLetsEmptyCampBuildShelterImmediately() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        XCTAssertTrue(camp.grantStarterKitIfNeeded())
        XCTAssertEqual(camp.permits, 1)
        XCTAssertGreaterThanOrEqual(camp.woodOnHand, 30)
        XCTAssertEqual(camp.buildNext(), .shelter)
        XCTAssertFalse(camp.grantStarterKitIfNeeded(), "Only once.")
        XCTAssertEqual(camp.built, [.shelter])
    }

    func testStarterKitDoesNotWipeExistingShelterOrFence() {
        let (_, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        d.set(["shelter"], forKey: "settlement.built")
        d.set([1, 1], forKey: "settlement.levels")
        d.set(["palisade": 2], forKey: "settlement.extras")
        let camp = SettlementStore(defaults: d)
        XCTAssertFalse(camp.grantStarterKitIfNeeded())
        XCTAssertEqual(camp.built, [.shelter])
        XCTAssertEqual(camp.level(of: .palisade), 2)
        XCTAssertEqual(camp.permits, 0)
    }

    func testCampQuestPointsNewPlayerAtMovementOrGather() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        _ = camp.grantStarterKitIfNeeded()
        let quest = CampQuest.next(camp: camp, weekPoints: 0, periodTarget: 100, todayPoints: 0)
        // Shore is lit with a starter roof — next prompt is move or gather, never a deleted buildShelter case.
        switch quest {
        case .takeAWalk, .gatherToward, .campRising, .visitCamp:
            break
        default:
            XCTFail("Unexpected quest after starter kit: \(quest)")
        }
    }

    func testDailyChorePaysOncePerDayAfterMovement() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        XCTAssertNil(camp.claimDailyChoreIfDue(todayPoints: 0, now: day))
        let first = try! XCTUnwrap(camp.claimDailyChoreIfDue(todayPoints: 3, now: day))
        XCTAssertGreaterThan(first.wood, 0)
        XCTAssertNil(camp.claimDailyChoreIfDue(todayPoints: 10, now: day), "Once per day.")
        let tomorrow = Cal.cal.date(byAdding: .day, value: 1, to: day)!
        XCTAssertNotNil(camp.claimDailyChoreIfDue(todayPoints: 2, now: tomorrow))
    }

    func testWeekMetCelebrationQuestSurfacesBuild() {
        let (camp, d, s) = fresh(); defer { d.removePersistentDomain(forName: s) }
        camp.recordHauls([day: DailyHaul(wood: 45, stone: 20)])
        camp.grantWeekPermit(periodEnd: day)
        XCTAssertTrue(camp.weekMetNeedsCelebrate)
        let quest = CampQuest.next(camp: camp, weekPoints: 100, periodTarget: 100, todayPoints: 5)
        XCTAssertEqual(quest, .weekGoalMet(.shelter))
    }
}
