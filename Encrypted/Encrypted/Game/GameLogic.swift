import Foundation

enum GameLogic {
    static let boardSize = 25

    /// Nine cards for the team that starts, eight for the other, seven bystanders and one assassin.
    static func newGame(players: [Player], turnSeconds: Int?, usedWords: inout Set<String>, first: TeamColor? = nil) -> GameState {
        var pool = WordBank.words.filter { !usedWords.contains($0) }
        if pool.count < boardSize {
            usedWords = []
            pool = WordBank.words
        }
        let words = pool.shuffled().prefix(boardSize)
        usedWords.formUnion(words)

        let first = first ?? TeamColor.allCases.randomElement()!
        let types = (Array(repeating: CardType(team: first), count: 9)
            + Array(repeating: CardType(team: first.opposite), count: 8)
            + Array(repeating: .neutral, count: 7)
            + [.assassin]).shuffled()

        let cards = zip(words, types).enumerated().map { GameCard(id: $0.offset, word: $0.element.0, type: $0.element.1) }
        return GameState(players: players, cards: cards, turn: first, turnSeconds: turnSeconds)
    }

    /// nil when the clue is allowed, otherwise a short reason.
    static func problem(with clue: String, board: [GameCard]) -> String? {
        let word = clue.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if word.count < 2 { return "Type a clue" }
        if word.contains(where: \.isWhitespace) { return "One word only" }
        if let clash = board.first(where: { !$0.revealed && (word.contains($0.word.uppercased()) || $0.word.uppercased().contains(word)) }) {
            return "Too close to \(clash.word.uppercased())"
        }
        return nil
    }
}

extension GameState {
    /// The right person has the phone. Their clock starts now.
    mutating func open(now: Date = Date()) {
        switch phase {
        case .passToEncoder: phase = .clue
        case .passToTeam: phase = .guess
        default: return
        }
        deadline = turnSeconds.map { now.addingTimeInterval(Double($0)) }
    }

    mutating func give(_ word: String, _ number: Int, now: Date = Date()) {
        guard phase == .clue else { return }
        clues.append(Clue(word: word.trimmingCharacters(in: .whitespacesAndNewlines).uppercased(), number: number, team: turn))
        guessesLeft = number + 1
        guessesMade = 0
        deadline = nil
        phase = .passToTeam
        if onTV { open(now: now) }
    }

    /// The TV went away: stop the clock where it is.
    mutating func pause(now: Date = Date()) {
        guard let deadline else { return }
        pausedLeft = max(0, deadline.timeIntervalSince(now))
        self.deadline = nil
    }

    mutating func resume(now: Date = Date()) {
        guard let pausedLeft else { return }
        deadline = now.addingTimeInterval(pausedLeft)
        self.pausedLeft = nil
    }

    /// Turns a card over. Returns its type, or nil if it couldn't be opened.
    @discardableResult
    mutating func open(card id: Int) -> CardType? {
        guard phase == .guess, let index = cards.firstIndex(where: { $0.id == id }), !cards[index].revealed else { return nil }
        cards[index].revealed = true
        guessesMade += 1
        guessesLeft -= 1
        let type = cards[index].type

        if type == .assassin {
            finish(winner: turn.opposite, .assassin)
        } else if let done = [turn, turn.opposite].first(where: { left($0) == 0 }) {
            finish(winner: done, .foundAll)
        } else if type != CardType(team: turn) || guessesLeft == 0 {
            endTurn()
        }
        return type
    }

    mutating func endTurn(now: Date = Date()) {
        guard phase != .over else { return }
        turn = turn.opposite
        guessesLeft = 0
        deadline = nil
        pausedLeft = nil
        phase = .passToEncoder
        if onTV { open(now: now) }
    }

    /// Out of time: the turn passes.
    mutating func tick(now: Date = Date()) {
        guard let deadline, now >= deadline, phase == .clue || phase == .guess else { return }
        endTurn(now: now)
    }

    private mutating func finish(winner: TeamColor, _ ending: Ending) {
        self.winner = winner
        self.ending = ending
        deadline = nil
        phase = .over
    }
}

/// Team changes on the setup screen, keeping exactly one encoder per team.
enum Roster {
    static let maximum = 8

    static func fix(_ players: inout [Player]) {
        for team in TeamColor.allCases {
            let members = players.indices.filter { players[$0].team == team }
            let encoder = members.first { players[$0].isEncoder } ?? members.first
            for index in members { players[index].isEncoder = index == encoder }
        }
    }

    static func makeEncoder(_ id: Player.ID, in players: inout [Player]) {
        guard let team = players.first(where: { $0.id == id })?.team else { return }
        for index in players.indices where players[index].team == team {
            players[index].isEncoder = players[index].id == id
        }
    }

    static func shuffle(_ players: inout [Player]) {
        players.shuffle()
        for index in players.indices {
            players[index].team = index % 2 == 0 ? .red : .blue
            players[index].isEncoder = false
        }
        fix(&players)
    }

    static func isReady(_ players: [Player]) -> Bool {
        TeamColor.allCases.allSatisfy { team in players.filter { $0.team == team }.count >= 2 }
    }
}
