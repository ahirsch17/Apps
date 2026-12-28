import SwiftUI
import XCTest
@testable import Encrypted

final class GameTests: XCTestCase {
    private func game(_ first: TeamColor = .green, seconds: Int? = nil) -> GameState {
        var used: Set<String> = []
        return GameLogic.newGame(turnSeconds: seconds, usedWords: &used, first: first)
    }

    private func guessing(_ number: Int = 2, first: TeamColor = .green) -> GameState {
        var state = game(first)
        state.open(); state.give("orbit", number); state.open()
        return state
    }

    private func card(_ type: CardType, in state: GameState) -> Int {
        state.cards.first { $0.type == type && !$0.revealed }!.id
    }

    func testTheStartingTeamHasTheExtraCard() {
        for team in TeamColor.allCases {
            let state = game(team)
            XCTAssertEqual(state.cards.count, 25)
            XCTAssertEqual(state.left(team), 9)
            XCTAssertEqual(state.left(team.opposite), 8)
            XCTAssertEqual(state.cards.filter { $0.type == .mole }.count, 1)
            XCTAssertEqual(Set(state.cards.map(\.word)).count, 25)
        }
    }

    func testThePhoneIsPassedBeforeEverySecret() {
        var state = game()
        XCTAssertEqual(state.phase, .passToEncoder)
        state.open(); XCTAssertEqual(state.phase, .clue)
        state.give("orbit", 2); XCTAssertEqual(state.phase, .passToTeam)
        state.open(); XCTAssertEqual(state.phase, .guess)
        state.open(card: card(.neutral, in: state))
        XCTAssertEqual(state.phase, .passToEncoder)
        XCTAssertEqual(state.turn, .purple)
    }

    func testTheNumberPlusOneGuessesThenTheTurnPasses() {
        var state = guessing(2)
        for _ in 0..<2 { state.open(card: card(.green, in: state)); XCTAssertEqual(state.turn, .green) }
        state.open(card: card(.green, in: state))
        XCTAssertEqual(state.turn, .purple)
    }

    func testTheMarksFillOnlyOnceACardHasTurnedOver() {
        var state = guessing(2)
        XCTAssertEqual(state.rightGuesses(turningOver: false), 0)
        state.open(card: card(.green, in: state))
        XCTAssertEqual(state.rightGuesses(turningOver: true), 0, "no spoilers while it turns")
        XCTAssertEqual(state.rightGuesses(turningOver: false), 1)
        state.open(card: card(.neutral, in: state))
        XCTAssertEqual(state.rightGuesses(turningOver: true), 1, "a miss never earns a mark")
    }

    func testMoleLosesAtOnce() {
        var state = guessing()
        state.open(card: card(.mole, in: state))
        XCTAssertEqual(state.winner, .purple)
        XCTAssertEqual(state.ending, .mole)
    }

    func testFindingTheOtherTeamsLastCardWinsItForThem() {
        var state = guessing()
        for index in state.cards.indices where state.cards[index].type == .purple { state.cards[index].revealed = true }
        let last = state.cards.firstIndex { $0.type == .purple }!
        state.cards[last].revealed = false
        state.open(card: state.cards[last].id)
        XCTAssertEqual(state.winner, .purple)
        XCTAssertEqual(state.ending, .foundAll)
    }

    func testAWholeGameEnds() {
        var state = game()
        var turns = 0
        while state.phase != .over {
            state.open(); state.give("orbit", 3); state.open()
            let team = state.turn
            while state.phase == .guess, state.turn == team { state.open(card: card(CardType(team: team), in: state)) }
            turns += 1
            XCTAssertLessThan(turns, 10)
        }
        // Four cards a turn: Green needs three turns for nine, Purple only two for eight.
        XCTAssertEqual(state.winner, .purple)
        XCTAssertEqual(state.left(.purple), 0)
    }

    func testTimerPassesTheTurn() {
        let now = Date(timeIntervalSince1970: 1000)
        var state = game(seconds: 60)
        XCTAssertNil(state.deadline)
        state.open(now: now)
        state.tick(now: now.addingTimeInterval(59)); XCTAssertEqual(state.phase, .clue)
        state.tick(now: now.addingTimeInterval(60)); XCTAssertEqual(state.turn, .purple)
        XCTAssertEqual(state.phase, .passToEncoder)
    }

