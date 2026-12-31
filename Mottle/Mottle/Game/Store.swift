import Foundation
import SwiftUI

@MainActor
final class Store: ObservableObject {
    static let shared = Store()

    @Published var screen: Screen = .home
    @Published var unlocked: Int
    @Published var levelNumber: Int
    @Published var game: Game
    @Published var grabbing = false

    enum Screen { case home, play }

    private let unlockedKey = "mottle.unlocked"
    private let levelKey = "mottle.level"
    private var grabID = 0
    private var instantGrab: Bool {
        ProcessInfo.processInfo.arguments.contains("-autoplay")
    }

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
        stopGrab()
        levelNumber = number
        game = Game.start(level)
        screen = .play
        persist()
    }

    func place(_ column: Int) {
        guard !grabbing else { return }
        var next = game
        guard next.release(level, column: column) else { return }
        game = next
        if instantGrab {
            next.settle(level)
            game = next
            finishMove()
            return
        }
        grabbing = true
        grabID += 1
        let id = grabID
        let playing = level
        Task { await grab(id: id, level: playing) }
    }

    func restart() {
        stopGrab()
        game = Game.start(level)
        persist()
    }

    func autoplay() {
        stopGrab()
        game = Game.start(level)
        for column in level.solution {
            place(column)
        }
    }

    private func grab(id: Int, level: Level) async {
        var cursor = 0
        while id == grabID {
            var next = game
            guard next.takeCube(level, cursor: &cursor) else { break }
            game = next
            try? await Task.sleep(nanoseconds: 70_000_000)
        }
        guard id == grabID else { return }
        var done = game
        done.finishGrab(level)
        game = done
        grabbing = false
        finishMove()
    }

    private func finishMove() {
        if game.isWon(level) {
            unlocked = max(unlocked, min(Levels.all.count, levelNumber + 1))
        }
        persist()
    }

    private func stopGrab() {
        grabID += 1
        grabbing = false
    }

    private func persist() {
        UserDefaults.standard.set(unlocked, forKey: unlockedKey)
        UserDefaults.standard.set(levelNumber, forKey: levelKey)
    }
}
