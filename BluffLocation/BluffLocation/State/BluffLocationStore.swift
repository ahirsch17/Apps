import SwiftUI

@MainActor
final class BluffLocationStore: ObservableObject {
  @Published var room: Room?
  @Published var isConnected = false
  /// True while waiting for the server to open or join a room.
  @Published var isEntering = false
  @Published var message: String?

  private static let server = URL(string: "https://websocketgames-exb2gqfbc8bdcng3.centralus-01.azurewebsites.net")!
  private let socket = BluffLocationSocket(url: server)
  private var name = ""
  private var joining: String?
  private var waiting: [(String, [String: Any])] = []
  private var entryTimeout: Task<Void, Never>?

  init() {
    socket.onConnected = { [weak self] in self?.connected() }
    socket.onDisconnected = { [weak self] in self?.isConnected = false }
    socket.onFailed = { [weak self] in self?.isConnected = false }
    socket.onEvent = { [weak self] event, data in self?.receive(event, data) }
  }

  func connect() { socket.connect() }

  func create(name: String) {
    enter(name: name)
    send("create_game", ["user": self.name, "time_limit_minutes": 8])
  }

  func join(code: String, name: String) {
    enter(name: name)
    let code = RoomCode.clean(code)
    joining = code
    send("join_game", ["room": code, "user": self.name])
  }

  func leave() {
    if let room { send("leave_game", ["room": room.code, "user": room.me]) }
    room = nil
    message = nil
  }

  func start() {
    guard let room else { return }
    send("start_game", ["room": room.code, "user": room.me, "time_limit_minutes": room.minutes])
  }

  func setMinutes(_ minutes: Int) {
    guard let code = room?.code, let me = room?.me else { return }
    room?.minutes = minutes
    send("update_time_limit", ["room": code, "minutes": minutes, "user": me])
  }

  func accuse(_ suspect: String) {
    guard let code = room?.code, let me = room?.me else { return }
    room?.myVote = suspect
    send("vote_spy", ["room": code, "user": me, "vote_for": suspect, "tentative": false])
  }

  func guess(_ place: String) {
    guard let room else { return }
    send("guess_location", ["room": room.code, "user": room.me, "location": place])
  }

  func tick() {
    guard let before = room, before.stage == .playing else { return }
    var after = before
    after.tick()
    guard after != before else { return }
    room = after
    if after.isHost {
      send("end_game", ["room": after.code, "user": after.me, "reason": "time"])
    }
  }

  // MARK: - Private

  private func enter(name: String) {
    self.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
    message = nil
    isEntering = true
    waiting = []
    entryTimeout?.cancel()
    entryTimeout = Task { [weak self] in
      try? await Task.sleep(for: .seconds(15))
      guard let self, !Task.isCancelled, self.isEntering else { return }
      self.isEntering = false
      self.waiting = []
      self.message = "Can't reach the game. Check your connection and try again."
    }
  }

  /// Anything sent before the connection opens is kept and sent once it does.
  private func send(_ event: String, _ payload: [String: Any]) {
    if socket.isConnected {
      socket.send(event, payload)
    } else {
      waiting.append((event, payload))
      socket.connect()
    }
  }

  private func connected() {
    isConnected = true
    if let room { socket.send("join_game", ["room": room.code, "user": room.me]) }
    let queued = waiting
    waiting = []
    for (event, payload) in queued { socket.send(event, payload) }
  }

  private func open(_ code: String) {
    entryTimeout?.cancel()
    isEntering = false
    guard room?.code != code else { return }
    room = Room(code: code, me: name)
  }

  private func receive(_ event: String, _ data: [String: Any]) {
    switch event {
    case "error":
      let text = (data["message"] as? String ?? "").lowercased()
      if let room, text.contains("already in room") {
        // We came back after a dropped connection; the seat is still ours.
        socket.send("sync_state", ["room": room.code, "user": room.me])
        return
      }
      entryTimeout?.cancel()
      isEntering = false
      if text.contains("not found") {
        message = room == nil ? "No game with that code." : "This game has closed."
      } else if text.contains("already in room") {
        message = "Someone in that game is already called \(name)."
      } else if text.contains("at least 3") {
        message = "You need three players."
      } else {
        message = "That didn't work. Try again."
      }
    case "room_created":
      guard let code = data["room"] as? String else { return }
      open(code)
      room?.players = [name]
    case "player_joined", "joined_room":
      // The player list can arrive just before the join is confirmed.
      if isEntering, let code = data["room"] as? String, code == joining { open(code) }
      room?.apply(event, data)
    default:
      room?.apply(event, data)
    }
  }
}
