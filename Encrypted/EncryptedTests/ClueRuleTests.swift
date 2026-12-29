import SwiftUI
import XCTest
@testable import Encrypted

final class ClueRuleTests: XCTestCase {
    private func game(expert: Bool = true, tv: Bool = false, seconds: Int? = nil) -> GameState {
        var used: Set<String> = []
        var state = GameLogic.newGame(turnSeconds: seconds, usedWords: &used, first: .green)
        state.expert = expert
        state.onTV = tv
        state.open()
        return state
    }

    private func card(_ type: CardType, _ state: GameState) -> Int {
        state.cards.first { $0.type == type && !$0.revealed }!.id
    }

    private func board(_ word: String) -> [GameCard] { [GameCard(id: 0, word: word, type: .green)] }

    func testInvalidClues() {
        let cards = board("ORBIT")
        for clue in ["", "   ", "two words", "two-words", "a1", "!!!", "orbit", " ORBIT ", "orbits", "orbiting", "orbital"] {
            XCTAssertNotNil(GameLogic.problem(with: clue, board: cards), clue)
        }
        for clue in ["x", "space", "café"] { XCTAssertNil(GameLogic.problem(with: clue, board: cards), clue) }
    }

    func testFormsAndCompoundPieces() {
        let pairs = [("baking", "BAKE"), ("bakeries", "BAKERY"), ("jellies", "JELLY"), ("teeth", "TOOTH"),
                     ("fish", "JELLYFISH"), ("sun", "SUNSET"), ("cup", "CUPCAKE"), ("owls", "OWL"),
                     ("teapot", "TEA"), ("horses", "HORSE")]
        for (clue, word) in pairs { XCTAssertNotNil(GameLogic.problem(with: clue, board: board(word)), "\(clue) on \(word)") }
        XCTAssertNil(GameLogic.problem(with: "mucous", board: board("COW")))
        XCTAssertNil(GameLogic.problem(with: "cowardice", board: board("COW")), "short words hidden inside longer ones are fine")
    }

    func testCompoundPiecesBelongToTheWordBank() {
        let words = Set(WordBank.words)
        for key in GameLogic.parts.keys { XCTAssertTrue(words.contains(key), key) }
    }

    func testZeroAndUnlimitedClues() {
        for tv in [false, true] {
            for number in [0, Clue.unlimited] {
                var state = game(tv: tv)
                state.give("zebra", number)
                state.open()
                XCTAssertEqual(state.clue?.number, number)
                XCTAssertEqual(state.clue?.label, number == 0 ? "0" : "∞")
                for _ in 0..<5 { state.open(card: card(.green, state)) }
                XCTAssertEqual(state.turn, .green)
                XCTAssertEqual(state.guessesMade, 5)
                state.open(card: card(.neutral, state))
                XCTAssertEqual(state.turn, .purple)
            }
        }
    }

    func testFoulPassesTheTurnAndGivesABonusCard() {
        for tv in [false, true] {
            var state = game(tv: tv)
            state.callFoul()
            XCTAssertEqual(state.turn, .green, "nothing to call a foul on yet")
            state.give("zebra", 2)
            state.callFoul()
            XCTAssertEqual(state.turn, .purple)
            XCTAssertEqual(state.phase, tv ? .clue : .passToEncoder)
            state.open()
            XCTAssertTrue(state.hasFoulBonus)
            XCTAssertFalse(state.claimBonus(card(.green, state)))
            XCTAssertFalse(state.claimBonus(card(.mole, state)))
            XCTAssertTrue(state.claimBonus(card(.purple, state)))
            XCTAssertEqual(state.left(.purple), 7)
            XCTAssertFalse(state.claimBonus(card(.purple, state)), "only one bonus card")
            XCTAssertEqual(state.phase, .clue)
            state.give("zebra", 1)
            XCTAssertEqual(state.turn, .purple)
        }
    }

