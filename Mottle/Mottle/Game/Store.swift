import Foundation
import SwiftUI

@MainActor
final class Store: ObservableObject {
    static let shared = Store()

    @Published var screen: Screen = .home
    @Published var unlocked: Int
    @Published var levelNumber: Int
    @Published var game: Game

    enum Screen { case home, play }

    private let unlockedKey = "mottle.unlocked"
    private let levelKey = "mottle.level"

    private init() {
        let saved = UserDefaults.standard.integer(forKey: unlockedKey)
        let open = max(1, saved)
        unlocked = open
        let current = max(1, UserDefaults.standard.integer(forKey: levelKey))
        let chosen = min(current, open)
        levelNumber = chosen
        game = Game.start(Levels.level(chosen))
        if ProcessInfo.processInfo.arguments.contains("-freshStart") {
            unlocked = 1
            levelNumber = 1
            game = Game.start(Levels.level(1))
            UserDefaults.standard.set(1, forKey: unlockedKey)
            UserDefaults.standard.set(1, forKey: levelKey)
        }
        if ProcessInfo.processInfo.arguments.contains("-autoplay") {
            screen = .play
            autoplay()
        }
    }

    var level: Level { Levels.level(levelNumber) }

    func open(_ number: Int) {
        guard number <= unlocked else { return }
        levelNumber = number
        game = Game.start(level)
        screen = .play
        persist()
    }

    func place(_ column: Int) {
        var next = game
        guard next.place(level, column: column) else { return }
        game = next
        if game.isWon(level) {
            unlocked = max(unlocked, min(Levels.all.count, levelNumber + 1))
        }
        persist()
    }

    func restart() {
        game = Game.start(level)
        persist()
    }

    func autoplay() {
        game = Game.start(level)
        for column in level.solution {
            place(column)
        }
    }

    private func persist() {
        UserDefaults.standard.set(unlocked, forKey: unlockedKey)
        UserDefaults.standard.set(levelNumber, forKey: levelKey)
    }
}
