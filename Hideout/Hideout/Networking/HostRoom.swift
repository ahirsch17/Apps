import Foundation

/// The rules of one game, run on the host's phone.
/// Each player is known by the connection they speak on, never by a name they claim.
@MainActor
final class HostRoom {
  struct Timing {
    var secondsPerMinute: Double = 60
    /// How long a seat waits for a phone that dropped out of the lobby.
    var lobbyGrace: Double = 25
    /// How long a round waits for a spy who dropped out.
    var spyGrace: Double = 60
    /// How long a vote, or a final accusation, waits before moving on without the rest.
    var voteLimit: Double = 60
    /// How long a final accusation waits for someone whose phone is away.
    var awayLimit: Double = 10
    /// How long a revealed spy has to name a place.
    var guessLimit: Double = 120
  }

  private struct Seat {
    var name: String
    var token: String
    var peer: String?
  }

  private enum Status: String { case waiting, started, ended }

  let code: String
  let host: String
  private(set) var minutes: Int
  private(set) var settings = MatchSettings()
  private var status = Status.waiting
  private var seats: [Seat] = []
  private var removed: Set<String> = []

  private var roundID = 0
  private var roundPlayers: [String] = []
  private var spy: String?
  private var place: String?
  private var roles: [String: String] = [:]
  private var starter: String?
  private var endsAt = Date.distantPast
  private var pausedLeft: Double?
  private var result: (event: String, data: [String: Any])?

  private var matchRound = 0
  private var matchOver = false
  private(set) var scores: [String: Int] = [:]
  private var usedPlaces: Set<String> = []
  private var lastSpy: String?

  private var asker: String?
  private var lastAsker: String?
  /// Who has been asked and still owes a yes or no.
  private var asked: String?
  private var question: Int?
  private var lastQuestion: Int?
  private var lastYes: Bool?
  private var lastAnswerer: String?
  private var turn = 0
  private var used: Set<String> = []
  private var accusation: Accusation?
  private var accusationCount = 0
  private var ballots: [String: Bool] = [:]
  private var failed: Accusation?
  private var finale = false
  private var finalQueue: [String] = []
  private var revealed = false

  private var timer: Task<Void, Never>?
  private var stepTimer: Task<Void, Never>?
  private var graces: [String: Task<Void, Never>] = [:]
  private let timing: Timing
  private let hostPeer: String
  private var closed = false

  /// Delivers one event to one connection.
  var emit: (_ peer: String, _ event: String, _ data: [String: Any]) -> Void = { _, _, _ in }
  /// Hangs up on a connection that is no longer welcome.
  var drop: (_ peer: String) -> Void = { _ in }
  /// Lets practice and tests choose who is the spy, where, and who asks first.
  var chooseSpy: (([String]) -> String)?
  var choosePlace: (() -> String)?
  var chooseStarter: (([String]) -> String)?

  init(code: String, host: String, peer: String, token: String, minutes: Int, timing: Timing = Timing()) {
    self.code = code
    self.host = host
    self.hostPeer = peer
    self.minutes = Self.clamp(minutes)
    self.timing = timing
    seats = [Seat(name: host, token: token, peer: peer)]
  }

  static func clamp(_ minutes: Int) -> Int {
    min(max(minutes, Room.minuteRange.lowerBound), Room.minuteRange.upperBound)
  }

  var playerNames: [String] { seats.map(\.name) }
  /// For practice mode and tests only. Never sent to a guest during a round.
  var currentSpy: String? { spy }
  var currentPlace: String? { place }
  private var connectedNames: [String] { seats.filter { $0.peer != nil }.map(\.name) }
  private var connected: Set<String> { Set(connectedNames) }
  private var clockRunning: Bool { status == .started && accusation == nil && !finale && !revealed }

  private var match: [String: Any] {
    var data = settings.payload
    data["time_limit_minutes"] = minutes
    data["scores"] = scores
    data["match_round"] = matchRound
    data["match_over"] = matchOver
    data["host"] = host
    return data
  }

