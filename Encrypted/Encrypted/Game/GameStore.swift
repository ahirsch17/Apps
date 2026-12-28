import SwiftUI

@MainActor
final class GameStore: ObservableObject {
    /// One game, drawn by both the phone and the TV.
    static let shared = GameStore()

    enum Screen { case home, phoneSetup, tvSetup, teams, game }

    @Published var screen: Screen = .home
    /// Where the optional team split should return. The game itself never reads the names.
    var teamsReturn: Screen = .home
    @Published var players: [Player] { didSet { save(players, "players") } }
    @Published var turnSeconds: Int? { didSet { save(turnSeconds, "turnSeconds") } }
    @Published private(set) var game: GameState? { didSet { save(game, "game") } }
    /// The last card turned over, shown large for a moment.
    @Published var flash: GameCard?

    private var usedWords: Set<String> { didSet { save(usedWords, "usedWords") } }
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        func load<T: Decodable>(_ key: String) -> T? {
            defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(T.self, from: $0) }
        }
        players = load("players") ?? []
        turnSeconds = load("turnSeconds")
        usedWords = load("usedWords") ?? []
        game = load("game")
        // Reopening must not show the secret board to whoever picks the phone up.
        // On the TV the key stays covered until the board is up, so only the clock stops.
        if game?.onTV == true { game?.pause() }
        else if game?.phase == .clue { game?.phase = .passToEncoder; game?.deadline = nil }
    }

    var canContinue: Bool { game != nil && game?.phase != .over }

    func start() {
        flash = nil
        game = GameLogic.newGame(turnSeconds: turnSeconds, usedWords: &usedWords)
        screen = .game
    }

    /// No passing: straight to a dealt board.
    func startOnTV() {
        flash = nil
        var next = GameLogic.newGame(turnSeconds: turnSeconds, usedWords: &usedWords)
        next.onTV = true
        next.open()
        game = next
        screen = .game
    }

    /// The clock only runs while the TV shows the board.
    func tv(showing: Bool) {
        guard game?.onTV == true else { return }
        if !showing { game?.pause() } else if flash == nil { game?.resume() }
    }

    func openPhone() { game?.open() }
    func give(_ word: String, _ number: Int) { game?.give(word, number) }
    func endTurn() { game?.endTurn() }

    func open(card id: Int) {
        guard var next = game, next.open(card: id) != nil else { return }
        flash = next.cards.first { $0.id == id }
        // The reveal on the TV takes a few seconds that nobody should lose.
        if next.onTV { next.pause() }
        game = next
    }

    func closeFlash(resume: Bool) {
        flash = nil
        if resume { game?.resume() }
    }

    func tick() {
        guard flash == nil, var next = game else { return }
        next.tick()
        if next != game { game = next }
    }

    private func save<T: Encodable>(_ value: T, _ key: String) {
        defaults.set(try? JSONEncoder().encode(value), forKey: key)
    }
}
