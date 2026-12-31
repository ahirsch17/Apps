import Foundation

enum Screen { case home, setup, game }

@MainActor
final class Store: ObservableObject {
    static let shared = Store()
    @Published var screen: Screen = .home
    @Published var game: Game?
    @Published var count = 5
    @Published var names = (1...10).map { "Player \($0)" }
    private let key = "lantern.game"

    init() {
        if ProcessInfo.processInfo.arguments.contains("-freshStart") {
            UserDefaults.standard.removeObject(forKey: key)
        }
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode(Game.self, from: data),
           saved.winner == nil {
            var covered = saved
            covered.coverSecret()
            game = covered
        }
        let args = ProcessInfo.processInfo.arguments
        if let index = args.firstIndex(of: "-players"), args.indices.contains(index + 1), let value = Int(args[index + 1]) {
            count = value
        }
        #if DEBUG
        if args.contains("-openSetup") { screen = .setup }
        if args.contains("-demoGame") {
            count = 5
            start()
        }
        #endif
    }

    var stacked: Bool { ProcessInfo.processInfo.arguments.contains("-stacked") }
    var canContinue: Bool { game != nil }

    func start() {
        let chosen = (0..<count).map { index -> String in
            let name = names[index].trimmingCharacters(in: .whitespacesAndNewlines)
            return name.isEmpty ? "Player \(index + 1)" : name
        }
        game = Rules.newGame(names: chosen, stack: stacked)
        screen = .game
        save()
    }

    func update(_ change: (inout Game) -> Void) {
        guard var game else { return }
        change(&game)
        self.game = game
        save()
    }

    func leave() {
        cover()
        screen = .home
    }

    func cover() {
        update { $0.coverSecret() }
    }
    func clear() {
        game = nil
        UserDefaults.standard.removeObject(forKey: key)
        screen = .home
    }

    private func save() {
        guard let game, let data = try? JSONEncoder().encode(game) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
}