  func open() {
    emit(hostPeer, "room_created", match.merging(["room": code, "players": playerNames]) { $1 })
  }

  func handle(_ event: String, _ data: [String: Any], from peer: String) {
    guard !closed else { return }
    if event == "join_game" { return join(data, peer: peer) }
    guard let seat = seats.first(where: { $0.peer == peer }) else {
      return fail(peer, "not_member", "You are not in this game.")
    }
    let user = seat.name
    let inRound = ["ask", "question", "answer", "skip_turn", "accuse", "ballot", "pass_final", "reveal_spy", "guess_location"]
    if inRound.contains(event), let id = data["round_id"] as? Int, id != roundID { return }

    switch event {
    case "leave_game": leave(user)
    case "sync_state": sync(user, peer: peer)
    case "start_game": if requireHost(peer) { start() }
    case "update_time_limit":
      guard requireHost(peer), status != .started, let value = data["minutes"] as? Int else { return }
      minutes = Self.clamp(value)
      broadcast("time_limit_updated", ["minutes": minutes])
    case "update_settings":
      guard requireHost(peer), status != .started else { return }
      var next = settings
      next.read(data)
      if matchRound > 0, !matchOver { next.rounds = settings.rounds }
      guard next != settings else { return broadcast("settings_updated", settings.payload) }
      settings = next
      broadcast("settings_updated", settings.payload)
    case "end_game":
      guard requireHost(peer), status == .started else { return }
      if let id = data["round_id"] as? Int, id != roundID { return }
      if data["reason"] as? String == "time" {
        guard clockRunning, Date() >= endsAt.addingTimeInterval(-0.5) else { return }
        timeUp()
      } else {
        finish(.stopped, "game_ended", ["reason": "stopped"])
      }
    case "kick_player":
      guard requireHost(peer), let target = data["target"] as? String, target != host else { return }
      kick(target)
    case "ask": ask(user, data["target"] as? String, peer: peer)
    case "question": pose(user, data["id"] as? Int, peer: peer)
    case "answer": reply(user, data["yes"] as? Bool, peer: peer)
    case "skip_turn":
      guard clockRunning, roundPlayers.contains(user) else { return }
      if let asked, !connected.contains(asked), let asker {
        // The person who owes the answer is away. The asker keeps the turn and picks someone else.
        clearQuestion()
        self.asker = asker
        publish()
        return
      }
      guard let asker, !connected.contains(asker) else { return }
      moveTurn(awayFrom: asker)
      publish()
    case "accuse": accuse(user, data["target"] as? String, peer: peer)
    case "ballot": vote(user, data["yes"] as? Bool, id: data["id"] as? Int)
    case "pass_final":
      guard status == .started, finale, accusation == nil, finalQueue.first == user else { return }
      nextFinal()
    case "reveal_spy": revealSpy(user, peer: peer)
    case "guess_location": guess(user, data["location"] as? String, peer: peer)
    default: break
    }
  }

  /// A connection went away without saying goodbye.
  func lost(_ peer: String) {
    guard !closed, let index = seats.firstIndex(where: { $0.peer == peer }) else { return }
    let name = seats[index].name
    seats[index].peer = nil
    if status == .started {
      broadcast("player_left", ["user": name])
      if name == spy {
        hold(name, for: timing.spyGrace) { [weak self] in
          guard let self, self.status == .started, self.spy == name else { return }
          self.finish(.spyLeft, "game_ended", ["reason": "spy_left"])
        }
      }
      if accusation != nil { tallyIfReady() }
      else if finale, finalQueue.first == name { armFinal() }
      else if !clockRunning || name == asker { publish() }
      if status == .started, accusation != nil { publish() }
    } else {
      hold(name, for: timing.lobbyGrace) { [weak self] in self?.remove(name) }
    }
  }

