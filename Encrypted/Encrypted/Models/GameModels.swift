import Foundation

enum TeamColor: String, Codable, CaseIterable, Hashable {
    case red, blue

    var name: String { self == .red ? "Red" : "Blue" }
    var opposite: TeamColor { self == .red ? .blue : .red }
}

enum CardType: String, Codable, Hashable {
    case red, blue, neutral, assassin

    init(team: TeamColor) { self = team == .red ? .red : .blue }
}

struct Player: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var team: TeamColor
    /// The encoder sees the secret board and gives the clues. One per team.
    var isEncoder: Bool
}

struct GameCard: Identifiable, Codable, Hashable {
    var id: Int
    var word: String
    var type: CardType
    var revealed = false
}

struct Clue: Codable, Hashable {
    var word: String
    var number: Int
    var team: TeamColor
}

struct GameState: Codable, Equatable {
    /// Who should be holding the phone right now.
    enum Phase: String, Codable {
        case passToEncoder, clue, passToTeam, guess, over
    }

    enum Ending: Codable, Equatable {
        case foundAll
        case assassin
    }

    var players: [Player]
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

    var clue: Clue? { clues.last }

    /// Which of its team's drawings a card turns into. No two cards share one.
    func face(_ card: GameCard) -> String {
        "\(card.type.rawValue)\(cards.filter { $0.type == card.type && $0.id < card.id }.count)"
    }

    func left(_ team: TeamColor) -> Int {
        cards.filter { $0.type == CardType(team: team) && !$0.revealed }.count
    }

    func encoder(_ team: TeamColor) -> Player? {
        players.first { $0.team == team && $0.isEncoder }
    }

    func guessers(_ team: TeamColor) -> [Player] {
        players.filter { $0.team == team && !$0.isEncoder }
    }
}
