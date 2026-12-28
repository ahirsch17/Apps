import Foundation

enum GameLogic {
    static let boardSize = 25
    static let longestClue = 20

    /// Nine cards for the team that starts, eight for the other, seven civilians and one mole.
    static func newGame(turnSeconds: Int?, usedWords: inout Set<String>, first: TeamColor? = nil) -> GameState {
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
            + [.mole]).shuffled()

        let cards = zip(words, types).enumerated().map { GameCard(id: $0.offset, word: $0.element.0, type: $0.element.1) }
        return GameState(cards: cards, turn: first, turnSeconds: turnSeconds)
    }

    /// nil when the clue is allowed, otherwise a short reason.
    static func problem(with clue: String, board: [GameCard]) -> String? {
        let word = clue.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if word.count < 2 { return "Type a clue" }
        if word.count > longestClue { return "Use a shorter clue" }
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
        if pausedLeft != nil { resume(now: now); return }
        deadline = turnSeconds.map { now.addingTimeInterval(Double($0)) }
    }

    mutating func give(_ word: String, _ number: Int, now: Date = Date()) {
        guard phase == .clue else { return }
        let number = max(1, min(9, number))
        pausedLeft = nil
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

    /// Puts the secret board back behind the hand-over screen. The handler's clock keeps its time.
    mutating func hideSecret(now: Date = Date()) {
        guard !onTV, phase == .clue else { return }
        pause(now: now)
        phase = .passToEncoder
    }

    /// Turns a card over. Returns its type, or nil if it couldn't be opened.
    @discardableResult
    mutating func open(card id: Int) -> CardType? {
        guard phase == .guess, let index = cards.firstIndex(where: { $0.id == id }), !cards[index].revealed else { return nil }
        cards[index].revealed = true
        guessesMade += 1
        guessesLeft -= 1
        let type = cards[index].type

        if type == .mole {
            finish(winner: turn.opposite, .mole)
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
        pausedLeft = nil
        phase = .over
    }
}

/// The random team picker.
enum Roster {
    static let maximum = 12
    static let longestName = 14

    @discardableResult
    static func add(_ name: String, to players: inout [Player]) -> Bool {
        let name = String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(longestName))
        guard !name.isEmpty, players.count < maximum else { return false }
        let green = players.filter { $0.team == .green }.count
        players.append(Player(name: name, team: green <= players.count - green ? .green : .purple))
        return true
    }

    static func remove(_ id: Player.ID, from players: inout [Player]) {
        players.removeAll { $0.id == id }
        // Taking people out shouldn't leave one team empty.
        let green = players.filter { $0.team == .green }.count
        if players.count >= 2, abs(green - (players.count - green)) > 1 { shuffle(&players) }
    }

    /// Even teams. With an odd number, chance decides who gets the extra person.
    static func shuffle(_ players: inout [Player]) {
        players.shuffle()
        let first = TeamColor.allCases.randomElement()!
        for index in players.indices { players[index].team = index % 2 == 0 ? first : first.opposite }
    }
}