  func close() {
    guard !closed else { return }
    for seat in seats where seat.peer != hostPeer {
      if let peer = seat.peer { emit(peer, "room_closed", ["room": code, "host": host]) }
    }
    closed = true
    timer?.cancel()
    stepTimer?.cancel()
    graces.values.forEach { $0.cancel() }
    graces = [:]
  }

  /// Sends an extra event to everyone. Used by practice mode for its conversation.
  func announce(_ event: String, _ data: [String: Any]) {
    guard !closed else { return }
    broadcast(event, data)
  }

  // MARK: Seats

  private func join(_ data: [String: Any], peer: String) {
    guard data["room"] as? String == code else { return fail(peer, "not_found", "Game not found.") }
    guard let token = data["token"] as? String, !token.isEmpty, token.count <= 64 else {
      return fail(peer, "bad_request", "That didn't work.")
    }
    guard !removed.contains(token) else { return fail(peer, "removed", "The host removed you from this game.") }

    if let index = seats.firstIndex(where: { $0.token == token }) {
      let name = seats[index].name
      if let old = seats[index].peer, old != peer { drop(old) }
      seats[index].peer = peer
      graces.removeValue(forKey: name)?.cancel()
      welcome(name, peer: peer)
      if status == .started, finale, accusation == nil, finalQueue.first == name { armFinal() }
      return
    }

    guard !seats.contains(where: { $0.peer == peer }) else { return }
    let name = NameRules.clean(data["user"] as? String ?? "")
    if let problem = NameRules.problem(name) { return fail(peer, "bad_name", problem.message) }
    if seats.contains(where: { NameRules.same($0.name, name) }) {
      return fail(peer, "name_taken", "Someone in that game is already called \(name).")
    }
    guard status != .started else { return fail(peer, "in_progress", "A round is on. Join when it ends.") }
    guard seats.count < Room.maximumPlayers else {
      return fail(peer, "full", "That game is full. Hideout fits up to \(Room.maximumPlayers) players.")
    }
    seats.append(Seat(name: name, token: token, peer: peer))
    welcome(name, peer: peer)
  }

  private func welcome(_ name: String, peer: String) {
    let list = status == .started ? connectedNames : playerNames
    let data = match.merging(["user": name, "players": list]) { $1 }
    broadcast("player_joined", data)
    emit(peer, "joined_room", data.merging(["room": code]) { $1 })
  }

  private func leave(_ name: String) {
    if name == host { return close() }
    guard status == .started else { return remove(name) }
    seats.removeAll { $0.name == name }
    let index = roundPlayers.firstIndex(of: name) ?? 0
    roundPlayers.removeAll { $0 == name }
    ballots[name] = nil
    scores[name] = nil
    graces.removeValue(forKey: name)?.cancel()
    broadcast("player_left", ["user": name, "players": roundPlayers, "in_game": true])
    if name == spy { return finish(.spyLeft, "game_ended", ["reason": "spy_left"]) }
    guard roundPlayers.count >= 2 else { return finish(.stopped, "game_ended", ["reason": "stopped"]) }

    if asked == name {
      asked = nil
      question = nil
    }
    if asker == name {
      asker = roundPlayers[index % roundPlayers.count]
      lastAsker = nil
      asked = nil
      question = nil
      turn += 1
    }
    if lastAsker == name { lastAsker = nil }
    if starter == name { starter = roundPlayers[index % roundPlayers.count] }
    let wasFinal = finalQueue.first == name
    finalQueue.removeAll { $0 == name }

    if let current = accusation {
      if current.suspect == name || current.by == name {
        // The accusation falls apart. Whoever made it gets that chance back.
        if !finale, current.by != name { used.remove(current.by) }
        endAccusation()
        if finale { return advanceFinal() }
        resumeClock()
        return publish()
      }
      tallyIfReady()
      if status == .started, accusation != nil { publish() }
      return
    }
    if finale, wasFinal { return advanceFinal() }
    publish()
  }

