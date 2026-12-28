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
  /// It finished while this phone was offline, and how isn't known.
  case missed

  /// nil when nobody won, such as a round the host stopped.
  var spyWins: Bool? {
    switch self {
    case .spyCaught, .spyMissed: return false
    case .wrongPerson, .tie, .spyGuessed, .timeUp: return true
    case .spyLeft, .stopped, .missed: return nil
    }
  }
}

/// Everything one phone knows about the room, built only from host events.
struct Room: Equatable {
  enum Stage: Equatable { case lobby, playing, over }

  var code: String
  var me: String
  var players: [String] = []
  /// Offline in the middle of a round. They keep their seat and their role until it ends.
  var away: Set<String> = []
  var minutes = 8
  var stage: Stage = .lobby

  var isSpy = false
  /// What this player may see. The spy gets it only once the round is over.
  var location: String?
  private var secret: String?
  /// Known to the spy during the round, and to everyone once it is over.
  var spy: String?
  var starter: String?
  var endsAt: Date?
  var round: Int?
  var locations: [String] = Place.all.map(\.name)
  var voters: Set<String> = []
  var myVote: String?
  var outcome: Outcome?
  private var namedHost: String?

  var host: String? { namedHost ?? players.first { !away.contains($0) } }
  var isHost: Bool { host == me }
  static let minimumPlayers = 3
  static let maximumPlayers = 8
  static let minuteRange = 3...15

  init(code: String, me: String) {
    self.code = code
    self.me = me
  }

  var canStart: Bool { players.count >= Self.minimumPlayers }
  var suspects: [String] { players.filter { $0 != me } }
  var votesNeeded: Int {
    let here = players.filter { !away.contains($0) }
    if let spy { return max(1, here.filter { $0 != spy }.count) }
    // The spy is hidden from agents, but one of the others never votes.
    return max(1, here.count - 1)
  }

  mutating func apply(_ event: String, _ data: [String: Any], now: Date = Date()) {
    if let room = data["room"] as? String, room != code { return }
    if let minutes = (data["time_limit_minutes"] ?? data["minutes"]) as? Int { self.minutes = minutes }
    if let host = data["host"] as? String { namedHost = host }

    switch event {
    case "player_joined", "joined_room":
      if let list = data["players"] as? [String] { seat(list) }

    case "player_left":
      guard let user = data["user"] as? String else { return }
      if stage != .playing {
        players.removeAll { $0 == user }
      } else if data["in_game"] as? Bool == true {
        players.removeAll { $0 == user }
        away.remove(user)
        voters.remove(user)
        if user == spy { finish(.spyLeft) }
      } else if players.contains(user) {
        // A locked phone or a lost signal. They can come back to this round.
        away.insert(user)
      }

    case "game_started":
      let state = data["room_state"] as? [String: Any]
      if let list = state?["players"] as? [String] { players = list }
      away = []
      if let list = data["locations"] as? [String], !list.isEmpty { locations = list }
      stage = .playing
      round = data["round_id"] as? Int
      starter = data["starter"] as? String
      if let named = data["spy"] as? String {
        spy = named
        isSpy = named == me
      } else {
        isSpy = data["is_spy"] as? Bool ?? false
        spy = isSpy ? me : nil
      }
      secret = data["location"] as? String
      location = isSpy ? nil : secret
      let length = (data["time_remaining_seconds"] as? NSNumber)?.doubleValue ?? Double(minutes) * 60
      endsAt = now.addingTimeInterval(length)
      voters = []
      myVote = nil
      outcome = nil

    case "role_assignment":
      isSpy = data["is_spy"] as? Bool ?? ((data["role"] as? String) == "spy")
      if isSpy { spy = me }
      secret = data["location"] as? String ?? secret
      location = isSpy ? nil : secret

    case "state_sync":
      let list = data["players"] as? [String] ?? players
      let sameRound = round == nil || data["round_id"] as? Int == round
      if stage == .over, outcome == .timeUp, sameRound, let result = data["result"] as? [String: Any] {
        reveal(result["data"] as? [String: Any] ?? [:])
      }
      guard stage == .playing else { return seat(list) }
      if let seated = data["round_players"] as? [String], sameRound, data["status"] as? String == "started" {
        players = seated
      }
      if sameRound, let left = (data["time_remaining_seconds"] as? NSNumber)?.doubleValue {
        endsAt = now.addingTimeInterval(left)
      }
      if data["status"] as? String == "started" || data["result"] == nil {
        seat(list)
      }
      let votes = (data["votes"] as? [String: String] ?? [:]).filter { $0.key != spy }
      if sameRound {
        voters = (data["voters"] as? [String]).map(Set.init) ?? Set(votes.keys)
        if data["status"] as? String == "started" {
          if let mine = data["my_vote"] as? String { myVote = mine }
          if let vote = myVote, !players.contains(vote) { myVote = nil }
          if !isSpy, let place = data["location"] as? String { secret = place; location = place }
        }
      }
      if data["status"] as? String == "ended" {
        if sameRound, let result = data["result"] as? [String: Any],
           let name = result["event"] as? String, let payload = result["data"] as? [String: Any] {
          apply(name, payload, now: now)
        }
        if stage == .playing {
          if let place = data["location"] as? String { secret = place }
          finish(Self.result(of: votes, spy: spy, voters: list.filter { $0 != spy }.count))
        }
        players = list
        away = []
      }

    case "vote_recorded":
      guard stage == .playing else { return }
      if let cleared = data["cleared"] as? [String], cleared.contains(me) { myVote = nil }
      if let list = data["voters"] as? [String] {
        voters = Set(list)
      } else if let votes = data["votes"] as? [String: Any] {
        voters = Set(votes.keys).subtracting([spy].compactMap { $0 })
      }

    case "vote_results":
      guard stage == .playing else { return }
      reveal(data)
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
      reveal(data)
      if let actual = data["actual_location"] as? String { secret = actual }
      let guess = data["guess"] as? String ?? ""
      finish(data["success"] as? Bool == true ? .spyGuessed(guess) : .spyMissed(guess))

    case "game_ended":
      if stage == .over, outcome == .timeUp { reveal(data) }
      guard stage == .playing else { return }
      reveal(data)
      switch data["reason"] as? String {
      case "time": finish(.timeUp)
      case "spy_left": finish(.spyLeft)
      default: finish(.stopped)
      }

    default:
      break
    }
  }

