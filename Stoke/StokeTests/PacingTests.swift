import XCTest
@testable import Stoke

/// Early weeks have to show a finished repair, and week six still has to look like a village being rebuilt.
final class PacingTests: XCTestCase {
    private func island(weeks: Int, points: Double) -> HarborState {
        HarborState.compute(
            closedWeeks: (0..<weeks).map { HarborWeek(points: points, met: true, key: 20270000 + $0, target: Int(points * 0.8)) },
            currentWeekPoints: 0, currentWeekMet: false, founder: .builder, playerID: "p"
        )
    }

    func testTheFirstWeekFinishesSomethingAndWeekSixIsStillBeingRebuilt() {
        let week1 = island(weeks: 1, points: 140)
        XCTAssertGreaterThanOrEqual(week1.completedProjects.count, 3, "A first ordinary week should finish a few repairs.")
        XCTAssertLessThan(week1.completedProjects.count, 7)
        XCTAssertEqual(week1.fortress.current?.name, "Timber hall")

        let week4 = island(weeks: 4, points: 140)
        XCTAssertLessThan(week4.repairs, HarborState.repairCount, "Week four is still mending the village.")
        XCTAssertLessThan(week4.fortress.level, 3, "Stone walls wait until the village has had a few weeks.")
        XCTAssertFalse(week4.landmarks.contains { $0.kind == .lighthouse || $0.kind == .harborWall })

        let week6 = island(weeks: 6, points: 180)
        XCTAssertEqual(week6.chapter?.chapter.index ?? -1, 0, "A strong sixth week is still in the first place.")
        XCTAssertLessThan(week6.chapter?.step ?? 0, 8)
        XCTAssertLessThan(week6.fortress.level, 4)

        let week13 = island(weeks: 13, points: 140)
        XCTAssertNotNil(week13.chapter)
        XCTAssertLessThan(week13.fortress.level, 5, "The citadel is a climb of months, not week thirteen.")

        let year = island(weeks: 52, points: 140)
        XCTAssertLessThan(year.completedProjects.count, HarborState.repairCount + 12 * HarborChapter.buildsEach, "A year in, places are still left to build.")
        XCTAssertGreaterThanOrEqual(year.fortress.level, 7)
    }
}
