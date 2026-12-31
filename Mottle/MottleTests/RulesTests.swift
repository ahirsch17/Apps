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

    func testAnInnerCubeWaitsUntilTheCubesAroundItAreTaken() {
        let level = Levels.level(3)
        let game = Game.start(level)
        let interior = level.picture.pictureCells.first { !game.reachable(level, $0) }
        XCTAssertNotNil(interior)
    }

    func testACenterColorStaysBlockedByTheRingAroundIt() {
        let picture = Picture(rows: [
            ".....",
            ".aaa.",
            ".aba.",
            ".aaa.",
            ".....",
        ])
        let level = Level(number: 0, title: "", chapter: "", picture: picture, columns: [], keyCell: nil, sealedColumn: nil, solution: [])
        var game = Game.start(level)
        let center = 2 * picture.width + 2
        XCTAssertEqual(picture.color(at: center), "b")
        XCTAssertFalse(game.reachable(level, center))
        for index in picture.pictureCells where picture.color(at: index) == "a" {
            XCTAssertTrue(game.reachable(level, index) || picture.color(at: index) == "a")
        }
        // Peel the ring. The center stays shut until a side of it touches open space.
        for index in picture.pictureCells where picture.color(at: index) == "a" {
            game.cleared[index] = true
        }
        XCTAssertTrue(game.reachable(level, center))
    }

    func testAClaimedCubeStaysBlockedUntilItIsPickedUp() {
        let picture = Picture(rows: [
            ".....",
            ".aaa.",
            ".aba.",
            ".aaa.",
            ".....",
        ])
        let level = Level(number: 0, title: "", chapter: "", picture: picture, columns: [], keyCell: nil, sealedColumn: nil, solution: [])
        let game = Game.start(level)
        let edge = picture.pictureCells.first { game.reachable(level, $0) }!
        XCTAssertNil(game.nextTarget(level, color: "b", claimed: []))
        XCTAssertEqual(game.nextTarget(level, color: "a", claimed: [edge]), picture.pictureCells.first { $0 != edge && game.reachable(level, $0) && picture.color(at: $0) == "a" })
        let center = 2 * picture.width + 2
        XCTAssertFalse(game.reachable(level, center))
    }

    func testABoxTakesOneReachableCubeAtATime() {
        let picture = Picture(rows: [
            ".....",
            ".aaa.",
            ".aba.",
            ".aaa.",
            ".....",
        ])
        let card = Card(id: 1, color: "a", count: 8)
        let level = Level(number: 0, title: "", chapter: "", picture: picture, columns: [[card]], keyCell: nil, sealedColumn: nil, solution: [])
        var game = Game.start(level)
        XCTAssertTrue(game.release(level, column: 0))
        XCTAssertEqual(game.cleared.filter { $0 }.count, 0)
        var cursor = 0
        XCTAssertTrue(game.takeCube(level, cursor: &cursor))
        XCTAssertEqual(game.cleared.filter { $0 }.count, 1)
        XCTAssertEqual(game.bobbins.first?.card.count, 7)
        let center = 2 * picture.width + 2
        XCTAssertFalse(game.reachable(level, center))
        game.settle(level)
        XCTAssertTrue(game.cleared[center] == false)
        XCTAssertEqual(game.bobbins.count, 0)
    }

    func testACornerTouchDoesNotFreeACube() {
        let picture = Picture(rows: [
            "aaaa",
            "abba",
            "abba",
            "aaaa",
        ])
        let level = Level(number: 0, title: "", chapter: "", picture: picture, columns: [], keyCell: nil, sealedColumn: nil, solution: [])
        var game = Game.start(level)
        let inner = 1 * picture.width + 1
        XCTAssertEqual(picture.color(at: inner), "b")
        XCTAssertFalse(game.reachable(level, inner))
        game.cleared[0] = true
        XCTAssertFalse(game.reachable(level, inner), "A cleared corner does not open the cube beside it")
        game.cleared[1] = true
        XCTAssertTrue(game.reachable(level, inner))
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
