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
        if word.isEmpty { return "Type a clue" }
        if word.count > longestClue { return "Use a shorter clue" }
        if !word.allSatisfy(\.isLetter) { return "One word only" }
        if let clash = board.first(where: { !$0.revealed && related(word, $0.word.uppercased()) }) {
            return "Too close to \(clash.word.uppercased())"
        }
        return nil
    }

    /// The same word, another form of it, or one word built into the other.
    static func related(_ clue: String, _ card: String) -> Bool {
        if clue == card || stem(clue) == stem(card) { return true }
        let a = stem(clue), b = stem(card)
        if parts[card]?.contains(where: { stem($0) == a }) == true || parts[clue]?.contains(where: { stem($0) == b }) == true { return true }
        let (short, long) = clue.count < card.count ? (clue, card) : (card, clue)
        guard short.count >= 4, long.contains(short) else { return false }
        return short.count >= 5 || long.hasPrefix(short) || long.hasSuffix(short)
    }

    /// Compound and derived words whose pieces the checks below would miss.
    static let parts: [String: [String]] = [
        "BATHTUB": ["TUB"], "BIRTHDAY": ["DAY"], "BOWLING": ["BOWL"], "BROWNIE": ["BROWN"],
        "COCONUT": ["NUT"], "CUPCAKE": ["CUP"], "DENTIST": ["DENTAL"], "DOORBELL": ["DOOR", "BELL"],
        "EYEBROW": ["EYE"], "FIREMAN": ["MAN"], "FLORIST": ["FLORAL", "FLOWER"], "FREEZER": ["FREEZE", "FROZEN"],
        "GOALIE": ["GOAL"], "GRANDMA": ["GRANDMOTHER"], "GYMNAST": ["GYM", "GYMNASTICS"], "HASHTAG": ["TAG"],
        "HAYSTACK": ["HAY"], "HEADSET": ["SET"], "HOODIE": ["HOOD"], "ICEBERG": ["ICE"],
        "JOYSTICK": ["JOY"], "JUGGLER": ["JUGGLE"], "KNITTING": ["KNIT"], "LADYBUG": ["BUG"], "LAPTOP": ["LAP", "TOP"],
        "LIBRARIAN": ["LIBRARY"], "LULLABY": ["LULL"], "MAGICIAN": ["MAGIC"], "MIDNIGHT": ["NIGHT"],
        "PANCAKE": ["PAN"], "PINBALL": ["PIN"], "POPCORN": ["POP"], "RUNWAY": ["RUN", "WAY"], "SANDBOX": ["BOX"],
        "SEAHORSE": ["SEA"], "SHORTCUT": ["CUT"], "SILENCE": ["SILENT"], "SKYLARK": ["SKY"], "SMOOTHIE": ["SMOOTH"],
        "SUNSET": ["SUN", "SET"], "TEAPOT": ["TEA", "POT"], "DARTS": ["DART"], "HIGHWAY": ["WAY"],
    ]

    private static let irregular: [String: String] = [
        "TEETH": "TOOTH", "GEESE": "GOOSE", "MEN": "MAN", "CHILDREN": "CHILD", "FEET": "FOOT", "MICE": "MOUSE",
        "FROZE": "FREEZE", "WOVEN": "WEAVE", "SANG": "SING", "SUNG": "SING", "RAN": "RUN", "SWAM": "SWIM",
        "WOKE": "WAKE", "BEGAN": "BEGIN", "FLEW": "FLY", "FLOWN": "FLY", "ATE": "EAT", "EATEN": "EAT",
    ]

    /// Drops common endings, so ORBITS and ORBITING both come back to ORBIT.
    static func stem(_ word: String) -> String {
        var base = irregular[word] ?? word
        for ending in ["INGS", "ING", "IES", "IED", "ERS", "ER", "ED", "ES", "LY", "S"] where base.hasSuffix(ending) {
            let left = base.count - ending.count
            guard left >= (["S", "ING", "INGS", "ED", "ES"].contains(ending) ? 3 : 4) else { continue }
            if ending == "S", base.hasSuffix("SS") { break }
            base = String(base.dropLast(ending.count))
            if ending == "IES" || ending == "IED" { base += "Y" }
            // RUNNING comes from RUN.
            if ["INGS", "ING", "ED", "ER", "ERS"].contains(ending), base.count > 3,
               let last = base.last, base.dropLast().last == last, !"AELIOSUZ".contains(last) {
                base.removeLast()
            }
            break
        }
        if base.count > 3, base.hasSuffix("E") { base.removeLast() }
        return base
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
        let lowest = isExpert ? Clue.unlimited : 1
        let number = max(lowest, min(9, number))
        pausedLeft = nil
        foulBonus = nil
        let clue = Clue(word: word.trimmingCharacters(in: .whitespacesAndNewlines).uppercased(), number: number, team: turn)
        clues.append(clue)
        guessesLeft = clue.guesses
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
        foulBonus = nil
        deadline = nil
        pausedLeft = nil
        phase = .passToEncoder
        if onTV { open(now: now) }
    }

    /// An unfair clue ends the turn with no guesses. The other handler may then open one of their own cards.
    mutating func callFoul(now: Date = Date()) {
        guard canFoul else { return }
        endTurn(now: now)
        foulBonus = true
    }

    @discardableResult
    mutating func claimBonus(_ id: Int) -> Bool {
        guard hasFoulBonus, phase == .clue, let index = cards.firstIndex(where: { $0.id == id }),
              !cards[index].revealed, cards[index].type == CardType(team: turn) else { return false }
        cards[index].revealed = true
        foulBonus = nil
        if left(turn) == 0 { finish(winner: turn, .foundAll) }
        return true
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
