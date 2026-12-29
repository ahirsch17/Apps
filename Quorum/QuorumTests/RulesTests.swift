import XCTest
@testable import Quorum

final class RulesTests: XCTestCase {
    private func table(_ count: Int = 5, stack: String = "mixed") -> Game {
        Rules.newGame(names: (1...count).map { "P\($0)" }, stack: stack)
    }

    private func enact(_ game: inout Game, prefer: Card) {
        let clerk = Rules.eligibleClerks(game).first { game.players[$0].seat != .mask } ?? Rules.eligibleClerks(game)[0]
        elect(&game, clerk: clerk)
        guard game.winner == nil else { return }
        game.takePhone()
        let dump = game.drawn.firstIndex { $0 != prefer } ?? 0
        game.presidentSetsAside(dump)
        game.takePhone()
        let pick = game.offered.firstIndex(of: prefer) ?? 0
        game.clerkEnacts(pick)
        if game.step == .handoff && game.handoff == .power {
            game.takePhone()
            switch game.power {
            case .peek:
                game.finishPower(target: nil)
            case .look:
                let target = game.living.first { $0.id != game.lastPresident && !$0.checked }!.id
                game.finishPower(target: target)
                game.finishLook()
            case .choose:
                game.finishPower(target: nil)
                game.chooseNext(game.living.first { $0.id != game.president }!.id)
            case .remove:
                let target = game.living.first { $0.id != game.lastPresident && $0.seat != .mask }!.id
                game.finishPower(target: target)
            case nil:
                break
            }
        }
    }

    private func seated(_ game: inout Game) {
        for _ in game.players {
            game.takePhone()
            game.hideRole()
        }
    }

    private func elect(_ game: inout Game, clerk: Int, yes: Bool = true) {
        game.beginNomination()
        game.nominate(clerk)
        for _ in game.living {
            game.takePhone()
            game.cast(yes)
        }
        game.settleVote()
    }

    func testSeatCounts() {
        let expected = [5: 2, 6: 2, 7: 3, 8: 3, 9: 4, 10: 4]
        for (count, shadows) in expected {
            let game = Rules.newGame(names: (1...count).map { "P\($0)" })
            XCTAssertEqual(game.players.filter { $0.seat.side == .shadow }.count, shadows)
            XCTAssertEqual(game.players.filter { $0.seat == .mask }.count, 1)
            XCTAssertEqual(game.deck.filter { $0 == .open }.count, 6)
            XCTAssertEqual(game.deck.filter { $0 == .closed }.count, 11)
        }
    }

    func testMaskKnowledgeDependsOnTableSize() {
        let small = table(5)
        let mask = small.players.first { $0.seat == .mask }!
        XCTAssertEqual(small.allies(for: mask.id).count, 1)
        var large = Rules.newGame(names: (1...7).map { "P\($0)" })
        for i in large.players.indices { large.players[i].seat = .warden }
        large.players[0].seat = .mask
        large.players[1].seat = .shadow
        large.players[2].seat = .shadow
        XCTAssertTrue(large.allies(for: 0).isEmpty)
        XCTAssertEqual(Set(large.allies(for: 1)), ["P1", "P3"])
        XCTAssertTrue(large.allies(for: 3).isEmpty)
    }

    func testFiveOpenCardsWinForWardens() {
        var game = table(5, stack: "mixed")
        seated(&game)
        for _ in 0..<8 where game.winner == nil { enact(&game, prefer: .open) }
        XCTAssertEqual(game.winner, .wardens)
        XCTAssertEqual(game.open, 5)
    }

    func testSixClosedCardsWinForShadows() {
        var game = table(5, stack: "closed")
        seated(&game)
        for _ in 0..<10 where game.winner == nil { enact(&game, prefer: .closed) }
        XCTAssertEqual(game.closed, 6)
        XCTAssertEqual(game.winner, .shadows)
    }

    func testThreeFailedVotesEnactTheTopCard() {
        var game = table(5, stack: "closed")
        seated(&game)
        for _ in 0..<3 {
            let clerk = Rules.eligibleClerks(game).first!
            elect(&game, clerk: clerk, yes: false)
        }
        XCTAssertEqual(game.closed, 1)
        XCTAssertEqual(game.misses, 0)
        XCTAssertNil(game.power)
    }

    func testMaskElectedClerkAfterThreeClosedCards() {
        var game = table(5, stack: "closed")
        seated(&game)
        game.closed = 3
        game.beginNomination()
        game.nominate(0) // Player 1 holds the Mask in a stacked game, and player 0 is president.
        // President is player 0, so nominate someone else if the mask is president.
        if game.step == .nominate {
            game.nominate(Rules.eligibleClerks(game).first!)
        }
        // Restart the election cleanly with the mask as clerk.
        game = table(5, stack: "closed")
        seated(&game)
        game.closed = 3
        game.president = 1
        game.beginNomination()
        XCTAssertTrue(Rules.eligibleClerks(game).contains(0))
        game.nominate(0)
        for _ in game.living { game.takePhone(); game.cast(true) }
        game.settleVote()
        XCTAssertEqual(game.winner, .shadows)
    }

    func testRemovingTheMaskWinsForWardens() {
        var game = table(7, stack: "closed")
        seated(&game)
        game.closed = 3
        game.power = .remove
        game.step = .power
        game.lastPresident = 1
        game.president = 1
        game.finishPower(target: 0)
        XCTAssertEqual(game.winner, .wardens)
    }

    func testFivePlayersMayRenominateTheLastPresident() {
        var game = table(5)
        game.lastPresident = 1
        game.lastClerk = 2
        game.president = 3
        XCTAssertTrue(Rules.eligibleClerks(game).contains(1))
        XCTAssertFalse(Rules.eligibleClerks(game).contains(2))
    }

    func testLargerTablesBarTheLastPresidentAndClerk() {
        var game = table(7)
        game.lastPresident = 1
        game.lastClerk = 2
        game.president = 3
        XCTAssertFalse(Rules.eligibleClerks(game).contains(1))
        XCTAssertFalse(Rules.eligibleClerks(game).contains(2))
    }

    func testVetoNeedsBothAndCountsAsAMiss() {
        var game = table(5, stack: "mixed")
        seated(&game)
        game.closed = 5
        let clerk = Rules.eligibleClerks(game).first!
        elect(&game, clerk: clerk)
        game.takePhone()
        game.presidentSetsAside(0)
        game.takePhone()
        game.askVeto()
        game.takePhone()
        game.answerVeto(true)
        XCTAssertEqual(game.misses, 1)
        XCTAssertEqual(game.open, 0)
    }
}