  private func kick(_ name: String) {
    guard let seat = seats.first(where: { $0.name == name }) else { return }
    removed.insert(seat.token)
    if let peer = seat.peer {
      emit(peer, "kicked", ["room": code])
      drop(peer)
    }
    leave(name)
  }

  private func remove(_ name: String) {
    graces.removeValue(forKey: name)?.cancel()
    guard seats.contains(where: { $0.name == name }) else { return }
    seats.removeAll { $0.name == name }
    if !matchOver { scores[name] = nil }
    broadcast("player_left", ["user": name, "players": playerNames, "in_game": false, "scores": scores])
  }

  private func hold(_ name: String, for seconds: Double, then action: @escaping @MainActor () -> Void) {
    graces[name]?.cancel()
    graces[name] = Task { [weak self] in
      try? await Task.sleep(for: .seconds(seconds))
      guard !Task.isCancelled, let self, !self.closed else { return }
      self.graces[name] = nil
      action()
    }
  }

  // MARK: Rounds

  private func start() {
    guard status != .started else { return }
    let players = connectedNames
    guard players.count >= Room.minimumPlayers else {
      return fail(hostPeer, "too_few", "You need at least three players.")
    }
    // Anyone still reconnecting misses this round.
    for seat in seats where seat.peer == nil { remove(seat.name) }

    if matchOver || matchRound == 0 {
      matchRound = 0
      matchOver = false
      scores = [:]
      usedPlaces = []
      lastSpy = nil
    }
    matchRound += 1
    scores = Dictionary(uniqueKeysWithValues: players.map { ($0, scores[$0] ?? 0) })

    roundID += 1
    status = .started
    roundPlayers = players
    result = nil
    used = []
    accusation = nil
    ballots = [:]
    failed = nil
    finale = false
    finalQueue = []
    revealed = false
    pausedLeft = nil
    lastAsker = nil
    asked = nil
    question = nil
    lastQuestion = nil
    lastYes = nil
    lastAnswerer = nil
    turn = 0
    stepTimer?.cancel()

    // Last round's spy opens the questions.
    let first = chooseStarter?(players) ?? lastSpy.flatMap { players.contains($0) ? $0 : nil } ?? players.randomElement()!
    starter = first
    asker = first

    let chosenSpy = chooseSpy?(players) ?? players.randomElement()!
    spy = chosenSpy
    lastSpy = chosenSpy
    var fresh = Place.all.map(\.name).filter { !usedPlaces.contains($0) }
    if fresh.isEmpty { usedPlaces = []; fresh = Place.all.map(\.name) }
    let chosenPlace = choosePlace?() ?? fresh.randomElement()!
    place = chosenPlace
    usedPlaces.insert(chosenPlace)

    roles = [:]
    if settings.roles {
      let dealt = Place.named(chosenPlace).roles.shuffled()
      for (index, player) in players.filter({ $0 != chosenSpy }).enumerated() where !dealt.isEmpty {
        roles[player] = dealt[index % dealt.count]
      }
    }

    let length = Double(minutes) * timing.secondsPerMinute
    runClock(length)

    let table = self.table
    for seat in seats {
      guard let peer = seat.peer else { continue }
      var data = match
      data["room"] = code
      data["round_id"] = roundID
      data["starter"] = first
      data["time_remaining_seconds"] = length
      data["locations"] = Place.all.map(\.name)
      data["room_state"] = ["players": players]
      data["is_spy"] = seat.name == chosenSpy
      data["table"] = table
      if seat.name != chosenSpy {
        data["location"] = chosenPlace
        if let role = roles[seat.name] { data["role"] = role }
      }
      emit(peer, "game_started", data)
    }
  }

  // MARK: Clock

