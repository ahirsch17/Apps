import Foundation

/// How a round finished.
enum Outcome: Equatable {
  case spyCaught
  case wrongPerson(String)
  case spyGuessed(String)
  case spyMissed(String)
  /// Time ran out and nobody was agreed on.
  case timeUp
  case spyLeft
  case stopped
  /// It finished while this phone was offline, and how isn't known.
  case missed

  /// nil when nobody won, such as a round the host stopped.
  var spyWins: Bool? {
    switch self {
    case .spyCaught, .spyMissed: return false
    case .wrongPerson, .spyGuessed, .timeUp: return true
    case .spyLeft, .stopped, .missed: return nil
    }
  }
}

/// One player names a suspect. Everyone except the suspect has to agree.
struct Accusation: Equatable {
  var id: Int
  var by: String
  var suspect: String
  /// Who has already voted. How they voted stays on the host.
  var voted: Set<String> = []
}

/// Settings chosen by the host for a whole game.
struct MatchSettings: Equatable {
  var rounds = 5
  var roles = true

  static let roundRange = 1...10

  static func clamp(_ rounds: Int) -> Int { min(max(rounds, roundRange.lowerBound), roundRange.upperBound) }

  var payload: [String: Any] { ["rounds": rounds, "roles": roles] }

  mutating func read(_ data: [String: Any]) {
    if let rounds = data["rounds"] as? Int { self.rounds = Self.clamp(rounds) }
    if let roles = data["roles"] as? Bool { self.roles = roles }
  }
}

enum Scoring {
  /// Points for one finished round.
  static func points(_ outcome: Outcome, players: [String], spy: String, accuser: String?) -> [String: Int] {
    switch outcome {
    case .spyCaught, .spyMissed:
      var earned: [String: Int] = [:]
      for player in players where player != spy { earned[player] = player == accuser ? 2 : 1 }
      return earned
    case .timeUp: return [spy: 2]
    case .wrongPerson, .spyGuessed: return [spy: 4]
    case .spyLeft, .stopped, .missed: return [:]
    }
  }

