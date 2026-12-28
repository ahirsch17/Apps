import RealityKit
import simd
import XCTest
@testable import Stoke

@MainActor
final class FortressTests: XCTestCase {
    private func week(_ points: Double, _ n: Int) -> HarborWeek { HarborWeek(points: points, met: true, key: 20_260_100 + n, target: 100) }

    // MARK: Leveling

    func testEveryLevelIsALongerClimbThanTheLast() {
        let points = HarborFortress.levels.map(\.points)
        let climbs = zip(points, [0] + points).map { $0 - $1 }
        for (a, b) in zip(climbs, climbs.dropFirst()) { XCTAssertGreaterThan(b, a) }
        XCTAssertEqual(HarborFortress.level(for: 39.9), 0)
        for (k, need) in points.enumerated() {
            XCTAssertEqual(HarborFortress.level(for: need), k + 1)
            XCTAssertEqual(HarborFortress.level(for: need - 0.1), k)
        }
    }

    func testProgressAlwaysPointsAtTheNextLevel() {
        for p in stride(from: 0.0, through: 9000, by: 11) {
            let fortress = HarborFortress(points: p)
            XCTAssertTrue((0...1).contains(fortress.fraction))
            if let next = fortress.next {
                XCTAssertGreaterThan(fortress.pointsToGo, 0)
                XCTAssertGreaterThanOrEqual(p + Double(fortress.pointsToGo), next.points)
            } else {
                XCTAssertGreaterThanOrEqual(p, 8000)
                XCTAssertEqual(fortress.fraction, 1)
            }
        }
    }

    func testALevelSomeoneWatchedGoUpNeverComesDown() {
        let corrected = HarborFortress(points: 790, reached: 4)
        XCTAssertEqual(corrected.level, 4)
        XCTAssertEqual(corrected.next?.name, "Citadel")
        XCTAssertEqual(corrected.fraction, 0)
        XCTAssertEqual(HarborFortress(points: 9999, reached: 99).level, HarborFortress.levels.count)
    }

    func testTheWeekLogRaisesIt() {
        let harbor = HarborState.compute(closedWeeks: (0..<5).map { week(150, $0) }, currentWeekPoints: 60, currentWeekMet: false)
        XCTAssertEqual(harbor.fortress.points, 810, accuracy: 0.01)
        XCTAssertEqual(harbor.fortress.current?.name, "Timber fort")
        XCTAssertTrue(harbor.milestones(weekPoints: 60, target: 100, limit: 60).contains { $0.name == "Fortress: stone hall" && abs($0.at - 90) < 0.01 })
    }

    // MARK: Watching it land

    func testANewLevelWaitsToBeWatchedOnceAndSurvivesARelaunch() async {
        let world = World(start: Cal.date(2026, 1, 7))
        defer { world.tearDown() }
        await world.playDay(.tempo(30))
        XCTAssertTrue(world.store.fortressRevealPending)
        XCTAssertEqual(world.store.harbor.fortress.level, 1)
        XCTAssertEqual(world.store.islandOnShow.fortress.shown, 0, "The ruin stays until they're there to see it go.")

        world.store.markFortressRevealed()
        XCTAssertFalse(world.store.fortressRevealPending)
        XCTAssertEqual(world.store.islandOnShow.fortress.shown, 1)

        world.relaunch()
        await world.openApp()
        XCTAssertFalse(world.store.fortressRevealPending)
        XCTAssertEqual(world.store.islandOnShow.fortress.shown, 1)
    }

    func testSomeoneWithMonthsOfHistoryGetsTheirWholeFortressAtOnce() async {
        let world = World(start: Cal.date(2026, 1, 7))
        defer { world.tearDown() }
        for _ in 0..<6 { await world.playWeek([.tempo(40), nil, .easy(30), nil, .tempo(40), nil, nil]) }
        await world.openApp()
        let level = world.store.harbor.fortress.level
        XCTAssertGreaterThanOrEqual(level, 2)
        XCTAssertEqual(world.store.islandOnShow.fortress.shown, 0)
        world.store.markFortressRevealed()
        XCTAssertEqual(world.store.islandOnShow.fortress.shown, level)
        XCTAssertFalse(world.store.fortressRevealPending)
    }

    // MARK: How it looks

    private func size(_ level: Int) -> BoundingBox { HarborModels.fortress(level: level, site: .init(seed: "fortress")).visualBounds(relativeTo: nil) }

    func testEveryLevelIsTallerAndTheCitadelIsTheTallestThingInTheVillage() {
        let heights = (0...HarborFortress.levels.count).map { size($0).max.y }
        for (a, b) in zip(heights, heights.dropFirst()) { XCTAssertGreaterThan(b, a + 0.05, "\(heights)") }
        let landmarks: [HarborLandmark.Kind] = [.lighthouse, .watchtower, .boatyard, .marketHall, .smokehouse, .windmill, .bellTower, .townSquare]
        let tallest = landmarks.map { HarborModels.landmark($0, site: .init(seed: "x")).visualBounds(relativeTo: nil).max.y }.max()!
        XCTAssertGreaterThan(heights[5], tallest)
    }

    func testItFitsItsPlotAtEveryLevel() {
        for level in 0...HarborFortress.levels.count {
            let box = size(level)
            for reach in [box.max.x, -box.min.x, box.max.z, -box.min.z] { XCTAssertLessThan(reach * HarborLayout.fortressScale, HarborPlan.plazaHalf - 0.1, "Level \(level)") }
        }
    }

    // MARK: Where it stands

    func testNothingElseStandsInItsPlace() {
        for spot in HarborLayout.landSlots + HarborLayout.landmarkSlots { XCTAssertGreaterThan(simd_distance(spot, HarborLayout.fortressSpot), 0.8) }
        XCTAssertEqual(HarborKeepsakes.mainSpots.count, HarborKeepsakes.mainSpotCount)
        for spot in HarborKeepsakes.mainSpots { XCTAssertGreaterThanOrEqual(simd_distance(spot, HarborLayout.fortressSpot), HarborLayout.fortressRadius) }
    }

    func testNobodyStandsInItOrWalksThroughIt() {
        for founder in HarborFounder.allCases {
            for weeks in [0, 1, 3, 8, 30] {
                let layout = HarborLayout.make(HarborState.compute(closedWeeks: (0..<weeks).map { week(150, $0) }, currentWeekPoints: 20, currentWeekMet: false, founder: founder))
                XCTAssertEqual(layout.placements.filter { $0.id == "fortress" }.count, 1)
                for p in layout.walkSpots { XCTAssertGreaterThanOrEqual(simd_distance(SIMD2(p.x, p.z), HarborLayout.fortressSpot), HarborLayout.fortressRadius) }
                for worker in layout.workers where worker.stops.count == 2 {
                    XCTAssertFalse(HarborLayout.crossesFortress([worker.stops[0].x, worker.stops[0].z], [worker.stops[1].x, worker.stops[1].z]), "\(founder) week \(weeks)")
                }
            }
        }
    }
}