    func testClueRules() {
        let board = [GameCard(id: 0, word: "Moon", type: .green), GameCard(id: 1, word: "Fish", type: .purple, revealed: true)]
        XCTAssertNil(GameLogic.problem(with: "orbit", board: board))
        XCTAssertNotNil(GameLogic.problem(with: "", board: board))
        XCTAssertNotNil(GameLogic.problem(with: "two words", board: board))
        XCTAssertNotNil(GameLogic.problem(with: "moonlight", board: board))
        XCTAssertNil(GameLogic.problem(with: "fishing", board: board), "opened words are fair game")
    }

    func testRandomTeamsAreEven() {
        for count in 2...Roster.maximum {
            var people: [Player] = []
            for number in 0..<count { Roster.add("P\(number)", to: &people) }
            for _ in 0..<20 {
                Roster.shuffle(&people)
                let green = people.filter { $0.team == .green }.count
                XCTAssertLessThanOrEqual(abs(green - (count - green)), 1)
                XCTAssertEqual(Set(people.map(\.name)).count, count)
            }
        }
        var full = (0..<Roster.maximum).map { Player(name: "\($0)", team: .green) }
        Roster.add("One more", to: &full)
        XCTAssertEqual(full.count, Roster.maximum)
    }

    @MainActor func testAGameSurvivesClosingTheAppWithoutShowingTheSecretBoard() {
        let defaults = UserDefaults(suiteName: "encrypted.tests")!
        defaults.removePersistentDomain(forName: "encrypted.tests")
        let store = GameStore(defaults: defaults)
        store.start()
        store.openPhone()
        let again = GameStore(defaults: defaults)
        XCTAssertTrue(again.canContinue)
        XCTAssertEqual(again.game?.cards, store.game?.cards)
        XCTAssertEqual(again.game?.phase, .passToEncoder)
    }

    /// Three hundred random games, closing and reopening the app at random moments, checking the rules after every move.
    @MainActor func testRandomGamesSurviveClosingTheAppAtAnyMoment() {
        let defaults = UserDefaults(suiteName: "encrypted.play")!
        defaults.removePersistentDomain(forName: "encrypted.play")
        var store = GameStore(defaults: defaults)
        var endings = Set<String>()
        for round in 0..<300 {
            store.turnSeconds = round % 3 == 0 ? 60 : nil
            store.start()
            XCTAssertEqual(store.game?.cards.count, 25)
            var moves = 0
            while let game = store.game, game.phase != .over {
                moves += 1
                guard moves < 400 else { return XCTFail("round \(round) never ends") }
                if Int.random(in: 0..<12) == 0 {
                    let before = game
                    store = GameStore(defaults: defaults)
                    XCTAssertTrue(store.canContinue)
                    XCTAssertNotEqual(store.game?.phase, .clue, "the secret board stays hidden after reopening")
                    XCTAssertEqual(store.game?.cards, before.cards)
                    XCTAssertEqual(store.game?.turn, before.turn)
                    continue
                }
                switch game.phase {
                case .passToEncoder, .passToTeam: store.openPhone()
                case .clue: store.give("orbit", Int.random(in: 1...4))
                case .guess:
                    if game.guessesMade > 0, Int.random(in: 0..<4) == 0 { store.endTurn(); break }
                    let id = game.cards.filter { !$0.revealed }.randomElement()!.id
                    store.open(card: id)
                    store.open(card: id)
                    XCTAssertEqual(store.game!.cards.filter(\.revealed).count, game.cards.filter(\.revealed).count + 1, "a double tap opens one card")
                    store.flash = nil
                case .over: break
                }
            }
            let end = store.game!
            XCTAssertNotNil(end.winner)
            XCTAssertFalse(store.canContinue)
            if end.ending == .foundAll { XCTAssertEqual(end.left(end.winner!), 0) }
            endings.insert("\(end.ending!)")
        }
        XCTAssertEqual(endings.count, 2)
    }

    @MainActor func testATurnThatRanOutWhileTheAppWasClosedPasses() {
        let defaults = UserDefaults(suiteName: "encrypted.timer")!
        defaults.removePersistentDomain(forName: "encrypted.timer")
        let store = GameStore(defaults: defaults)
        store.turnSeconds = 0
        store.start(); store.openPhone(); store.give("orbit", 2); store.openPhone()
        let team = store.game?.turn
        let again = GameStore(defaults: defaults)
        again.tick()
        XCTAssertEqual(again.game?.turn, team?.opposite)
        XCTAssertEqual(again.game?.phase, .passToEncoder)
    }

    // MARK: On the TV

    private func onTV(_ first: TeamColor = .green, seconds: Int? = nil, now: Date = Date()) -> GameState {
        var state = game(first, seconds: seconds)
        state.onTV = true
        state.open(now: now)
        return state
    }

