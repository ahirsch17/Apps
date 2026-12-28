import XCTest
import RealityKit
@testable import Stoke

/// Every building does a job, and the jobs only ever help the player's own stores.
final class HarborWorkTests: XCTestCase {
    private func week(_ points: Double, met: Bool = true, _ key: Int) -> HarborWeek {
        HarborWeek(points: points, met: met, closed: true, key: key)
    }

    private func island(_ weeks: [HarborWeek], now: Double = 0, founder: HarborFounder = .fisher, goal: Double = 100) -> HarborState {
        HarborState.compute(closedWeeks: weeks, currentWeekPoints: now, currentWeekMet: false, currentWeekKey: weeks.count + 1, founder: founder, playerID: "p", currentWeekTarget: goal)
    }

    func testEveryWorkshopHasAJobAndSaysSo() {
        for feature in HarborFeature.allCases {
            XCTAssertFalse(feature.line.isEmpty)
            XCTAssertTrue(feature.line.hasSuffix("."), "\(feature)")
        }
        XCTAssertEqual(Set(HarborFeature.allCases.map(\.line)).count, HarborFeature.allCases.count, "No two do the same thing the same way.")
        for work in HarborWork.allCases {
            XCTAssertGreaterThan(HarborFeature.allCases.filter { $0.work == work }.count, 5, "\(work)")
        }
        // A place never offers four of the same thing.
        for place in HarborChapter.all { XCTAssertGreaterThan(Set(place.features.map(\.work)).count, 1, place.name) }
    }

    func testJobsAddUpToALimit() {
        var works = HarborWorks()
        XCTAssertEqual(works.share(.feeds), 0)
        works.add(.feeds)
        XCTAssertEqual(works.share(.feeds), 0.02, accuracy: 0.0001)
        for _ in 0..<50 { works.add(.feeds) }
        XCTAssertEqual(works.share(.feeds), 0.24, accuracy: 0.0001)
        XCTAssertEqual(works.share(.guards), 0)
    }

    func testBuildingsAreCountedAsTheyGoUp() {
        let harbor = island((1...30).map { week(120, $0) })
        var expected = HarborWorks()
        for project in harbor.completedProjects { if let work = project.feature?.work ?? project.kind.work { expected.add(work) } }
        XCTAssertFalse(expected.isEmpty)
        XCTAssertEqual(harbor.economy.works, expected)
    }

    func testFarmsBringInMoreThanTheCatch() {
        let harbor = island((1...30).map { week(120, $0) }, now: 140, goal: 100)
        XCTAssertGreaterThan(harbor.economy.grown, 0)
        XCTAssertGreaterThan(harbor.economy.works[.feeds], 0)
        XCTAssertEqual(island([], now: 20).economy.grown, 0, "Nothing's built in the first points.")
        // Only once the week's goal is met. A light week gets nothing extra.
        XCTAssertEqual(island((1...30).map { week(120, $0) }, now: 40, goal: 100).economy.grown, 0)
    }

    func testLaterTowersKeepCuttingWhatSharksTake() {
        let factors = (0...HarborDefenses.Kind.allCases.count).map(HarborDefenses.loss)
        for (a, b) in zip(factors, factors.dropFirst()) { XCTAssertLessThan(b, a) }
        XCTAssertEqual(HarborDefenses.thresholds.count, HarborDefenses.Kind.allCases.count)
        XCTAssertEqual(HarborDefenses.lossFactor.count, HarborDefenses.Kind.allCases.count + 1)
        XCTAssertEqual(HarborDefenses.loss(99), factors.last)
    }

    // MARK: On the island

    func testPeopleCarryWhatTheWorkshopsMakeAndSomeAreChildren() {
        let layout = HarborLayout.make(island((1...30).map { week(120, $0) }, now: 60))
        XCTAssertGreaterThan(layout.workers.filter { $0.stops.count > 1 }.count, 3)
        XCTAssertGreaterThan(layout.workers.filter { $0.task != nil }.count, 3)
        XCTAssertTrue(layout.workers.contains(where: \.isChild))
        for child in layout.workers where child.isChild { XCTAssertTrue(child.stops.isEmpty && child.role == nil, "Children play, they don't work.") }
        XCTAssertLessThanOrEqual(layout.workers.count, HarborLayout.maxVillagersShown)
    }

    func testNobodyWorksAtABoardedUpBuilding() {
        // Two good months, then hardly anything.
        let weeks = (1...12).map { week(120, $0) } + (13...22).map { week(8, met: false, $0) }
        let layout = HarborLayout.make(island(weeks))
        let shut = layout.placements.filter(\.closed)
        XCTAssertFalse(shut.isEmpty)
        for worker in layout.workers where worker.task != nil {
            guard let at = worker.facing else { return XCTFail("Someone minding a workshop looks at it.") }
            XCTAssertFalse(shut.contains { abs($0.position.x - at.x) < 0.01 && abs($0.position.z - at.y) < 0.01 })
        }
    }

    @MainActor
    func testEveryVillagerHasArmsAndLegsThatMove() {
        for index in 0..<HarborLayout.maxVillagersShown {
            for child in [false, true] {
                let villager = HarborModels.villager(index, child: child)
                for part in ["leg-l", "leg-r", "arm-l", "arm-r"] { XCTAssertNotNil(villager.findEntity(named: part), part) }
                XCTAssertGreaterThan(villager.visualBounds(relativeTo: nil).min.y, -0.01, "Feet on the ground.")
            }
        }
    }

    @MainActor
    func testEveryPlaceHasItsOwnHomeAndEveryLevelIsTaller() {
        let citadel = HarborModels.fortress(level: 5, site: .init(seed: "fortress")).visualBounds(relativeTo: nil).max.y * HarborLayout.fortressScale
        for place in HarborChapter.all {
            let heights = (1...HarborState.maxHomeLevel).map { level -> Float in
                let box = HarborModels.placeHome(place.roof, level: level, site: .init(seed: "a")).visualBounds(relativeTo: nil)
                let width = HarborSceneView.Coordinator.width(.home(level: level, roof: place.roof)) ?? 0
                return box.max.y * min(max(width / max(box.extents.x, box.extents.z), 0.6), 1.5)
            }
            for (a, b) in zip(heights, heights.dropFirst()) { XCTAssertGreaterThan(b, a * 1.12, "\(place.name): \(heights)") }
            XCTAssertLessThan(heights.last!, citadel, "\(place.name): \(heights), citadel \(citadel)")
        }
    }
}