  private func runClock(_ length: Double) {
    pausedLeft = nil
    endsAt = Date().addingTimeInterval(length)
    timer?.cancel()
    let id = roundID
    timer = Task { [weak self] in
      try? await Task.sleep(for: .seconds(length))
      guard !Task.isCancelled, let self, self.roundID == id, self.clockRunning, !self.closed else { return }
      self.timeUp()
    }
  }

  private func stopClock() {
    guard pausedLeft == nil else { return }
    pausedLeft = max(0, endsAt.timeIntervalSinceNow)
    timer?.cancel()
    timer = nil
  }

  private func resumeClock() {
    guard let left = pausedLeft else { return }
    if left <= 0 { return timeUp() }
    runClock(left)
  }

  private func after(_ seconds: Double, _ action: @escaping @MainActor (HostRoom) -> Void) {
    stepTimer?.cancel()
    stepTimer = Task { [weak self] in
      try? await Task.sleep(for: .seconds(seconds))
      guard !Task.isCancelled, let self, self.status == .started, !self.closed else { return }
      action(self)
    }
  }

  // MARK: Questions

  private func ask(_ user: String, _ target: String?, peer: String) {
    guard clockRunning, roundPlayers.contains(user) else { return }
    guard user == asker else { return fail(peer, "not_your_turn", "It's \(asker ?? "someone else")'s turn to ask.") }
    guard asked == nil else { return fail(peer, "question_open", "Wait for the answer.") }
    guard let target, target != user, roundPlayers.contains(target) else {
      return fail(peer, "bad_target", "Pick another player.")
    }
    guard target != lastAsker else { return fail(peer, "bad_target", "\(target) just asked you. Ask someone else.") }
    asked = target
    question = nil
    publish()
  }

  private func pose(_ user: String, _ id: Int?, peer: String) {
    guard clockRunning, user == asker, asked != nil, question == nil else { return }
    guard let id, Conversation.question(id) != nil else { return fail(peer, "bad_question", "Pick a yes or no question.") }
    question = id
    publish()
  }

  private func reply(_ user: String, _ yes: Bool?, peer: String) {
    guard clockRunning, let asked, user == asked, let question, let asker, let yes else { return }
    lastQuestion = question
    lastYes = yes
    lastAnswerer = user
    lastAsker = asker
    self.asker = asked
    self.asked = nil
    self.question = nil
    turn += 1
    publish()
  }

  private func clearQuestion() {
    asked = nil
    question = nil
  }

  private func moveTurn(awayFrom name: String) {
    let here = connected
    let index = roundPlayers.firstIndex(of: name) ?? 0
    for offset in 1...max(1, roundPlayers.count) {
      let candidate = roundPlayers[(index + offset) % roundPlayers.count]
      if here.contains(candidate), candidate != name {
        asker = candidate
        lastAsker = nil
        clearQuestion()
        turn += 1
        return
      }
    }
  }

  // MARK: Accusations

  private func accuse(_ user: String, _ target: String?, peer: String) {
    guard status == .started, roundPlayers.contains(user) else { return }
    guard !revealed else { return fail(peer, "no_accusation", "The spy has already stepped forward.") }
    guard accusation == nil else { return fail(peer, "no_accusation", "A vote is already happening.") }
    if finale {
      guard finalQueue.first == user else { return fail(peer, "no_accusation", "Wait for your turn to accuse.") }
    } else {
      guard !used.contains(user) else {
        return fail(peer, "no_accusation", "You've used your accusation. You can accuse again when time is up.")
      }
    }
    guard let target, target != user, roundPlayers.contains(target) else {
      return fail(peer, "bad_vote", "Pick another player.")
    }
    clearQuestion()
    if !finale {
      used.insert(user)
      stopClock()
    }
    accusationCount += 1
    failed = nil
    accusation = Accusation(id: accusationCount, by: user, suspect: target, voted: [user])
    ballots = [user: true]
    let id = accusationCount
    after(timing.voteLimit) { room in
      guard room.accusation?.id == id else { return }
      room.settle()
    }
    tallyIfReady()
    if status == .started, accusation?.id == id { publish() }
  }

