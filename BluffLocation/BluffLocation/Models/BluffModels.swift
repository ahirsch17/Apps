import Foundation

/// How a round finished.
enum Outcome: Equatable {
  case spyCaught
  case wrongPerson(String)
  case tie
  case spyGuessed(String)
  case spyMissed(String)
  case timeUp
  case spyLeft
  case stopped

  /// nil when nobody won, such as a round the host stopped.
  var spyWins: Bool? {
    switch self {
    case .spyCaught, .spyMissed: return false
    case .wrongPerson, .tie, .spyGuessed, .timeUp: return true
    case .spyLeft, .stopped: return nil
    }
  }
}

/// Everything one phone knows about the room, built only from server events.
struct Room: Equatable {
  enum Stage: Equatable { case lobby, playing, over }

  var code: String
  var me: String
  var players: [String] = []
  var minutes = 8
  var stage: Stage = .lobby

  var isSpy = false
  /// What this player may see. The spy gets it only once the round is over.
  var location: String?
  private var secret: String?
  var spy: String?
  var starter: String?
  var endsAt: Date?
  var locations: [String] = Place.all.map(\.name)
  var voters: Set<String> = []
  var myVote: String?
  var outcome: Outcome?

  /// The server lists players in the order they joined, so the first one runs the room.
  var host: String? { players.first }
  var isHost: Bool { host == me }
  static let minimumPlayers = 3

  init(code: String, me: String) {
    self.code = code
    self.me = me
  }

  var canStart: Bool { players.count >= Self.minimumPlayers }
  var suspects: [String] { players.filter { $0 != me } }
  var votesNeeded: Int { max(1, players.count - 1) }

  mutating func apply(_ event: String, _ data: [String: Any], now: Date = Date()) {
    if let room = data["room"] as? String, room != code { return }
    if let minutes = (data["time_limit_minutes"] ?? data["minutes"]) as? Int { self.minutes = minutes }

    switch event {
    case "player_joined", "player_left":
      if let list = data["players"] as? [String] { players = list }
      if stage == .playing, let spy, !players.contains(spy) { finish(.spyLeft) }

    case "game_started":
      let state = data["room_state"] as? [String: Any]
      if let list = state?["players"] as? [String] { players = list }
      if let list = data["locations"] as? [String], !list.isEmpty { locations = list }
      stage = .playing
      spy = data["spy"] as? String
      starter = data["starter"] as? String
      isSpy = spy == me
      secret = data["location"] as? String
      location = isSpy ? nil : secret
      endsAt = now.addingTimeInterval(Double(minutes) * 60)
      voters = []
      myVote = nil
      outcome = nil

    case "role_assignment":
      isSpy = data["is_spy"] as? Bool ?? ((data["role"] as? String) == "spy")
      secret = data["location"] as? String ?? secret
      location = isSpy ? nil : secret

    case "state_sync":
      if let list = data["players"] as? [String] { players = list }
      if let left = (data["time_remaining_seconds"] as? NSNumber)?.doubleValue, stage == .playing {
        endsAt = now.addingTimeInterval(left)
      }

    case "vote_recorded":
      if let votes = data["votes"] as? [String: Any] {
        voters = Set(votes.keys).subtracting([spy].compactMap { $0 })
      }

    case "vote_results":
      guard stage == .playing else { return }
      let accused = data["voted_spy"] as? String
      if data["tie_breaker"] as? Bool == true || accused == nil {
        finish(.tie)
      } else if accused == spy {
        finish(.spyCaught)
      } else {
        finish(.wrongPerson(accused ?? ""))
      }

    case "spy_guess_result":
      guard stage == .playing else { return }
      if let actual = data["actual_location"] as? String { secret = actual }
      let guess = data["guess"] as? String ?? ""
      finish(data["success"] as? Bool == true ? .spyGuessed(guess) : .spyMissed(guess))

    case "game_ended":
      guard stage == .playing else { return }
      finish(data["reason"] as? String == "time" ? .timeUp : .stopped)

    default:
      break
    }
  }

