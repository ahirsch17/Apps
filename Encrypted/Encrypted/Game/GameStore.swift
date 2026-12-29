import SwiftUI

@MainActor
final class GameStore: ObservableObject {
    /// One game, drawn by both the phone and the TV.
    static let shared: GameStore = {
        #if DEBUG
        if TestHooks.has(TestHooks.fresh), let id = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: id)
        }
        #endif
        return GameStore()
    }()

    enum Screen { case home, phoneSetup, tvSetup, teams, game }

    @Published var screen: Screen = .home
    /// Where the optional team split should return. The game itself never reads the names.
    var teamsReturn: Screen = .home
    /// Kept in memory only. Names are never written to disk.
    @Published var players: [Player] = []
    @Published var turnSeconds: Int? { didSet { save(turnSeconds, "turnSeconds") } }
    @Published var expert: Bool { didSet { save(expert, "expert") } }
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
        // Earlier builds saved names here.
        defaults.removeObject(forKey: "players")
        turnSeconds = load("turnSeconds")
        expert = load("expert") ?? false
        usedWords = load("usedWords") ?? []
        game = load("game")
        if let game, game.cards.count != GameLogic.boardSize { self.game = nil }
        // Reopening must not show the secret board to whoever picks the phone up.
        // On the TV the key stays covered until the board is up, so only the clock stops.
        if game?.onTV == true { game?.pause() }
        else { game?.hideSecret() }
    }

    var canContinue: Bool { game != nil && game?.phase != .over }

    /// Back to the game in progress. A stopped phone clock starts again.
    func resumeGame() {
        guard canContinue else { return }
        flash = nil
        if game?.onTV == false, game?.phase == .guess { game?.resume() }
        screen = .game
    }

    /// Leaving for Home covers the secret board and stops the clock.
    func leaveGame() {
        flash = nil
        if game?.onTV == false { game?.hideSecret() }
        game?.pause()
        screen = .home
    }

    /// The app went to the background. The secret board is covered and the clock waits.
    func backgrounded() {
        guard screen == .game else { return }
        if game?.onTV == false { game?.hideSecret() }
        game?.pause()
    }

    func foregrounded() {
        guard screen == .game, game?.onTV == false, game?.phase == .guess else { return }
        game?.resume()
    }

    func start() {
        flash = nil
        game = deal()
        screen = .game
    }

    /// No passing: straight to a dealt board.
    func startOnTV() {
        flash = nil
        var next = deal()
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

    private func deal() -> GameState {
        var next = GameLogic.newGame(turnSeconds: turnSeconds, usedWords: &usedWords)
        if expert { next.expert = true }
        return next
    }

    func callFoul() {
        guard flash == nil else { return }
        game?.callFoul()
    }

    func claimBonus(_ id: Int) { game?.claimBonus(id) }

    func openPhone() { game?.open() }
    func give(_ word: String, _ number: Int) { game?.give(word, number) }
    /// A team may stop only after at least one guess.
    func endTurn() {
        guard flash == nil, let game, game.phase == .guess, game.guessesMade > 0 else { return }
        self.game?.endTurn()
    }

    func open(card id: Int) {
        guard flash == nil, var next = game, next.open(card: id) != nil else { return }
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

    /// Checks the turn clock until the screen showing it goes away.
    func runClock() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(500))
            if !Task.isCancelled { tick() }
        }
    }

    private func save<T: Encodable>(_ value: T, _ key: String) {
        defaults.set(try? JSONEncoder().encode(value), forKey: key)
    }
}