  private func vote(_ user: String, _ yes: Bool?, id: Int?) {
    guard status == .started, let current = accusation, let yes else { return }
    if let id, id != current.id { return }
    guard roundPlayers.contains(user), user != current.suspect, ballots[user] == nil else { return }
    ballots[user] = yes
    tallyIfReady()
    if status == .started, accusation?.id == current.id { publish() }
  }

  private var needed: [String] {
    guard let current = accusation else { return [] }
    let here = connected
    return roundPlayers.filter { $0 != current.suspect && (here.contains($0) || ballots[$0] != nil) }
  }

  private func tallyIfReady() {
    guard status == .started, accusation != nil else { return }
    guard needed.allSatisfy({ ballots[$0] != nil }) else { return }
    settle()
  }

  private func settle() {
    guard let current = accusation else { return }
    let voters = needed
    let unanimous = !voters.isEmpty && voters.allSatisfy { ballots[$0] == true }
    if unanimous {
      let outcome: Outcome = current.suspect == spy ? .spyCaught : .wrongPerson(current.suspect)
      return finish(outcome, "vote_results", ["voted_spy": current.suspect, "accuser": current.by], accuser: current.by)
    }
    failed = current
    endAccusation()
    if finale { return nextFinal() }
    resumeClock()
    if !finale { publish() }
  }

  private func endAccusation() {
    accusation = nil
    ballots = [:]
    stepTimer?.cancel()
    stepTimer = nil
  }

  // MARK: Time up

  private func timeUp() {
    guard status == .started, !finale else { return }
    timer?.cancel()
    timer = nil
    pausedLeft = 0
    finale = true
    clearQuestion()
    failed = nil
    let start = starter.flatMap { roundPlayers.firstIndex(of: $0) } ?? 0
    finalQueue = Array(roundPlayers[start...] + roundPlayers[..<start])
    advanceFinal()
  }

  private func nextFinal() {
    stepTimer?.cancel()
    if !finalQueue.isEmpty { finalQueue.removeFirst() }
    advanceFinal()
  }

  private func advanceFinal() {
    guard status == .started else { return }
    guard !finalQueue.isEmpty else { return finish(.timeUp, "game_ended", ["reason": "time"]) }
    armFinal()
    publish()
  }

  private func armFinal() {
    guard let name = finalQueue.first else { return }
    after(connected.contains(name) ? timing.voteLimit : min(timing.awayLimit, timing.voteLimit)) { room in
      guard room.finale, room.accusation == nil, room.finalQueue.first == name else { return }
      room.nextFinal()
    }
  }

  // MARK: Spy

  private func revealSpy(_ user: String, peer: String) {
    guard status == .started else { return }
    guard user == spy else { return fail(peer, "not_spy", "Only the spy can do that.") }
    guard !revealed else { return }
    guard clockRunning else { return fail(peer, "clock_stopped", "The spy can only step forward while the clock is running.") }
    revealed = true
    failed = nil
    stopClock()
    after(timing.guessLimit) { room in
      guard room.revealed else { return }
      room.finish(.spyMissed(""), "spy_guess_result", ["guessed_by": user, "guess": "", "success": false])
    }
    publish()
  }

  private func guess(_ user: String, _ location: String?, peer: String) {
    guard status == .started else { return }
    guard user == spy else { return fail(peer, "not_spy", "Only the spy can guess the place.") }
    guard clockRunning || revealed else {
      return fail(peer, "clock_stopped", "The spy can only guess while the clock is running.")
    }
    guard let location, let chosen = Place.all.first(where: { $0.name.caseInsensitiveCompare(location) == .orderedSame }) else {
      return fail(peer, "bad_guess", "Pick a place from the list.")
    }
    let success = chosen.name == place
    finish(success ? .spyGuessed(chosen.name) : .spyMissed(chosen.name), "spy_guess_result", [
      "guessed_by": user, "guess": chosen.name, "success": success,
    ])
  }

