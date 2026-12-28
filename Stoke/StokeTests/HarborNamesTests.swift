import RealityKit
import XCTest
@testable import Stoke

/// Tapping a building says what it is, so everything someone would tap needs a name.
@MainActor
final class HarborNamesTests: XCTestCase {
    private func island(_ count: Int, points: Double = 165, now: Double = 20, founder: HarborFounder?) -> HarborState {
        let weeks = (0..<count).map { HarborWeek(points: points, met: $0 % 5 != 4, key: $0 + 1, target: 150) }
        return HarborState.compute(closedWeeks: weeks, currentWeekPoints: now, currentWeekMet: false, currentWeekKey: count + 1, founder: founder, playerID: "p", currentWeekTarget: 150)
    }

    func testEverythingBuiltHasAName() {
        for founder in [nil] + HarborFounder.allCases {
            for count in [0, 1, 3, 8, 20, 45, 90] {
                let state = island(count, founder: founder), layout = HarborLayout.make(state)
                for placement in layout.placements {
                    switch placement.item {
                    case .wall, .plot, .crate, .islet, .wreckHull, .wreckage, .campfire, .leanTo, .fishingSpot, .raftFrame, .ruinedLandmark: continue
                    default:
                        let label = state.label(for: placement)
                        XCTAssertNotNil(label, "week \(count): \(placement.id)")
                        XCTAssertFalse(label?.title.isEmpty ?? true, placement.id)
                    }
                }
                for boat in layout.boats { XCTAssertNotNil(state.label(forBoat: boat.index), "boat \(boat.index)") }
                XCTAssertNil(state.label(forBoat: layout.boats.count))
            }
        }
    }

    func testANameBelongsToTheBuildingOnThatPlot() {
        let state = island(45, founder: .fisher)
        var seen = 0
        for placement in HarborLayout.make(state).placements {
            guard case .feature(let feature) = placement.item else { continue }
            XCTAssertTrue(state.label(for: placement)?.title.hasPrefix(feature.name) == true, "\(feature)")
            seen += 1
        }
        XCTAssertGreaterThan(seen, 10)
    }

    func testATapFindsTheBoxItGoesThrough() {
        let box = BoundingBox(min: [-1, 0, -1], max: [1, 2, 1])
        func reach(_ from: SIMD3<Float>, _ way: SIMD3<Float>) -> Float? { HarborSceneView.Coordinator.reach(of: box, from: from, along: way) }
        XCTAssertEqual(try XCTUnwrap(reach([0, 1, 5], [0, 0, -1])), 4, accuracy: 1e-5)
        XCTAssertEqual(try XCTUnwrap(reach([0, 1, 0], [0, 0, -1])), 0, accuracy: 1e-5)
        XCTAssertNil(reach([3, 1, 5], [0, 0, -1]), "Past the side.")
        XCTAssertNil(reach([0, 1, 5], [0, 0, 1]), "Behind the camera.")
    }
}
