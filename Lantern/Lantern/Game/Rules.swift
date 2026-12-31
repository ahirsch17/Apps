import Foundation

enum Role: String, Codable {
    case villager, hunter, seer, guardian

    var title: String {
        switch self {
        case .villager: return "Villager"
        case .hunter: return "Hunter"
        case .seer: return "Seer"
        case .guardian: return "Guardian"
        }
    }
}

enum Winner: String, Codable { case village, hunters }

struct Person: Codable, Equatable, Identifiable {
    var id: Int
    var name: String
    var role: Role
    var alive: Bool = true
}

enum Step: String, Codable {
    case handoff, night, dawn, day, vote, votes, over
}

struct Game: Codable, Equatable {
    var people: [Person]
    var step: Step = .handoff
    var voting = false
    var turn: Int = 0
    var hunterPick: Int?
    var guarded: Int?
    var lastGuard: Int?
    var seen: String?
    var votes: [Int: Int] = [:]
    var winner: Winner?
    var note: String = ""
    var log: [String] = []

    var living: [Person] { people.filter(\.alive) }
    func name(_ id: Int) -> String { people[id].name }
}

enum Rules {
    static func hunterCount(_ players: Int) -> Int { players >= 7 ? 2 : 1 }

    static func newGame(names: [String], stack: Bool = false) -> Game {
        var roles = Array(repeating: Role.villager, count: names.count)
        roles[0] = .hunter
        if hunterCount(names.count) > 1 { roles[1] = .hunter }
        roles[names.count - 2] = .seer
        roles[names.count - 1] = .guardian
        if !stack { roles.shuffle() }
        let people = names.enumerated().map { Person(id: $0.offset, name: $0.element, role: roles[$0.offset]) }
        var game = Game(people: people)
        game.turn = game.living.first!.id
        game.note = "Night falls. Pass the phone to \(game.name(game.turn))."
        return game
    }
}

extension Game {
    mutating func takePhone() {
        guard step == .handoff else { return }
        step = voting ? .vote : .night
        note = voting ? "Vote in private." : "Only you should see this."
    }

    /// A secret left on screen is covered again, so the next person has to take the phone.
    mutating func coverSecret() {
        switch step {
        case .night, .vote:
            step = .handoff
            note = voting ? "Pass the phone to \(name(turn)) to vote." : "Pass the phone to \(name(turn))."
        default:
            break
        }
    }

    mutating func finishNightTurn(target: Int?) {
        guard step == .night else { return }
        let me = people[turn]
        switch me.role {
        case .hunter:
            guard let target, people[target].alive, people[target].role != .hunter else { return }
            hunterPick = target
        case .guardian:
            guard let target, people[target].alive, target != lastGuard else { return }
            guarded = target
        case .seer:
            guard let target, people[target].alive, target != turn else { return }
            seen = people[target].role == .hunter ? "\(name(target)) is a Hunter." : "\(name(target)) is not a Hunter."
            note = seen!
            return
        case .villager:
            break
        }
        advanceNight()
    }

    mutating func leaveSeen() {
        guard step == .night, seen != nil else { return }
        advanceNight()
    }

    mutating func beginDay() {
        guard step == .dawn else { return }
        votes = [:]
        voting = true
        turn = living.first!.id
        step = .handoff
        note = "Pass the phone to \(name(turn)) to vote."
    }

    mutating func cast(_ target: Int) {
        guard step == .vote, people[target].alive, target != turn else { return }
        votes[turn] = target
        if votes.count == living.count {
            step = .votes
            note = "The votes are in."
        } else {
            turn = nextLiving(after: turn)
            step = .handoff
            note = "Pass the phone to \(name(turn)) to vote."
        }
    }

    mutating func settleVote() {
        guard step == .votes else { return }
        let tally = Dictionary(grouping: votes.values, by: { $0 }).mapValues(\.count)
        let top = tally.values.max() ?? 0
        let leaders = tally.filter { $0.value == top }.map(\.key)
        if leaders.count == 1, let out = leaders.first {
            people[out].alive = false
            log.append("\(name(out)) was sent home.")
            note = "\(name(out)) was sent home."
        } else {
            log.append("The vote tied. No one left.")
            note = "The vote tied. No one left."
        }
        votes = [:]
        if finishIfOver() { return }
        startNight()
    }

    private mutating func advanceNight() {
        seen = nil
        if let next = living.map(\.id).first(where: { $0 > turn }) {
            turn = next
            step = .handoff
            note = "Pass the phone to \(name(turn))."
        } else {
            resolveNight()
        }
    }

    private mutating func resolveNight() {
        lastGuard = guarded
        if let hunterPick, hunterPick != guarded {
            people[hunterPick].alive = false
            log.append("\(name(hunterPick)) is out of the game.")
            note = "\(name(hunterPick)) is out of the game."
        } else if hunterPick != nil {
            log.append("Everyone is still here.")
            note = "Everyone is still here."
        } else {
            note = "Everyone is still here."
        }
        hunterPick = nil
        guarded = nil
        seen = nil
        if finishIfOver() { return }
        step = .dawn
    }

    private mutating func startNight() {
        hunterPick = nil
        guarded = nil
        seen = nil
        voting = false
        turn = living.first!.id
        step = .handoff
        note = "Night falls. Pass the phone to \(name(turn))."
    }

    private mutating func finishIfOver() -> Bool {
        let hunters = living.filter { $0.role == .hunter }.count
        let others = living.count - hunters
        if hunters == 0 {
            winner = .village
            note = "The village found every Hunter."
        } else if hunters >= others {
            winner = .hunters
            note = "The Hunters have the village."
        } else {
            return false
        }
        step = .over
        log.append(note)
        return true
    }

    private var hunters: [Int] { people.filter { $0.role == .hunter }.map(\.id) }

    private func nextLiving(after id: Int) -> Int {
        living.map(\.id).first { $0 > id } ?? living.first!.id
    }

    func partners(_ id: Int) -> [String] {
        guard people[id].role == .hunter else { return [] }
        return people.filter { $0.role == .hunter && $0.id != id }.map(\.name)
    }
}
