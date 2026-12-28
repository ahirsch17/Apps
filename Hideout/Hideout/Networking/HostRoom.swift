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
  private var status = Status.waiting
  private var seats: [Seat] = []
  private var removed: Set<String> = []

  private var roundID = 0
  private var roundPlayers: [String] = []
  private var spy: String?
  private var place: String?
  private var starter: String?
  private var endsAt = Date.distantPast
  private var votes: [String: String] = [:]
  private var result: (event: String, data: [String: Any])?
  private var recentPlaces: [String] = []
  private var lastSpy: String?

  private var timer: Task<Void, Never>?
  private var graces: [String: Task<Void, Never>] = [:]
  private let timing: Timing
  private let hostPeer: String
  private var closed = false

  /// Delivers one event to one connection.
  var emit: (_ peer: String, _ event: String, _ data: [String: Any]) -> Void = { _, _, _ in }
  /// Hangs up on a connection that is no longer welcome.
  var drop: (_ peer: String) -> Void = { _ in }
  /// Lets practice and tests choose who is the spy and where.
  var chooseSpy: (([String]) -> String)?
  var choosePlace: (() -> String)?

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

  func open() {
    emit(hostPeer, "room_created", ["room": code, "host": host, "time_limit_minutes": minutes, "players": playerNames])
  }

  func handle(_ event: String, _ data: [String: Any], from peer: String) {
    guard !closed else { return }
    if event == "join_game" { return join(data, peer: peer) }
    guard let seat = seats.first(where: { $0.peer == peer }) else {
      return fail(peer, "not_member", "You are not in this game.")
    }
    let user = seat.name
    switch event {
    case "leave_game": leave(user)
    case "sync_state": sync(user, peer: peer)
    case "start_game": if requireHost(peer) { start() }
    case "update_time_limit":
      guard requireHost(peer), status != .started, let value = data["minutes"] as? Int else { return }
      minutes = Self.clamp(value)
      broadcast("time_limit_updated", ["minutes": minutes])
    case "end_game":
      guard requireHost(peer), status == .started else { return }
      if let id = data["round_id"] as? Int, id != roundID { return }
      if data["reason"] as? String == "time" {
        guard Date() >= endsAt.addingTimeInterval(-1) else { return }
        finish("game_ended", ["reason": "time"])
      } else {
        finish("game_ended", ["reason": "stopped"])
      }
    case "kick_player":
      guard requireHost(peer), let target = data["target"] as? String, target != host else { return }
      kick(target)
    case "vote_spy": vote(user, for: data["vote_for"] as? String, peer: peer)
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
          self.finish("game_ended", ["reason": "spy_left"])
        }
      } else {
        tallyIfReady()
      }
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
    graces.values.forEach { $0.cancel() }
    graces = [:]
  }

  /// Sends an extra event to everyone. Used by practice mode for clues.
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
    broadcast("player_joined", ["user": name, "players": list, "host": host, "time_limit_minutes": minutes])
    emit(peer, "joined_room", ["room": code, "user": name, "host": host, "players": list, "time_limit_minutes": minutes])
  }

  private func leave(_ name: String) {
    if name == host { return close() }
    if status == .started {
      seats.removeAll { $0.name == name }
      roundPlayers.removeAll { $0 == name }
      votes[name] = nil
      graces.removeValue(forKey: name)?.cancel()
      broadcast("player_left", ["user": name, "players": roundPlayers, "in_game": true])
      // Anyone who accused the player who just left gets to choose again.
      let stale = votes.filter { $0.value == name }.map(\.key)
      if !stale.isEmpty, name != spy {
        for voter in stale { votes[voter] = nil }
        broadcast("vote_recorded", ["voters": voters, "cleared": stale])
      }
      if name == spy { return finish("game_ended", ["reason": "spy_left"]) }
      tallyIfReady()
    } else {
      remove(name)
    }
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
    broadcast("player_left", ["user": name, "players": playerNames, "in_game": false])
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

    roundID += 1
    status = .started
    roundPlayers = players
    votes = [:]
    result = nil
    let candidates = players.count > 3 ? players.filter { $0 != lastSpy } : players
    let chosenSpy = chooseSpy?(players) ?? candidates.randomElement()!
    spy = chosenSpy
    lastSpy = chosenSpy
    let fresh = Place.all.map(\.name).filter { !recentPlaces.contains($0) }
    let chosenPlace = choosePlace?() ?? fresh.randomElement()!
    place = chosenPlace
    recentPlaces = Array((recentPlaces + [chosenPlace]).suffix(10))
    starter = players.randomElement()
    let length = Double(minutes) * timing.secondsPerMinute
    endsAt = Date().addingTimeInterval(length)

    for seat in seats {
      guard let peer = seat.peer else { continue }
      var data: [String: Any] = [
        "room": code, "host": host, "round_id": roundID, "started_by": host,
        "starter": starter ?? host, "time_limit_minutes": minutes, "time_remaining_seconds": length,
        "locations": Place.all.map(\.name), "room_state": ["players": players],
        "is_spy": seat.name == chosenSpy,
      ]
      if seat.name != chosenSpy { data["location"] = chosenPlace }
      emit(peer, "game_started", data)
    }

    let id = roundID
    timer?.cancel()
    timer = Task { [weak self] in
      try? await Task.sleep(for: .seconds(length))
      guard !Task.isCancelled, let self, self.roundID == id, self.status == .started, !self.closed else { return }
      self.finish("game_ended", ["reason": "time"])
    }
  }

  private func vote(_ user: String, for target: String?, peer: String) {
    guard status == .started, roundPlayers.contains(user), user != spy else { return }
    guard let target, target != user, roundPlayers.contains(target) else {
      return fail(peer, "bad_vote", "Pick another player.")
    }
    if votes[user] == nil { votes[user] = target }
    broadcast("vote_recorded", ["voter": user, "voters": voters])
    tallyIfReady()
  }

  private var voters: [String] { roundPlayers.filter { votes[$0] != nil } }

  private func tallyIfReady() {
    guard status == .started else { return }
    let here = Set(connectedNames)
    let needed = roundPlayers.filter { $0 != spy && here.contains($0) }
    if !roundPlayers.contains(where: { $0 != spy }) { return finish("game_ended", ["reason": "stopped"]) }
    guard !needed.isEmpty, needed.allSatisfy({ votes[$0] != nil }) else { return }
    let cast = votes.filter { roundPlayers.contains($0.value) }
    let tally = Dictionary(grouping: cast.values, by: { $0 }).mapValues(\.count)
    guard let top = tally.values.max() else { return }
    let leaders = tally.filter { $0.value == top }.keys.sorted()
    finish("vote_results", [
      "voted_spy": leaders[0], "tally": tally, "tie_breaker": leaders.count > 1,
      "spy_won": leaders.count > 1 || leaders[0] != spy,
    ])
  }

  private func guess(_ user: String, _ location: String?, peer: String) {
    guard status == .started else { return }
    guard user == spy else { return fail(peer, "not_spy", "Only the spy can guess the place.") }
    guard let location, let chosen = Place.all.first(where: { $0.name.caseInsensitiveCompare(location) == .orderedSame }) else {
      return fail(peer, "bad_guess", "Pick a place from the list.")
    }
    finish("spy_guess_result", [
      "guessed_by": user, "guess": chosen.name, "success": chosen.name == place, "actual_location": place ?? "",
    ])
  }

  private func finish(_ event: String, _ data: [String: Any]) {
    guard status == .started else { return }
    status = .ended
    timer?.cancel()
    timer = nil
    var payload = data
    payload["room"] = code
    payload["round_id"] = roundID
    payload["spy"] = spy
    payload["location"] = place
    result = (event, payload)
    broadcast(event, payload)
    // Phones that are still away get a short while to come back before their seat is freed.
    for seat in seats where seat.peer == nil {
      let name = seat.name
      hold(name, for: timing.lobbyGrace) { [weak self] in self?.remove(name) }
    }
  }

  private func sync(_ user: String, peer: String) {
    var data: [String: Any] = [
      "room": code, "host": host, "status": status.rawValue, "round_id": roundID,
      "players": status == .started ? connectedNames : playerNames,
      "time_limit_minutes": minutes, "voters": voters, "is_spy": user == spy,
    ]
    if status == .started {
      data["round_players"] = roundPlayers
      data["starter"] = starter
      data["time_remaining_seconds"] = max(0, endsAt.timeIntervalSinceNow)
      if user != spy { data["location"] = place }
      if let mine = votes[user] { data["my_vote"] = mine }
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
