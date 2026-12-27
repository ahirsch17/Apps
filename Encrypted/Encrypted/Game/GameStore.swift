import SwiftUI

@MainActor
final class GameStore: ObservableObject {
    enum Screen { case home, setup, game }

    @Published var screen: Screen = .home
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
        if game?.phase == .clue { game?.phase = .passToEncoder; game?.deadline = nil }
    }

    var canContinue: Bool { game != nil && game?.phase != .over }

    func start() {
        flash = nil
        game = GameLogic.newGame(players: players, turnSeconds: turnSeconds, usedWords: &usedWords)
        screen = .game
    }

    func openPhone() { game?.open() }
    func give(_ word: String, _ number: Int) { game?.give(word, number) }
    func endTurn() { game?.endTurn() }

    func open(card id: Int) {
        guard var next = game, next.open(card: id) != nil else { return }
        flash = next.cards.first { $0.id == id }
        game = next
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