    func testFoulLimits() {
        var plain = game(expert: false)
        plain.give("zebra", 2)
        plain.callFoul()
        XCTAssertEqual(plain.turn, .green)

        var guessed = game(tv: true)
        guessed.give("zebra", 2)
        guessed.open(card: card(.green, guessed))
        guessed.callFoul()
        XCTAssertEqual(guessed.turn, .green, "too late once guessing has started")

        var skipped = game(tv: true)
        skipped.give("zebra", 2)
        skipped.callFoul()
        skipped.give("zebra", 1)
        XCTAssertFalse(skipped.hasFoulBonus)

        let now = Date()
        var timed = game(tv: true, seconds: 60)
        timed.give("zebra", 2)
        timed.callFoul(now: now)
        timed.tick(now: now.addingTimeInterval(61))
        XCTAssertFalse(timed.hasFoulBonus)
    }

    func testABonusCardCanWin() {
        var state = game(tv: true)
        for index in state.cards.indices where state.cards[index].type == .purple { state.cards[index].revealed = true }
        let last = state.cards.firstIndex { $0.type == .purple }!
        state.cards[last].revealed = false
        state.give("zebra", 2)
        state.callFoul()
        XCTAssertTrue(state.claimBonus(state.cards[last].id))
        XCTAssertEqual(state.winner, .purple)
        XCTAssertEqual(state.ending, .foundAll)
    }

    func testNothingMovesAfterTheGameEnds() {
        var state = game(tv: true)
        state.give("zebra", 3)
        state.open(card: card(.mole, state))
        let over = state
        XCTAssertNil(state.open(card: card(.purple, state)))
        state.endTurn(); state.give("zebra", 1); state.open(); state.callFoul(); state.tick(now: .distantFuture)
        XCTAssertEqual(state, over)
    }

    func testPlayingOutEveryLimit() {
        for number in 1...9 {
            for expert in [false, true] {
                var state = game(expert: expert, tv: true)
                state.give("zebra", number)
                let team = state.turn
                var made = 0
                while state.phase == .guess {
                    state.open(card: card(CardType(team: team), state))
                    made += 1
                }
                XCTAssertEqual(made, min(number + 1, 9))
            }
        }
    }

    @MainActor func testExpertSettingAndOldSaves() throws {
        let suite = "encrypted.expert"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let store = GameStore(defaults: defaults)
        XCTAssertFalse(store.expert)
        store.start()
        XCTAssertEqual(store.game?.isExpert, false)
        store.expert = true
        store.startOnTV()
        XCTAssertEqual(store.game?.isExpert, true)
        store.give("zebra", Clue.unlimited)
        let again = GameStore(defaults: defaults)
        XCTAssertTrue(again.expert)
        XCTAssertEqual(again.game?.clue?.number, Clue.unlimited)
        again.callFoul()
        XCTAssertEqual(again.game?.hasFoulBonus, true)

        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(game(expert: false))) as? [String: Any])
        json["expert"] = nil
        let old = try JSONDecoder().decode(GameState.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertFalse(old.isExpert)
    }

    func testRandomExpertGames() {
        for round in 0..<200 {
            var state = game(tv: round % 2 == 0)
            var moves = 0
            while state.phase != .over, moves < 500 {
                moves += 1
                switch state.phase {
                case .passToEncoder, .passToTeam:
                    if state.canFoul, Int.random(in: 0..<5) == 0 { state.callFoul() } else { state.open() }
                case .clue:
                    if state.hasFoulBonus { XCTAssertTrue(state.claimBonus(card(CardType(team: state.turn), state))) }
                    state.give("zebra", Int.random(in: -1...9))
                case .guess:
                    if state.canFoul, Int.random(in: 0..<8) == 0 { state.callFoul(); continue }
                    if state.guessesMade > 0, Int.random(in: 0..<5) == 0 { state.endTurn(); continue }
                    XCTAssertGreaterThan(state.guessesLeft, 0)
                    state.open(card: state.cards.filter { !$0.revealed }.randomElement()!.id)
                case .over: break
                }
            }
            XCTAssertEqual(state.phase, .over)
        }
    }
}
