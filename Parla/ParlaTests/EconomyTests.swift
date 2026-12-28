import XCTest
@testable import Parla

final class EconomyTests: StoreTestCase {
    private func item(_ id: String) -> HomeUpgrade { HomeCatalog.upgrade(id)! }

    func testBuyingAnUpgrade() {
        let store = makeStore()
        let bulb = item("bulb")
        XCTAssertEqual(store.buyUpgrade(bulb), .tooPoor)
        store.life.money = bulb.cost + 5
        XCTAssertEqual(store.buyUpgrade(bulb), .bought)
        XCTAssertEqual(store.life.money, 5)
        XCTAssertTrue(store.life.owns("bulb"))
        XCTAssertEqual(store.buyUpgrade(bulb), .alreadyOwned)
        XCTAssertEqual(store.life.money, 5)
        XCTAssertTrue(makeStore().life.owns("bulb"))
    }

    func testUpgradesForBiggerHomesAreLocked() {
        let store = makeStore()
        store.life.money = 10_000
        XCTAssertEqual(store.buyUpgrade(item("sofa")), .locked)
        XCTAssertEqual(store.life.money, 10_000)
    }

    func testMovingUpNeedsFixesAndMoney() {
        let store = makeStore()
        store.life.money = 1_000
        XCTAssertFalse(store.upgradeHome())
        for fix in store.life.fixItems { XCTAssertEqual(store.buyUpgrade(fix), .bought) }
        XCTAssertTrue(store.life.fixedUp)
        store.life.money = HomeTier.studio.cost - 1
        XCTAssertFalse(store.upgradeHome())
        store.life.money = HomeTier.studio.cost
        XCTAssertTrue(store.upgradeHome())
        XCTAssertEqual(store.life.homeTier, .studio)
        XCTAssertEqual(store.life.money, 0)
    }

    func testPaintIsPaidOnce() {
        let store = makeStore()
        let sage = HomeCatalog.paints.first { $0.id == "sage" }!
        XCTAssertEqual(store.choosePaint(sage), .tooPoor)
        store.life.money = sage.cost
        XCTAssertEqual(store.choosePaint(sage), .bought)
        XCTAssertEqual(store.choosePaint(sage), .bought)
        XCTAssertEqual(store.life.money, 0)
        XCTAssertEqual(store.life.activePaint, "sage")
    }

    func testChapterRewards() throws {
        let store = makeStore()
        let chapter = try XCTUnwrap(store.currentChapter)
        let first = try XCTUnwrap(store.collectReward(chapter: chapter, chapterIndex: 0, turns: [], firstTry: true, recallBeatIDs: []))
        XCTAssertGreaterThan(first.total, 0)
        XCTAssertEqual(store.life.money, first.total)
        let again = try XCTUnwrap(store.collectReward(chapter: chapter, chapterIndex: 0, turns: [], firstTry: true, recallBeatIDs: []))
        XCTAssertLessThanOrEqual(again.total, first.total)
        XCTAssertEqual(store.life.reviewsDone, 1)
    }

    func testDecisionAppliesOnce() throws {
        let store = makeStore()
        let decision = try XCTUnwrap(LifeCatalog.decisions(for: .spanish).first)
        let option = decision.options[0]
        XCTAssertTrue(store.applyDecision(decision, option: option))
        XCTAssertEqual(store.life.money, option.money)
        XCTAssertFalse(store.applyDecision(decision, option: option))
        XCTAssertEqual(store.life.money, option.money)
    }

    func testDailyReadingNeedsLibraryAndPaysOnce() {
        let store = makeStore()
        XCTAssertNil(store.claimDailyReading())
        store.life.money = 100
        store.buyUpgrade(item("shelf"))
        XCTAssertEqual(store.claimDailyReading(), 10)
        XCTAssertNil(store.claimDailyReading())
    }

    func testCatalogIsConsistent() {
        let ids = HomeCatalog.upgrades.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count)
        for tier in HomeTier.allCases {
            for id in tier.fixList {
                XCTAssertNotNil(HomeCatalog.upgrade(id), id)
                XCTAssertLessThanOrEqual(HomeCatalog.upgrade(id)!.minTier, tier, id)
            }
        }
        Locations.activeLanguage = .korean
        XCTAssertFalse(Money.fill("+€4 on every clear").contains("€"))
    }
}