  /// The server never announces that time is up, so each phone calls it.
  mutating func tick(now: Date = Date()) {
    guard stage == .playing, let endsAt, now >= endsAt else { return }
    finish(.timeUp)
  }

  private mutating func finish(_ outcome: Outcome) {
    self.outcome = outcome
    location = secret
    stage = .over
  }
}

enum RoomCode {
  /// Codes are lowercase on the server and shown in capitals here.
  static func clean(_ text: String) -> String {
    String(text.lowercased().filter { $0.isASCII && ($0.isLetter || $0.isNumber) }.prefix(6))
  }
}

/// A place on the map, with the picture and color its postcard uses.
struct Place: Equatable {
  let name: String
  let symbol: String
  let color: UInt32

  static func named(_ name: String) -> Place {
    all.first { $0.name.caseInsensitiveCompare(name) == .orderedSame }
      ?? Place(name: name, symbol: "mappin.and.ellipse", color: 0xE5382D)
  }

  static let all: [Place] = [
    .init(name: "Hotel", symbol: "bed.double.fill", color: 0xB5562F),
    .init(name: "Hospital", symbol: "cross.case.fill", color: 0xD8433B),
    .init(name: "Corporate Party", symbol: "briefcase.fill", color: 0x3E5C76),
    .init(name: "Restaurant", symbol: "fork.knife", color: 0xC2452D),
    .init(name: "School", symbol: "backpack.fill", color: 0xE08E1B),
    .init(name: "Supermarket", symbol: "cart.fill", color: 0x3F8F4F),
    .init(name: "Beach", symbol: "beach.umbrella.fill", color: 0x1E9BB3),
    .init(name: "Movie Theatre", symbol: "popcorn.fill", color: 0xA62B34),
    .init(name: "Circus", symbol: "tent.fill", color: 0xD9482B),
    .init(name: "Airport", symbol: "airplane", color: 0x2F78A8),
    .init(name: "Coffee Shop", symbol: "cup.and.saucer.fill", color: 0x7A4B2E),
    .init(name: "Gym", symbol: "dumbbell.fill", color: 0x39434D),
    .init(name: "Library", symbol: "books.vertical.fill", color: 0x7B5B33),
    .init(name: "Museum", symbol: "building.columns.fill", color: 0x8A7348),
    .init(name: "Zoo", symbol: "pawprint.fill", color: 0x5B8C3A),
    .init(name: "Amusement Park", symbol: "ticket.fill", color: 0xE0692A),
    .init(name: "Cruise Ship", symbol: "ferry.fill", color: 0x1F6F8B),
    .init(name: "Casino", symbol: "suit.spade.fill", color: 0x1F6B45),
    .init(name: "Subway", symbol: "tram.fill", color: 0x4A5A66),
    .init(name: "Spa / Salon", symbol: "leaf.fill", color: 0x4F9A7E),
    .init(name: "Police Station", symbol: "light.beacon.max.fill", color: 0x27517A),
    .init(name: "Fire Station", symbol: "flame.fill", color: 0xCF3A22),
    .init(name: "University Campus", symbol: "graduationcap.fill", color: 0x7A2E35),
    .init(name: "Shopping Mall", symbol: "bag.fill", color: 0xC9583F),
    .init(name: "Concert", symbol: "guitars.fill", color: 0x9A3B26),
    .init(name: "Talent Show", symbol: "music.mic", color: 0xC27A12),
    .init(name: "Nightclub", symbol: "figure.dance", color: 0x263746),
    .init(name: "Camping Site", symbol: "tent.2.fill", color: 0x47703B),
    .init(name: "Aquarium", symbol: "fish.fill", color: 0x18839A),
    .init(name: "Wedding Reception", symbol: "birthday.cake.fill", color: 0xB8894A),
  ]
}
