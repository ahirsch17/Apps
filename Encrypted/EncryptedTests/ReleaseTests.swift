import SwiftUI
import XCTest
@testable import Encrypted

final class ReleaseTests: XCTestCase {
    private func store(_ name: String = #function) -> (GameStore, UserDefaults) {
        let suite = "encrypted.release.\(name)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        addTeardownBlock { defaults.removePersistentDomain(forName: suite) }
        return (MainActor.assumeIsolated { GameStore(defaults: defaults) }, defaults)
    }

    private func game(_ first: TeamColor, tv: Bool, seconds: Int? = nil) -> GameState {
        var used: Set<String> = []
        var state = GameLogic.newGame(turnSeconds: seconds, usedWords: &used, first: first)
        state.onTV = tv
        return state
    }

    private func begin(_ state: inout GameState, _ number: Int = 2) {
        if !state.onTV { state.open() } else if state.phase == .passToEncoder { state.open() }
        state.give("zebra", number)
        if !state.onTV { state.open() }
    }

    private func card(_ type: CardType, in state: GameState) -> Int {
        state.cards.first { $0.type == type && !$0.revealed }!.id
    }

    // MARK: Every ending in both modes

    func testEveryEndingInBothModes() {
        for tv in [false, true] {
            for team in TeamColor.allCases {
                var win = game(team, tv: tv)
                begin(&win, 9)
                for _ in 0..<9 { win.open(card: card(CardType(team: team), in: win)) }
                XCTAssertEqual(win.phase, .over)
                XCTAssertEqual(win.winner, team)
                XCTAssertEqual(win.ending, .foundAll)

                var mole = game(team, tv: tv)
                begin(&mole)
                mole.open(card: card(.mole, in: mole))
                XCTAssertEqual(mole.phase, .over)
                XCTAssertEqual(mole.winner, team.opposite)
                XCTAssertEqual(mole.ending, .mole)

                var gift = game(team, tv: tv)
                let other = CardType(team: team.opposite)
                let theirs = gift.cards.indices.filter { gift.cards[$0].type == other }
                for index in theirs.dropLast() { gift.cards[index].revealed = true }
                begin(&gift)
                gift.open(card: gift.cards[theirs.last!].id)
                XCTAssertEqual(gift.winner, team.opposite)
                XCTAssertEqual(gift.ending, .foundAll)

                // Nothing moves once a game is over.
                let done = win
                win.open(card: card(.mole, in: win)); win.endTurn(); win.give("zebra", 2); win.open(); win.tick(now: .distantFuture)
                XCTAssertEqual(win, done)
            }
        }
    }

    func testAFullGameInBothModes() {
        for tv in [false, true] {
            var state = game(.green, tv: tv)
            var turns = 0
            while state.phase != .over, turns < 30 {
                begin(&state, 2)
                let team = state.turn
                state.open(card: card(CardType(team: team), in: state))
                if state.phase == .guess { state.open(card: card(CardType(team: team), in: state)) }
                if state.phase == .guess { state.endTurn() }
                turns += 1
            }
            XCTAssertEqual(state.phase, .over)
            XCTAssertEqual(state.ending, .foundAll)
            XCTAssertEqual(state.left(state.winner!), 0)
            XCTAssertEqual(state.clues.count, turns)
        }
    }

    // MARK: Turn rules

    func testTurnRules() {
        for tv in [false, true] {
            var state = game(.green, tv: tv)
            XCTAssertNil(state.open(card: 0), "no guessing before a clue")
            begin(&state, 1)
            XCTAssertEqual(state.guessesLeft, 2)
            XCTAssertEqual(state.clue, Clue(word: "ZEBRA", number: 1, team: .green))
            let first = card(.green, in: state)
            XCTAssertEqual(state.open(card: first), .green)
            XCTAssertNil(state.open(card: first), "a card opens once")
            XCTAssertEqual(state.turn, .green)
            state.open(card: card(.purple, in: state))
            XCTAssertEqual(state.turn, .purple, "the other team's agent ends the turn")
            XCTAssertEqual(state.left(.purple), 7)
            XCTAssertEqual(state.phase, tv ? .clue : .passToEncoder)

            begin(&state, 3)
            XCTAssertEqual(state.guessesMade, 0)
            state.open(card: card(.neutral, in: state))
            XCTAssertEqual(state.turn, .green, "a civilian ends the turn")
        }
    }

    func testClueNumbersStayInRange() {
        var low = game(.green, tv: true); low.open(); low.give("zebra", 0)
        XCTAssertEqual(low.clue?.number, 1)
        var high = game(.green, tv: true); high.open(); high.give("zebra", 40)
        XCTAssertEqual(high.clue?.number, 9)
        XCTAssertEqual(high.guessesLeft, 10)
        XCTAssertNotNil(GameLogic.problem(with: String(repeating: "Q", count: 21), board: []))
    }

