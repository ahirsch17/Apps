import Foundation

enum TeamColor: String, Codable, CaseIterable, Hashable {
    case green, purple

    var name: String { self == .green ? "Green" : "Purple" }
    var opposite: TeamColor { self == .green ? .purple : .green }
}

enum CardType: String, Codable, Hashable {
    case green, purple, neutral, mole

    init(team: TeamColor) { self = team == .green ? .green : .purple }
}

/// Someone in the random team picker. The game itself never needs to know who is playing.
struct Player: Identifiable, Hashable {
    var id = UUID()
    var name: String
    var team: TeamColor
}

struct GameCard: Identifiable, Codable, Hashable {
    var id: Int
    var word: String
    var type: CardType
    var revealed = false
}

struct Clue: Codable, Hashable {
    var word: String
    /// 0 or `unlimited` when expert clues are on.
    var number: Int
    var team: TeamColor

    static let unlimited = -1
    var isUnlimited: Bool { number <= 0 }
    var label: String { number == Self.unlimited ? "∞" : "\(number)" }
    var guesses: Int { isUnlimited ? GameLogic.boardSize : number + 1 }
}

struct GameState: Codable, Equatable {
    /// Who should be holding the phone right now.
    enum Phase: String, Codable {
        case passToEncoder, clue, passToTeam, guess, over
    }

    enum Ending: Codable, Equatable {
        case foundAll
        case mole
    }

    var cards: [GameCard]
    var turn: TeamColor
    var phase: Phase = .passToEncoder
    var clues: [Clue] = []
    var guessesLeft = 0
    var guessesMade = 0
    var winner: TeamColor?
    var ending: Ending?
    /// Seconds each turn gets, or nil for no timer.
    var turnSeconds: Int?
    var deadline: Date?
    /// The board is on the TV, and both encoders share this phone. Nobody passes it around.
    var onTV = false
    /// Time left on a stopped clock, while the TV is away.
    var pausedLeft: TimeInterval?

    /// Expert clues and the foul penalty. Optional so older saved games still load.
    var expert: Bool?
    var isExpert: Bool { expert == true }
    /// This turn's handler may open one of their own cards after calling a foul.
    var foulBonus: Bool?
    var hasFoulBonus: Bool { foulBonus == true }
    var clue: Clue? { clues.last }

    /// A foul can only be called on a clue nobody has guessed on yet.
    var canFoul: Bool { isExpert && (phase == .passToTeam || phase == .guess) && guessesMade == 0 }

    /// Right guesses so far this turn. A card still turning over doesn't count yet, or the marks would spoil it.
    func rightGuesses(turningOver: Bool) -> Int { max(0, guessesMade - (turningOver ? 1 : 0)) }

    /// Which of its team's drawings a card turns into. No two cards share one.
    func face(_ card: GameCard) -> String {
        "\(card.type.rawValue)\(cards.filter { $0.type == card.type && $0.id < card.id }.count)"
    }

    func left(_ team: TeamColor) -> Int {
        cards.filter { $0.type == CardType(team: team) && !$0.revealed }.count
    }
}
