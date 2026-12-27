import XCTest
@testable import Stoke

/// A big week is a reward. The bar only creeps — never jumps to match what someone just earned.
final class WeekProgressionPolicyTests: XCTestCase {
    func testASpikeWeekOnlyRaisesTheBarALittle() {
        let result = WeekProgression.nextTarget(
            current: 70,
            earned: 220,
            periodTarget: 70,
            dayCount: 7,
            weekNumber: 4,
            previousWeekEarned: 75,
            previousWeekTarget: 68,
            previousWeekMet: true
        )
        XCTAssertEqual(result.target, 73, "About +4%, not a leap toward 220.")
        XCTAssertFalse(result.wasRecalibrated)
    }

    func testWeekOneBlowoutNudgesOnceWithoutMatchingEarned() {
        let result = WeekProgression.nextTarget(
            current: 55,
            earned: 300,
            periodTarget: 55,
            dayCount: 7,
            weekNumber: 1,
            previousWeekEarned: nil,
            previousWeekTarget: nil,
            previousWeekMet: nil
        )
        XCTAssertEqual(result.target, 67) // 55 + max(12, 12% of 55) ≈ 67
        XCTAssertTrue(result.wasRecalibrated)
        XCTAssertLessThan(result.target, 150)
    }

    func testTwoEasyWeeksInARowCatchTheGoalUp() {
        let result = WeekProgression.nextTarget(
            current: 100,
            earned: 160,
            periodTarget: 100,
            dayCount: 7,
            weekNumber: 5,
            previousWeekEarned: 150,
            previousWeekTarget: 95,
            previousWeekMet: true
        )
        XCTAssertEqual(result.target, 115, "One big week is a fluke. Two mean the goal is too low.")
        XCTAssertFalse(result.wasRecalibrated)
    }

    func testABarelyMetWeekStillCreepsUp() {
        let result = WeekProgression.nextTarget(
            current: 80,
            earned: 82,
            periodTarget: 80,
            dayCount: 7,
            weekNumber: 3,
            previousWeekEarned: nil,
            previousWeekTarget: nil,
            previousWeekMet: nil
        )
        XCTAssertEqual(result.target, 82) // +3%
    }

    func testMissedWeekDoesNotChangeTheTargetThroughNextTarget() {
        let result = WeekProgression.nextTarget(
            current: 90,
            earned: 40,
            periodTarget: 90,
            dayCount: 7,
            weekNumber: 2,
            previousWeekEarned: nil,
            previousWeekTarget: nil,
            previousWeekMet: nil
        )
        XCTAssertEqual(result.target, 90)
    }
}