    @MainActor func testATeamCanStopOnlyAfterOneGuess() {
        for tv in [false, true] {
            let (store, _) = store("stop\(tv)")
            if tv { store.startOnTV() } else { store.start(); store.openPhone() }
            store.give("zebra", 2)
            if !tv { store.openPhone() }
            let team = store.game!.turn
            store.endTurn()
            XCTAssertEqual(store.game?.turn, team)
            store.open(card: card(CardType(team: team), in: store.game!))
            store.endTurn()
            XCTAssertEqual(store.game?.turn, team, "wait for the reveal")
            store.open(card: card(CardType(team: team), in: store.game!))
            XCTAssertEqual(store.game?.guessesMade, 1, "one reveal at a time")
            store.closeFlash(resume: true)
            store.endTurn()
            XCTAssertEqual(store.game?.turn, team.opposite)
        }
    }

    func testTimerRunsOutWhileGuessing() {
        let now = Date(timeIntervalSince1970: 1000)
        var state = game(.green, tv: false, seconds: 60)
        state.open(now: now); state.give("zebra", 2, now: now)
        XCTAssertNil(state.deadline, "no clock while passing")
        state.open(now: now)
        state.tick(now: now.addingTimeInterval(61))
        XCTAssertEqual(state.turn, .purple)
        XCTAssertEqual(state.phase, .passToEncoder)
    }

    // MARK: Team split

    @MainActor func testTeamNamesAreNeverSaved() {
        let (store, defaults) = store()
        Roster.add("Juniper", to: &store.players)
        Roster.add("Quillon", to: &store.players)
        Roster.shuffle(&store.players)
        store.start()
        XCTAssertNil(defaults.object(forKey: "players"))
        for value in defaults.dictionaryRepresentation().values {
            if let data = value as? Data { XCTAssertFalse(String(decoding: data, as: UTF8.self).contains("Juniper")) }
        }
        XCTAssertTrue(GameStore(defaults: defaults).players.isEmpty)
    }

    @MainActor func testOldSavedNamesAreCleared() {
        let (_, defaults) = store()
        defaults.set(Data("[]".utf8), forKey: "players")
        _ = GameStore(defaults: defaults)
        XCTAssertNil(defaults.object(forKey: "players"))
    }

    func testRosterCleaningAndRemoval() {
        var people: [Player] = []
        XCTAssertFalse(Roster.add("   ", to: &people))
        XCTAssertTrue(Roster.add("  Bartholomewson-Smith ", to: &people))
        XCTAssertEqual(people[0].name.count, Roster.longestName)
        for name in ["Ash", "Bea", "Cy"] { Roster.add(name, to: &people) }
        for player in people.filter({ $0.team == .green }) { Roster.remove(player.id, from: &people) }
        XCTAssertEqual(Set(people.map(\.team)).count, 2, "both teams keep someone")
    }

    // MARK: TV, backgrounding, persistence

    @MainActor func testTVDisconnectPausesAndReconnectResumes() {
        let (store, _) = store()
        store.turnSeconds = 60
        store.startOnTV()
        store.give("zebra", 2)
        store.tv(showing: false)
        XCTAssertNil(store.game?.deadline)
        XCTAssertNotNil(store.game?.pausedLeft)
        let team = store.game!.turn
        store.tv(showing: true)
        XCTAssertNotNil(store.game?.deadline)
        XCTAssertEqual(store.game?.turn, team)
        store.open(card: card(CardType(team: team), in: store.game!))
        store.tv(showing: false)
        store.closeFlash(resume: false)
        XCTAssertNil(store.game?.deadline, "still waiting for the TV")
        store.tv(showing: true)
        XCTAssertNotNil(store.game?.deadline)
    }

    @MainActor func testBackgroundingCoversTheSecretAndStopsTheClock() {
        let (store, _) = store()
        store.turnSeconds = 60
        store.start()
        store.openPhone()
        store.backgrounded()
        XCTAssertEqual(store.game?.phase, .passToEncoder)
        XCTAssertNil(store.game?.deadline)
        store.foregrounded()
        XCTAssertNil(store.game?.deadline, "the handler's clock waits for the handler")
        store.openPhone()
        XCTAssertNotNil(store.game?.deadline)
        store.give("zebra", 2); store.openPhone()
        store.backgrounded()
        XCTAssertEqual(store.game?.phase, .guess)
        XCTAssertNil(store.game?.deadline)
        store.foregrounded()
        XCTAssertNotNil(store.game?.deadline)
    }

