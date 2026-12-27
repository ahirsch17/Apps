import SwiftUI
import UIKit

@MainActor
final class BluffLocationStore: ObservableObject {
  @Published var room: Room?
  @Published var isConnected = false
  /// True while waiting for the server to open or join a room.
  @Published var isEntering = false
  @Published var message: String?

  private static let server = URL(string: "https://websocketgames-exb2gqfbc8bdcng3.centralus-01.azurewebsites.net")!
  private let socket: GameLink
  private var name = ""
  private var joining: String?
  private var waiting: [(String, [String: Any])] = []
  private var entryTimeout: Task<Void, Never>?
  private var rejoining: Task<Void, Never>?
  private let retry: Duration
  private var backgroundTask = UIBackgroundTaskIdentifier.invalid
  private var wentAway: Date?
  /// The last game this phone was in, so getting back is one tap.
  private(set) var lastCode = ""

  init(link: GameLink? = nil, retry: Duration = .seconds(4)) {
    socket = link ?? BluffLocationSocket(url: Self.server)
    self.retry = retry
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
    if let room, socket.isConnected { socket.send("leave_game", ["room": room.code, "user": room.me]) }
    close(nil)
  }

  /// Leaving alone keeps the seat on the server, and it would wait for a vote that never comes.
  /// Closing the connection is what frees it.
  private func close(_ message: String?) {
    rejoining?.cancel()
    entryTimeout?.cancel()
    isEntering = false
    waiting = []
    room = nil
    self.message = message
    socket.disconnect()
  }

  /// Switching to Messages to send the code must not close the game, so the connection is held as long as iOS allows.
  func scene(_ phase: ScenePhase) {
    switch phase {
    case .background:
      wentAway = Date()
      guard room != nil, backgroundTask == .invalid else { return }
      backgroundTask = UIApplication.shared.beginBackgroundTask { [weak self] in self?.endBackgroundTask() }
    case .active:
      endBackgroundTask()
      if room != nil, let wentAway, Date().timeIntervalSince(wentAway) > 20 { socket.reconnect() }
      wentAway = nil
    default:
      break
    }
  }

  private func endBackgroundTask() {
    guard backgroundTask != .invalid else { return }
    UIApplication.shared.endBackgroundTask(backgroundTask)
    backgroundTask = .invalid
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
    if room == nil { isConnected = true } else { rejoin() }
    let queued = waiting
    waiting = []
    for (event, payload) in queued { socket.send(event, payload) }
  }

  /// Until the server notices the old connection is dead, a new one is let in but hears nothing.
  /// Being announced to the room is the proof that we're really back, so keep asking until then.
  private func rejoin() {
    rejoining?.cancel()
    rejoining = Task { [weak self] in
      while !Task.isCancelled {
        guard let self, let room = self.room, self.socket.isConnected else { return }
        self.socket.send("join_game", ["room": room.code, "user": room.me])
        try? await Task.sleep(for: self.retry)
      }
    }
  }

  private func sync(_ code: String) { socket.send("sync_state", ["room": code, "user": room?.me ?? name]) }

  private func open(_ code: String) {
    entryTimeout?.cancel()
    isEntering = false
    guard room?.code != code else { return }
    room = Room(code: code, me: name)
    lastCode = code.uppercased()
    isConnected = true
  }

  private func receive(_ event: String, _ data: [String: Any]) {
    switch event {
    case "error":
      let text = (data["message"] as? String ?? "").lowercased()
      if let room, text.contains("already in room") {
        // We came back after a dropped connection; the seat is still ours.
        sync(room.code)
        return
      }
      if let room, text.contains("not found") {
        rejoining?.cancel()
        // The server closes a game the moment it's empty. A host still waiting for friends just gets a new one.
        if room.stage == .lobby, room.players == [room.me] {
          socket.send("create_game", ["user": room.me, "time_limit_minutes": room.minutes])
        } else {
          close("That game has closed.")
        }
        return
      }
      entryTimeout?.cancel()
      isEntering = false
      if text.contains("not found") {
        message = "No game with that code."
      } else if text.contains("already in room") {
        message = "Someone in that game is already called \(name)."
      } else if text.contains("at least 3") {
        message = "You need three players."
      } else {
        message = "That didn't work. Try again."
      }
    case "room_created":
      guard let code = data["room"] as? String else { return }
      let old = room
      open(code)
      room?.players = [name]
      if let old, old.code != code {
        room?.minutes = old.minutes
        message = "The old code expired while you were away. Send this one."
      }
    case "player_joined", "joined_room":
      // The player list can arrive just before the join is confirmed.
      if isEntering, let code = data["room"] as? String, code == joining {
        // Joining in the middle of a round: check first, because the vote would wait for us.
        if data["role"] as? String == "observer" { return sync(code) }
        open(code)
      }
      room?.apply(event, data)
      if event == "player_joined", let room, data["room"] as? String == room.code, data["user"] as? String == room.me, rejoining != nil {
        rejoining?.cancel()
        rejoining = nil
        isConnected = true
        sync(room.code)
      }
    case "state_sync":
      if isEntering, let code = data["room"] as? String, code == joining {
        if data["status"] as? String == "started" {
          lastCode = code.uppercased()
          return close("A round is on. Join when it ends.")
        }
        open(code)
      }
      guard let current = room, data["room"] as? String == current.code else { return }
      if current.missedStart(data) { return close("They started without you. Join when this round ends.") }
      room?.apply(event, data)
      // A vote sent just as the connection dropped never arrived.
      if let room, room.stage == .playing, let vote = room.myVote, !room.voters.contains(room.me) { accuse(vote) }
    case "player_left":
      room?.apply(event, data)
      // The server only counts when a vote comes in, so if the last person it waited for left, vote again.
      if let room, room.shouldRepeatVote, let vote = room.myVote { accuse(vote) }
    default:
      room?.apply(event, data)
    }
  }

  #if DEBUG
  /// Loses the connection the way a dead signal does. For tests.
  func drop() { socket.reconnect() }
  #endif
}