    func testNobodyPassesThePhoneOnTheTV() {
        var state = onTV()
        XCTAssertEqual(state.phase, .clue)
        state.give("", 1); XCTAssertEqual(state.phase, .guess, "a clue can stay unwritten")
        state.open(card: card(.neutral, in: state))
        XCTAssertEqual(state.phase, .clue)
        XCTAssertEqual(state.turn, .purple)
        state.give("orbit", 1); state.endTurn()
        XCTAssertEqual(state.phase, .clue)
        XCTAssertEqual(state.turn, .green)
    }

    func testTheClockStopsWhileTheTVIsAway() {
        let start = Date(timeIntervalSince1970: 1000)
        var state = onTV(seconds: 60, now: start)
        state.pause(now: start.addingTimeInterval(20))
        state.tick(now: start.addingTimeInterval(500))
        XCTAssertEqual(state.turn, .green)
        state.resume(now: start.addingTimeInterval(500))
        XCTAssertEqual(state.deadline, start.addingTimeInterval(540))
        state.tick(now: start.addingTimeInterval(540))
        XCTAssertEqual(state.turn, .purple)
        XCTAssertEqual(state.deadline, start.addingTimeInterval(600))
    }

    func testEveryCardHasItsOwnDrawing() {
        for first in TeamColor.allCases {
            let state = game(first)
            let faces = state.cards.map(state.face)
            XCTAssertEqual(Set(faces).count, 25)
            for face in faces { XCTAssertNotNil(UIImage(named: face), face) }
        }
    }

    @MainActor func testTheKeyIsSafeOnlyWhileTheTVShowsTheBoardAndTheAppIsInFront() async throws {
        let center = NotificationCenter()
        let tv = TVLink(center: center)
        XCTAssertFalse(tv.keyIsSafe, "no TV yet")
        tv.tvAppeared(settle: .milliseconds(50))
        XCTAssertFalse(tv.keyIsSafe, "the TV may still be copying the phone")
        try await Task.sleep(for: .milliseconds(200))
        XCTAssertTrue(tv.keyIsSafe)
        center.post(name: UIApplication.willResignActiveNotification, object: nil)
        XCTAssertFalse(tv.keyIsSafe)
        center.post(name: UIApplication.didBecomeActiveNotification, object: nil)
        XCTAssertTrue(tv.keyIsSafe)
        tv.tvLeft()
        XCTAssertFalse(tv.keyIsSafe)
        tv.tvAppeared(settle: .milliseconds(50)); tv.tvLeft()
        try await Task.sleep(for: .milliseconds(200))
        XCTAssertFalse(tv.keyIsSafe, "a TV that left before settling never counts")
        tv.tvAppeared("old", settle: .zero); tv.tvAppeared("new", settle: .milliseconds(50)); tv.tvLeft("old")
        try await Task.sleep(for: .milliseconds(200))
        XCTAssertTrue(tv.keyIsSafe, "the old window's late goodbye doesn't count against the new one")
    }

    @MainActor func testTheKeyIsDrawnInTheProtectedView() {
        let host = PhoneOnly<Text>.Host(content: Text("key"))
        host.loadViewIfNeeded()
        XCTAssertTrue(host.isProtected)
    }

    @MainActor func testATVGameSurvivesClosingTheApp() {
        let defaults = UserDefaults(suiteName: "encrypted.tv")!
        defaults.removePersistentDomain(forName: "encrypted.tv")
        let store = GameStore(defaults: defaults)
        store.turnSeconds = 60
        store.startOnTV()
        store.give("orbit", 2)
        let again = GameStore(defaults: defaults)
        XCTAssertTrue(again.canContinue)
        XCTAssertEqual(again.game?.phase, .guess)
        XCTAssertNil(again.game?.deadline, "the clock waits for the TV")
        again.tv(showing: true)
        XCTAssertNotNil(again.game?.deadline)
    }

    func testEitherTeamCanStart() {
        var starts = Set<TeamColor>()
        for _ in 0..<200 {
            var used: Set<String> = []
            let state = GameLogic.newGame(turnSeconds: nil, usedWords: &used)
            XCTAssertEqual(state.left(state.turn), 9, "whoever starts has one more to find")
            XCTAssertEqual(state.left(state.turn.opposite), 8)
            starts.insert(state.turn)
        }
        XCTAssertEqual(starts.count, 2)
    }

    func testEveryWordFitsAtTheOneSharedSize() {
        let font = UIFont(name: Theme.bold, size: 100)!
        for word in WordBank.words {
            let width = (word as NSString).size(withAttributes: [.font: font]).width / 100
            XCTAssertLessThanOrEqual(width, WordBank.widest, "\(word) would have to shrink")
        }
    }
}