    @MainActor func testLeavingAndContinuing() {
        let (store, _) = store()
        store.turnSeconds = 60
        store.start(); store.openPhone()
        store.leaveGame()
        XCTAssertEqual(store.screen, .home)
        store.resumeGame()
        XCTAssertEqual(store.screen, .game)
        XCTAssertEqual(store.game?.phase, .passToEncoder)
        store.openPhone(); store.give("zebra", 2); store.openPhone()
        store.open(card: card(CardType(team: store.game!.turn), in: store.game!))
        store.leaveGame()
        XCTAssertNil(store.flash)
        XCTAssertNil(store.game?.deadline)
        store.resumeGame()
        XCTAssertNotNil(store.game?.deadline)
        XCTAssertEqual(store.game?.guessesMade, 1)
    }

    @MainActor func testSettingsAndUsedWordsPersist() {
        let (store, defaults) = store()
        store.turnSeconds = 120
        store.start()
        let first = Set(store.game!.cards.map(\.word))
        let again = GameStore(defaults: defaults)
        XCTAssertEqual(again.turnSeconds, 120)
        again.start()
        XCTAssertTrue(first.isDisjoint(with: again.game!.cards.map(\.word)), "the next board uses new words")
        again.turnSeconds = nil
        XCTAssertNil(GameStore(defaults: defaults).turnSeconds)
    }

    @MainActor func testAFinishedGameIsNotOfferedAgain() {
        let (store, defaults) = store()
        store.startOnTV(); store.give("", 1)
        store.open(card: card(.mole, in: store.game!))
        XCTAssertFalse(GameStore(defaults: defaults).canContinue)
    }

    @MainActor func testBrokenSavedDataStartsFresh() {
        let (_, defaults) = store()
        defaults.set(Data("nonsense".utf8), forKey: "game")
        XCTAssertNil(GameStore(defaults: defaults).game)
    }

    @MainActor func testRandomTVGames() {
        let (store, defaults) = store()
        var current = store
        for round in 0..<100 {
            current.turnSeconds = round % 2 == 0 ? 60 : nil
            current.startOnTV()
            var moves = 0
            while let game = current.game, game.phase != .over {
                moves += 1
                guard moves < 400 else { return XCTFail("round \(round) never ends") }
                if Int.random(in: 0..<10) == 0 {
                    current = GameStore(defaults: defaults)
                    XCTAssertEqual(current.game?.cards, game.cards)
                    XCTAssertNil(current.game?.deadline)
                    current.tv(showing: true)
                    continue
                }
                switch game.phase {
                case .clue: current.give("", Int.random(in: 1...4))
                case .guess:
                    if game.guessesMade > 0, Int.random(in: 0..<4) == 0 { current.endTurn(); break }
                    current.open(card: game.cards.filter { !$0.revealed }.randomElement()!.id)
                    current.closeFlash(resume: true)
                default: return XCTFail("unexpected phase \(game.phase)")
                }
            }
            XCTAssertNotNil(current.game?.winner)
        }
    }

    // MARK: Release checks

    func testWordBankIsClean() {
        let words = WordBank.words
        XCTAssertGreaterThanOrEqual(words.count, 400)
        XCTAssertEqual(Set(words).count, words.count)
        for word in words { XCTAssertTrue(word.allSatisfy { $0.isASCII && $0.isUppercase }, word) }
        let banned: Set = ["COCKTAIL", "RANSOM", "DIVORCE", "BURGLAR", "HEIST", "SALOON", "LOTTERY", "CUTLASS"]
        XCTAssertTrue(banned.isDisjoint(with: words))
    }

    func testReleaseMetadata() throws {
        let info = Bundle.main.infoDictionary!
        XCTAssertEqual(info["CFBundleShortVersionString"] as? String, "1.0")
        XCTAssertEqual(info["CFBundleVersion"] as? String, "3")
        XCTAssertEqual(info["ITSAppUsesNonExemptEncryption"] as? Bool, false)
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let manifest = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        XCTAssertEqual(manifest["NSPrivacyTracking"] as? Bool, false)
        XCTAssertEqual((manifest["NSPrivacyCollectedDataTypes"] as? [Any])?.count, 0)
        XCTAssertTrue(AboutView.fontLicense.contains("SIL Open Font License"))
        let policy = PrivacyPolicy.sections.map(\.text).joined(separator: " ")
        XCTAssertTrue(policy.contains("Hirsch Engineering, LLC"))
        XCTAssertTrue(policy.contains("December 28, 2026"))
    }

    @MainActor func testTheTVBoardRenders() {
        let (store, _) = store()
        store.startOnTV()
        let renderer = ImageRenderer(content: TVView().environmentObject(store).frame(width: 1920, height: 1080))
        XCTAssertEqual(renderer.uiImage?.size, CGSize(width: 1920, height: 1080))
    }
}
