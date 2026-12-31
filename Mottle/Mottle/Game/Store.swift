import Foundation
import SwiftUI

@MainActor
final class Store: ObservableObject {
    static let shared = Store()

    @Published var screen: Screen = .home
    @Published var unlocked: Int
    @Published var levelNumber: Int
    @Published var game: Game
    @Published var walkers: [Walker] = []
    @Published var herdMoving = false

    enum Screen { case home, play }

    private let unlockedKey = "mottle.unlocked"
    private let levelKey = "mottle.level"
    private var herdID = 0
    private var claimed: Set<Int> = []
    private let animalsPerPen = 4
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
        stopHerd()
        levelNumber = number
        game = Game.start(level)
        screen = .play
        persist()
    }

    func place(_ column: Int) {
        var next = game
        guard next.release(level, column: column) else { return }
        game = next
        if instantGrab {
            next.settle(level)
            game = next
            finishMove()
            return
        }
        if !herdMoving { startHerd() }
    }

    func restart() {
        stopHerd()
        game = Game.start(level)
        persist()
    }

    func autoplay() {
        stopHerd()
        game = Game.start(level)
        for column in level.solution {
            place(column)
        }
    }

    private func startHerd() {
        herdID += 1
        let id = herdID
        herdMoving = true
        let playing = level
        Task { await runHerd(id: id, level: playing) }
    }

    private func runHerd(id: Int, level: Level) async {
        while id == herdID {
            let now = Date()
            pickUpArrivals(now: now, level: level)
            walkers.removeAll { $0.finished(at: now) }
            dispatch(level: level, now: now)
            retireEmptyPens()
            if walkers.isEmpty && !canDispatch(level: level) {
                herdMoving = false
                finishMove()
                return
            }
            try? await Task.sleep(nanoseconds: 40_000_000)
        }
    }

    private func pickUpArrivals(now: Date, level: Level) {
        for index in walkers.indices where !walkers[index].pickedUp {
            guard now.timeIntervalSince(walkers[index].departed) >= Walker.outbound else { continue }
            let cell = walkers[index].cell
            let penID = walkers[index].penID
            walkers[index].pickedUp = true
            claimed.remove(cell)
            var next = game
            next.pickUp(level, cell: cell, penID: penID)
            game = next
        }
    }

    private func dispatch(level: Level, now: Date) {
        for pen in game.bobbins {
            var out = walkers.filter { $0.penID == pen.card.id }.count
            while pen.card.count - out > 0, out < animalsPerPen {
                guard let cell = game.nextTarget(level, color: pen.card.color, claimed: claimed) else { break }
                claimed.insert(cell)
                walkers.append(
                    Walker(
                        id: UUID(),
                        penID: pen.card.id,
                        color: pen.card.color,
                        cell: cell,
                        departed: now.addingTimeInterval(Double(out) * 0.09),
                        pickedUp: false
                    )
                )
                out += 1
            }
        }
    }

    private func canDispatch(level: Level) -> Bool {
        game.bobbins.contains { pen in
            let out = walkers.filter { $0.penID == pen.card.id }.count
            return pen.card.count - out > 0 && game.nextTarget(level, color: pen.card.color, claimed: claimed) != nil
        }
    }

    private func retireEmptyPens() {
        var next = game
        next.bobbins.removeAll { pen in
            pen.card.count == 0 && !walkers.contains { $0.penID == pen.card.id }
        }
        game = next
    }

    private func finishMove() {
        if game.isWon(level) {
            unlocked = max(unlocked, min(Levels.all.count, levelNumber + 1))
        }
        persist()
    }

    private func stopHerd() {
        herdID += 1
        herdMoving = false
        walkers = []
        claimed = []
    }

    private func persist() {
        UserDefaults.standard.set(unlocked, forKey: unlockedKey)
        UserDefaults.standard.set(levelNumber, forKey: levelKey)
    }
}