  /// Everyone sharing the top score.
  static func leaders(_ scores: [String: Int]) -> [String] {
    guard let top = scores.values.max() else { return [] }
    return scores.filter { $0.value == top }.keys.sorted()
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
  var settings = MatchSettings()
  var stage: Stage = .lobby

  var isSpy = false
  /// What this player may see. The spy gets it only once the round is over.
  var location: String?
  var role: String?
  private var secret: String?
  /// Known to the spy during the round, and to everyone once it is over.
  var spy: String?
  var starter: String?
  var endsAt: Date?
  /// Seconds left while the clock is stopped.
  var pausedLeft: Double?
  var round: Int?
  var matchRound = 0
  var locations: [String] = Place.all.map(\.name)

  /// Whose turn it is to ask a question.
  var asker: String?
  /// Who just asked the asker. They can't be asked straight back.
  var lastAsker: String?
  /// Who owes a yes or no. The turn stays with the asker until that answer is in.
  var asked: String?
  var questionID: Int?
  var lastQuestion: Int?
  var lastYes: Bool?
  var lastAnswerer: String?
  var turn = 0
  var accusationsUsed: Set<String> = []
  var accusation: Accusation?
  var myBallot: Bool?
  /// Time is up. This player gets the next final accusation.
  var finalAccuser: String?
  var finale = false
  var spyRevealed = false
  /// The last accusation that didn't get everyone's agreement.
  var failed: Accusation?

  var outcome: Outcome?
  var accuser: String?
  var scores: [String: Int] = [:]
  var earned: [String: Int] = [:]
  var matchOver = false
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
  var clockRunning: Bool { stage == .playing && accusation == nil && !finale && !spyRevealed }
  var myTurn: Bool { clockRunning && asker == me && asked == nil }
  var owesAnswer: Bool { clockRunning && asked == me && questionID != nil }
  var questionTargets: [String] { suspects.filter { $0 != lastAsker } }
  var canAccuse: Bool {
    guard stage == .playing, accusation == nil, !spyRevealed else { return false }
    if finale { return finalAccuser == me }
    return !accusationsUsed.contains(me)
  }
  var canGuess: Bool { stage == .playing && isSpy && accusation == nil && !finale }
  var voters: [String] {
    guard let accusation else { return [] }
    return players.filter { $0 != accusation.suspect && (!away.contains($0) || accusation.voted.contains($0)) }
  }
  var mayVote: Bool {
    guard let accusation, accusation.suspect != me else { return false }
    return myBallot == nil && !accusation.voted.contains(me)
  }
  var leaders: [String] { Scoring.leaders(scores) }

  func secondsLeft(now: Date = Date()) -> Double {
    if let pausedLeft { return pausedLeft }
    guard let endsAt else { return 0 }
    return max(0, endsAt.timeIntervalSince(now))
  }

  mutating func apply(_ event: String, _ data: [String: Any], now: Date = Date()) {
    if let room = data["room"] as? String, room != code { return }
    if let minutes = (data["time_limit_minutes"] ?? data["minutes"]) as? Int { self.minutes = minutes }
    if let host = data["host"] as? String { namedHost = host }
    settings.read(data)
    if let scores = data["scores"] as? [String: Int] { self.scores = scores }
    if let matchRound = data["match_round"] as? Int { self.matchRound = matchRound }
    if let matchOver = data["match_over"] as? Bool { self.matchOver = matchOver }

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
        accusation?.voted.remove(user)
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
      isSpy = data["is_spy"] as? Bool ?? false
      spy = isSpy ? me : nil
      secret = isSpy ? nil : data["location"] as? String
      location = secret
      role = isSpy ? nil : data["role"] as? String
      asker = starter
      lastAsker = nil
      asked = nil
      questionID = nil
      turn = 0
      accusationsUsed = []
      accusation = nil
      myBallot = nil
      finalAccuser = nil
      finale = false
      spyRevealed = false
      failed = nil
      pausedLeft = nil
      outcome = nil
      accuser = nil
      earned = [:]
      let length = (data["time_remaining_seconds"] as? NSNumber)?.doubleValue ?? Double(minutes) * 60
      endsAt = now.addingTimeInterval(length)
      if let table = data["table"] as? [String: Any] { readTable(table, now: now) }

    case "table":
      guard stage == .playing else { return }
      if let id = data["round_id"] as? Int, let round, id != round { return }
      readTable(data, now: now)

    case "state_sync":
      let list = data["players"] as? [String] ?? players
      let sameRound = round == nil || data["round_id"] as? Int == round
      guard stage == .playing else { return seat(list) }
      if let seated = data["round_players"] as? [String], sameRound, data["status"] as? String == "started" {
        players = seated
      }
      if data["status"] as? String == "started" || data["result"] == nil {
        seat(list)
      }
      if sameRound, data["status"] as? String == "started" {
        if !isSpy, let place = data["location"] as? String { secret = place; location = place }
        if !isSpy { role = data["role"] as? String ?? role }
        if let table = data["table"] as? [String: Any] { readTable(table, now: now) }
        if let mine = data["my_ballot"] as? Bool { myBallot = mine }
        else if let accusation, !accusation.voted.contains(me) { myBallot = nil }
      }
      if data["status"] as? String == "ended" {
        if sameRound, let result = data["result"] as? [String: Any],
           let name = result["event"] as? String, let payload = result["data"] as? [String: Any] {
          apply(name, payload, now: now)
        }
        if stage == .playing { finish(.missed) }
        if let scores = data["scores"] as? [String: Int] { self.scores = scores }
        players = list
        away = []
      }

    case "vote_results":
      guard stage == .playing else { return }
      reveal(data)
      accuser = data["accuser"] as? String
      let accused = data["voted_spy"] as? String ?? ""
      finish(accused == spy ? .spyCaught : .wrongPerson(accused))

    case "spy_guess_result":
      guard stage == .playing else { return }
      reveal(data)
      let guess = data["guess"] as? String ?? ""
      finish(data["success"] as? Bool == true ? .spyGuessed(guess) : .spyMissed(guess))

    case "game_ended":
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
  func missedStart(_ data: [String: Any]) -> Bool {
    guard data["status"] as? String == "started" else { return false }
    guard stage == .playing else { return true }
    if let round, let current = data["round_id"] as? Int { return round != current }
    return false
  }

  private mutating func readTable(_ data: [String: Any], now: Date) {
    asker = data["asker"] as? String
    lastAsker = data["last_asker"] as? String
    asked = data["asked"] as? String
    questionID = data["question"] as? Int
    lastQuestion = data["last_question"] as? Int
    lastYes = data["last_yes"] as? Bool
    lastAnswerer = data["last_answerer"] as? String
    turn = data["turn"] as? Int ?? 0
    accusationsUsed = Set(data["used"] as? [String] ?? [])
    let next = Self.readAccusation(data["accusation"])
    if next?.id != accusation?.id { myBallot = nil }
    accusation = next
    finale = data["finale"] as? Bool ?? false
    finalAccuser = data["final_accuser"] as? String
    failed = Self.readAccusation(data["failed"])
    spyRevealed = data["revealed"] as? String != nil
    if let named = data["revealed"] as? String { spy = named }
    let left = (data["left"] as? NSNumber)?.doubleValue ?? 0
    if data["running"] as? Bool ?? true {
      pausedLeft = nil
      endsAt = now.addingTimeInterval(left)
    } else {
      pausedLeft = left
    }
  }

  private static func readAccusation(_ value: Any?) -> Accusation? {
    guard let data = value as? [String: Any], let id = data["id"] as? Int,
          let by = data["by"] as? String, let suspect = data["suspect"] as? String else { return nil }
    return Accusation(id: id, by: by, suspect: suspect, voted: Set(data["voted"] as? [String] ?? []))
  }

  /// During a round nobody new sits down, and anyone missing is only away.
  private mutating func seat(_ list: [String]) {
    if stage == .playing { away = Set(players).subtracting(list) } else { players = list }
  }

  private mutating func reveal(_ data: [String: Any]) {
    if let named = data["spy"] as? String { spy = named }
    if let place = data["location"] as? String { secret = place }
    if let earned = data["earned"] as? [String: Int] { self.earned = earned }
  }

  private mutating func finish(_ outcome: Outcome) {
    self.outcome = outcome
    location = secret
    stage = .over
    accusation = nil
    myBallot = nil
    finale = false
    finalAccuser = nil
    spyRevealed = false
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
