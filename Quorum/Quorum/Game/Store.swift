import Foundation
import SwiftUI

enum Screen { case home, setup, game }

@MainActor
final class Store: ObservableObject {
    static let shared = Store()
    @Published var screen: Screen = .home
    @Published var game: Game?
    @Published var count = 5
    @Published var names = (1...10).map { "Player \($0)" }

    private let key = "quorum.game"

    init() {
        if Launch.fresh {
            UserDefaults.standard.removeObject(forKey: key)
            UserDefaults.standard.synchronize()
        }
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode(Game.self, from: data),
           saved.winner == nil {
            var covered = saved
            covered.coverSecret()
            game = covered
        }
        if let fixed = Launch.players { count = fixed }
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-openSetup") { screen = .setup }
        if ProcessInfo.processInfo.arguments.contains("-demoGame") {
            count = 5
            start()
        }
        #endif
    }

    var canContinue: Bool { game?.winner == nil && game != nil }

    func start() {
        let chosen = Array(names.prefix(count)).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.enumerated().map { $0.element.isEmpty ? "Player \($0.offset + 1)" : $0.element }
        game = Rules.newGame(names: chosen, stack: Launch.stack)
        screen = .game
        save()
    }

    func resume() {
        cover()
        screen = .game
    }

    func cover() {
        update { $0.coverSecret() }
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

enum Launch {
    static var fresh: Bool { ProcessInfo.processInfo.arguments.contains("-freshStart") }
    static var players: Int? {
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of: "-players"), args.indices.contains(index + 1) else { return nil }
        return Int(args[index + 1])
    }
    static var stack: String? {
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of: "-stack"), args.indices.contains(index + 1) else { return nil }
        return args[index + 1]
    }
}
