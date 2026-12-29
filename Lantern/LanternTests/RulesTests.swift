import XCTest
@testable import Lantern

final class RulesTests: XCTestCase {
    private func table(_ count: Int = 5) -> Game {
        Rules.newGame(names: (1...count).map { "P\($0)" }, stack: true)
    }

    /// Stacked five-player roles: P1 hunter, P4 seer, P5 guardian, P2 and P3 villagers.
    private func night(_ game: inout Game, hunt: Int, guard guardId: Int, see: Int) {
        for person in game.living {
            game.takePhone()
            switch person.role {
            case .hunter: game.finishNightTurn(target: hunt)
            case .guardian: game.finishNightTurn(target: guardId)
            case .seer:
                game.finishNightTurn(target: see)
                game.leaveSeen()
            case .villager:
                game.finishNightTurn(target: nil)
            }
        }
    }

    private func voteOut(_ game: inout Game, _ target: Int) {
        game.beginDay()
        for person in game.living {
            game.takePhone()
            let choice = person.id == target ? game.living.first { $0.id != target }!.id : target
            game.cast(choice)
        }
        game.settleVote()
    }

    func testRoleCounts() {
        for count in 5...10 {
            let game = Rules.newGame(names: (1...count).map { "P\($0)" })
            XCTAssertEqual(game.people.filter { $0.role == .hunter }.count, count >= 7 ? 2 : 1)
            XCTAssertEqual(game.people.filter { $0.role == .seer }.count, 1)
            XCTAssertEqual(game.people.filter { $0.role == .guardian }.count, 1)
        }
    }

    func testGuardianSavesTheHuntedPlayer() {
        var game = table()
        night(&game, hunt: 1, guard: 1, see: 0)
        XCTAssertTrue(game.people[1].alive)
        XCTAssertEqual(game.note, "Everyone saw the morning.")
        XCTAssertEqual(game.seen, nil)
    }

    func testSeerSeesTheHunter() {
        var game = table()
        game.takePhone()
        game.finishNightTurn(target: 1) // hunter acts first in stacked order
        game.takePhone(); game.finishNightTurn(target: nil)
        game.takePhone(); game.finishNightTurn(target: nil)
        game.takePhone()
        game.finishNightTurn(target: 0)
        XCTAssertEqual(game.seen, "P1 is a Hunter.")
    }

    func testVillageWinsByVotingOutTheHunter() {
        var game = table()
        night(&game, hunt: 1, guard: 2, see: 0)
        XCTAssertFalse(game.people[1].alive)
        voteOut(&game, 0)
        XCTAssertEqual(game.winner, .village)
    }

    func testHuntersWinWhenTheyMatchTheVillage() {
        var game = table()
        night(&game, hunt: 1, guard: 4, see: 0)
        voteOut(&game, 2)
        XCTAssertNil(game.winner)
        night(&game, hunt: 3, guard: 0, see: 0)
        XCTAssertEqual(game.winner, .hunters)
    }

    func testTiedVoteSendsNobodyHome() {
        var game = table()
        night(&game, hunt: 1, guard: 2, see: 0)
        game.beginDay()
        // P1 votes P3, P3 votes P1, P4 votes P5, P5 votes P4.
        let pairs = [0: 2, 2: 0, 3: 4, 4: 3]
        for id in game.living.map(\.id) {
            game.takePhone()
            game.cast(pairs[id]!)
        }
        game.settleVote()
        XCTAssertEqual(game.living.count, 4)
        XCTAssertTrue(game.log.contains("The vote tied. No one left."))
        XCTAssertNil(game.winner)
    }

    func testGuardianCannotRepeatAProtection() {
        var game = table()
        night(&game, hunt: 1, guard: 2, see: 0)
        XCTAssertEqual(game.lastGuard, 2)
        voteOut(&game, 2)
        XCTAssertNil(game.winner)
        // Next night the guardian's previous save is refused.
        while game.people[game.turn].role != .guardian {
            game.takePhone()
            switch game.people[game.turn].role {
            case .hunter: game.finishNightTurn(target: game.living.first { $0.role != .hunter }!.id)
            case .seer:
                game.finishNightTurn(target: game.living.first { $0.id != game.turn }!.id)
                game.leaveSeen()
            case .villager: game.finishNightTurn(target: nil)
            case .guardian: break
            }
        }
        game.takePhone()
        game.finishNightTurn(target: 2)
        XCTAssertEqual(game.step, .night)
        XCTAssertNil(game.guarded)
    }
}
