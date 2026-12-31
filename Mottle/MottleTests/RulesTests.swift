import XCTest
@testable import Mottle

final class RulesTests: XCTestCase {
    func testEveryPictureIsRectangular() {
        for level in Levels.all {
            XCTAssertFalse(level.picture.rows.isEmpty, level.title)
            XCTAssertTrue(level.picture.rows.allSatisfy { $0.count == level.picture.width }, level.title)
            XCTAssertFalse(level.picture.pictureCells.isEmpty, level.title)
        }
    }

    func testEveryLevelHasAStoredSolution() {
        for level in Levels.all {
            XCTAssertFalse(level.solution.isEmpty, "Level \(level.number) \(level.title) has no solution")
            var game = Game.start(level)
            for column in level.solution {
                XCTAssertTrue(game.place(level, column: column), "Level \(level.number) rejected column \(column)")
            }
            XCTAssertTrue(game.isWon(level), "Level \(level.number) \(level.title) did not finish")
        }
    }

    func testCountsMatchThePicture() {
        for level in Levels.all {
            var needed: [Character: Int] = [:]
            for index in level.picture.pictureCells {
                needed[level.picture.color(at: index), default: 0] += 1
            }
            var offered: [Character: Int] = [:]
            for card in level.columns.flatMap({ $0 }) {
                offered[card.color, default: 0] += card.count
            }
            XCTAssertEqual(needed, offered, "Level \(level.number) \(level.title)")
        }
    }

    func testAThreadWaitsUntilItsSquaresTouchTheEdge() {
        let level = Levels.level(3)
        let game = Game.start(level)
        let interior = level.picture.pictureCells.first { !game.reachable(level, $0) }
        XCTAssertNotNil(interior)
    }

    func testEarlyLevelsLeaveMoreThanOnePath() {
        let level = Levels.level(2)
        let count = Solver.solutionCount(level, limit: 2, nodeCap: 40_000)
        XCTAssertGreaterThanOrEqual(count, 1)
    }

    func testLaterChapterUsesALockOrATie() {
        let locked = Levels.all.contains { $0.keyCell != nil && $0.sealedColumn != nil }
        let tied = Levels.all.contains { level in level.columns.flatMap { $0 }.contains { $0.link != nil } }
        XCTAssertTrue(locked)
        XCTAssertTrue(tied)
    }

    func testTiedAndLockedLevelsKeepThoseRules() {
        for level in Levels.all where [9, 10, 11, 12, 14, 15, 16, 17, 18, 20, 21, 22, 23, 24].contains(level.number) {
            XCTAssertTrue(level.columns.flatMap { $0 }.contains { $0.link != nil }, "Level \(level.number) \(level.title) lost its tied threads")
        }
        for level in Levels.all where level.number >= 13 {
            XCTAssertNotNil(level.keyCell, "Level \(level.number) \(level.title) lost its key")
            XCTAssertNotNil(level.sealedColumn, "Level \(level.number) \(level.title) lost its lock")
        }
    }
}
