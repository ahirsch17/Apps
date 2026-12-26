import XCTest
@testable import Stoke

final class EmberFlameScaleTests: XCTestCase {
    func testNoPointsMeansNoFlame() {
        XCTAssertNil(EmberFlameScale.flameSize(points: 0))
        XCTAssertNil(EmberFlameScale.flameSize(points: 0.4))
    }

    func testFlameGrowsWithPointsAndCaps() {
        let small = try! XCTUnwrap(EmberFlameScale.flameSize(points: 5, periodTarget: 70))
        let medium = try! XCTUnwrap(EmberFlameScale.flameSize(points: 25, periodTarget: 70))
        let huge = try! XCTUnwrap(EmberFlameScale.flameSize(points: 95, periodTarget: 70))
        let alsoHuge = try! XCTUnwrap(EmberFlameScale.flameSize(points: 200, periodTarget: 70))

        XCTAssertLessThan(small, medium)
        XCTAssertLessThan(medium, huge)
        XCTAssertEqual(huge, EmberFlameScale.maxFlame)
        XCTAssertEqual(alsoHuge, EmberFlameScale.maxFlame)
        XCTAssertGreaterThanOrEqual(small, EmberFlameScale.minFlame)
    }

    func testAWeekSizedDayHitsMaxFlame() {
        // 75% of a 70-pt week ≈ 52.5 → full blaze threshold.
        let size = try! XCTUnwrap(EmberFlameScale.flameSize(points: 53, periodTarget: 70))
        XCTAssertEqual(size, EmberFlameScale.maxFlame)
    }
}