  // MARK: Ending

  private func finish(_ outcome: Outcome, _ event: String, _ data: [String: Any], accuser: String? = nil) {
    guard status == .started, let spy else { return }
    status = .ended
    timer?.cancel()
    timer = nil
    stepTimer?.cancel()
    stepTimer = nil
    accusation = nil
    ballots = [:]
    finale = false
    finalQueue = []
    revealed = false

    // A round that was called off doesn't count toward the game.
    let earned = Scoring.points(outcome, players: roundPlayers, spy: spy, accuser: accuser)
    for (player, points) in earned where scores[player] != nil { scores[player, default: 0] += points }
    if outcome.spyWins == nil {
      matchRound -= 1
    }
    matchOver = matchRound >= settings.rounds

    var payload = data.merging(match) { a, _ in a }
    payload["earned"] = earned
    payload["room"] = code
    payload["round_id"] = roundID
    payload["spy"] = spy
    payload["location"] = place ?? ""
    result = (event, payload)
    broadcast(event, payload)
    // Phones that are still away get a short while to come back before their seat is freed.
    for seat in seats where seat.peer == nil {
      let name = seat.name
      hold(name, for: timing.lobbyGrace) { [weak self] in self?.remove(name) }
    }
  }

  // MARK: State

  /// What everyone at the table can see.
  private var table: [String: Any] {
    var data: [String: Any] = [
      "round_id": roundID, "turn": turn, "used": Array(used).sorted(),
      "finale": finale, "running": clockRunning,
      "left": pausedLeft ?? max(0, endsAt.timeIntervalSinceNow),
    ]
    if let asker { data["asker"] = asker }
    if let lastAsker { data["last_asker"] = lastAsker }
    if let asked { data["asked"] = asked }
    if let question { data["question"] = question }
    if let lastQuestion { data["last_question"] = lastQuestion }
    if let lastYes { data["last_yes"] = lastYes }
    if let lastAnswerer { data["last_answerer"] = lastAnswerer }
    if let accusation {
      data["accusation"] = [
        "id": accusation.id, "by": accusation.by, "suspect": accusation.suspect,
        "voted": Array(ballots.keys).sorted(),
      ] as [String: Any]
    }
    if let failed { data["failed"] = ["id": failed.id, "by": failed.by, "suspect": failed.suspect] as [String: Any] }
    if finale, let first = finalQueue.first { data["final_accuser"] = first }
    if revealed, let spy { data["revealed"] = spy }
    return data
  }

  private func publish() {
    guard status == .started else { return }
    broadcast("table", table)
  }

  private func sync(_ user: String, peer: String) {
    var data = match
    data["room"] = code
    data["status"] = status.rawValue
    data["round_id"] = roundID
    data["players"] = status == .started ? connectedNames : playerNames
    data["is_spy"] = user == spy
    if status == .started {
      data["round_players"] = roundPlayers
      if let starter { data["starter"] = starter }
      data["table"] = table
      if user != spy {
        if let place { data["location"] = place }
        if let role = roles[user] { data["role"] = role }
      }
      if let mine = ballots[user] { data["my_ballot"] = mine }
    } else if let result {
      data["result"] = ["event": result.event, "data": result.data]
    }
    emit(peer, "state_sync", data)
  }

  // MARK: Delivery

  private func requireHost(_ peer: String) -> Bool {
    if peer == hostPeer { return true }
    fail(peer, "host_only", "Only the host can do that.")
    return false
  }

  private func broadcast(_ event: String, _ data: [String: Any]) {
    var payload = data
    payload["room"] = code
    for seat in seats { if let peer = seat.peer { emit(peer, event, payload) } }
  }

  private func fail(_ peer: String, _ code: String, _ message: String) {
    emit(peer, "error", ["code": code, "message": message])
  }
}