  /// True when the host is in a round this phone never saw begin.
  func missedStart(_ data: [String: Any], now: Date = Date()) -> Bool {
    guard data["status"] as? String == "started" else { return false }
    guard stage == .playing, let endsAt else { return true }
    if let round, let current = data["round_id"] as? Int { return round != current }
    guard let left = (data["time_remaining_seconds"] as? NSNumber)?.doubleValue else { return false }
    return abs(endsAt.timeIntervalSince(now) - left) > 10
  }

  /// During a round nobody new sits down, and anyone missing is only away.
  private mutating func seat(_ list: [String]) {
    if stage == .playing { away = Set(players).subtracting(list) } else { players = list }
  }

  private mutating func reveal(_ data: [String: Any]) {
    if let named = data["spy"] as? String { spy = named }
    if let place = data["location"] as? String { secret = place }
    if stage == .over { location = secret }
  }

  /// Works out a vote that finished while this phone was offline.
  private static func result(of votes: [String: String], spy: String?, voters: Int) -> Outcome {
    guard !votes.isEmpty, votes.count >= voters else { return .missed }
    let tally = Dictionary(grouping: votes.values, by: { $0 }).mapValues(\.count)
    let top = tally.filter { $0.value == tally.values.max() }
    guard top.count == 1, let accused = top.first?.key else { return .tie }
    return accused == spy ? .spyCaught : .wrongPerson(accused)
  }

  mutating func tick(now: Date = Date()) {
    guard stage == .playing, let endsAt, now >= endsAt else { return }
    finish(.timeUp)
  }

  private mutating func finish(_ outcome: Outcome) {
    self.outcome = outcome
    location = secret
    stage = .over
    players.removeAll { away.contains($0) }
    away = []
  }
}

enum RoomCode {
  static let length = 6
  /// No 0/o or 1/i/l, so a code read aloud across the table is easy to type.
  static let alphabet = Array("abcdefghjkmnpqrstuvwxyz23456789")

  static func clean(_ text: String) -> String {
    String(text.lowercased().filter { $0.isASCII && ($0.isLetter || $0.isNumber) }.prefix(length))
  }

  static func random() -> String {
    String((0..<length).map { _ in alphabet.randomElement()! })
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
    .init(name: "Bowling Alley", symbol: "figure.bowling", color: 0x1F6B45),
    .init(name: "Subway", symbol: "tram.fill", color: 0x4A5A66),
    .init(name: "Spa / Salon", symbol: "leaf.fill", color: 0x4F9A7E),
    .init(name: "Police Station", symbol: "light.beacon.max.fill", color: 0x27517A),
    .init(name: "Fire Station", symbol: "flame.fill", color: 0xCF3A22),
    .init(name: "University Campus", symbol: "graduationcap.fill", color: 0x7A2E35),
    .init(name: "Shopping Mall", symbol: "bag.fill", color: 0xC9583F),
    .init(name: "Concert", symbol: "guitars.fill", color: 0x9A3B26),
    .init(name: "Talent Show", symbol: "music.mic", color: 0xC27A12),
    .init(name: "Farm", symbol: "carrot.fill", color: 0x6B7A2A),
    .init(name: "Camping Site", symbol: "tent.2.fill", color: 0x47703B),
    .init(name: "Aquarium", symbol: "fish.fill", color: 0x18839A),
    .init(name: "Wedding Reception", symbol: "birthday.cake.fill", color: 0xB8894A),
  ]
}
