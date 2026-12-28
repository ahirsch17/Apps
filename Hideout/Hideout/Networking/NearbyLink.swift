import Foundation

/// Connects phones in the same room without a server.
/// Creating a game makes this phone the host; joining looks for the host nearby.
@MainActor
final class NearbyLink: GameLink {
  var onConnected: (() -> Void)?
  var onDisconnected: (() -> Void)?
  var onFailed: (() -> Void)?
  var onEvent: ((String, [String: Any]) -> Void)?
  private(set) var isConnected = false

  private enum Mode { case idle, ready, hosting, guest }

  private var mode = Mode.idle
  private let makeTransport: () -> PeerTransport
  private var transport: PeerTransport?
  private(set) var room: HostRoom?
  private var hostPeer: String?
  private var code = ""
  private var firstJoin: [String: Any]?
  private var joined = false
  private var generation = 0
  private let token = UUID().uuidString
  private let localPeer = "local"
  private let timing: HostRoom.Timing
  private let heartbeat: Double
  private var lastHeard: [String: Date] = [:]
  private var pulse: Task<Void, Never>?
  private var closing: [PeerTransport] = []

  /// Called once a hosted room exists, so practice and tests can shape it.
  var configureRoom: ((HostRoom) -> Void)?
  var makeCode: () -> String = RoomCode.random

  init(transport: (() -> PeerTransport)? = nil,
       timing: HostRoom.Timing = HostRoom.Timing(), heartbeat: Double = 3) {
    makeTransport = transport ?? { MultipeerTransport() }
    self.timing = timing
    self.heartbeat = heartbeat
  }

  func connect() {
    switch mode {
    case .idle:
      mode = .ready
      isConnected = true
      deliver { $0.onConnected?() }
    case .guest where hostPeer == nil:
      transport?.seek(code: code)
    default:
      break
    }
  }

  func disconnect() {
    generation += 1
    pulse?.cancel()
    pulse = nil
    room?.close()
    room = nil
    if let transport {
      transport.onPeerConnected = nil
      transport.onPeerDisconnected = nil
      transport.onData = nil
      transport.onFailure = nil
      // Give the goodbye a moment to reach the other phones.
      closing.append(transport)
      Task { [weak self] in
        try? await Task.sleep(for: .milliseconds(400))
        transport.stop()
        self?.closing.removeAll { $0 === transport }
      }
    }
    transport = nil
    hostPeer = nil
    firstJoin = nil
    joined = false
    lastHeard = [:]
    code = ""
    let wasConnected = isConnected
    mode = .idle
    isConnected = false
    if wasConnected { onDisconnected?() }
  }

  func reconnect() {
    switch mode {
    case .hosting:
      transport?.refresh()
    case .guest:
      if let peer = hostPeer {
        transport?.drop(peer)
        lostHost()
      } else {
        transport?.seek(code: code)
      }
    default:
      connect()
    }
  }

  func resume() {
    // Nothing could be heard while the app slept, so start counting again.
    lastHeard = lastHeard.mapValues { _ in Date() }
    transport?.refresh()
  }

  func send(_ event: String, _ payload: [String: Any]) {
    switch mode {
    case .idle:
      return
    case .ready:
      if event == "create_game" { hostGame(payload) }
      if event == "join_game" { seekGame(payload) }
    case .hosting:
      let id = generation
      onMain { [weak self] in
        guard let self, self.generation == id else { return }
        self.room?.handle(event, payload, from: self.localPeer)
      }
    case .guest:
      var data = payload
      if event == "join_game" { data["token"] = token }
      guard let peer = hostPeer else { return }
      write(event, data, to: peer)
    }
  }

  // MARK: Host

  private func hostGame(_ payload: [String: Any]) {
    let name = NameRules.clean(payload["user"] as? String ?? "")
    if let problem = NameRules.problem(name) {
      return deliver { $0.onEvent?("error", ["code": "bad_name", "message": problem.message]) }
    }
    mode = .hosting
    code = makeCode()
    let room = HostRoom(code: code, host: name, peer: localPeer, token: token,
                        minutes: payload["time_limit_minutes"] as? Int ?? 8, timing: timing)
    room.emit = { [weak self] peer, event, data in
      guard let self else { return }
      if peer == self.localPeer {
        self.deliver { $0.onEvent?(event, data) }
      } else {
        self.write(event, data, to: peer)
      }
    }
    room.drop = { [weak self] peer in
      guard let self, let transport = self.transport else { return }
      self.lastHeard[peer] = nil
      Task {
        try? await Task.sleep(for: .milliseconds(400))
        transport.drop(peer)
      }
    }
    configureRoom?(room)
    self.room = room

    let transport = makeTransport()
    self.transport = transport
    transport.onPeerConnected = { [weak self] peer in self?.lastHeard[peer] = Date() }
    transport.onPeerDisconnected = { [weak self] peer in
      self?.lastHeard[peer] = nil
      self?.room?.lost(peer)
    }
    transport.onData = { [weak self] peer, bytes in
      guard let self, let message = Wire.decode(bytes) else { return }
      self.lastHeard[peer] = Date()
      if message.event == "ping" { return self.write("pong", [:], to: peer) }
      guard message.event != "create_game" else { return }
      self.room?.handle(message.event, message.data, from: peer)
    }
    transport.onFailure = { [weak self] in
      self?.deliver { $0.onEvent?("error", ["code": "nearby_failed", "message": "Nearby play isn't available."]) }
    }
    transport.host(code: code)
    startPulse()
    room.open()
  }

  // MARK: Guest

  private func seekGame(_ payload: [String: Any]) {
    code = RoomCode.clean(payload["room"] as? String ?? "")
    mode = .guest
    var data = payload
    data["room"] = code
    data["token"] = token
    firstJoin = data

    let transport = makeTransport()
    self.transport = transport
    transport.onPeerConnected = { [weak self] peer in
      guard let self, self.hostPeer == nil else { return }
      self.hostPeer = peer
      self.lastHeard = [peer: Date()]
      if !self.joined, let join = self.firstJoin {
        self.write("join_game", join, to: peer)
      }
      if self.joined {
        self.isConnected = true
        self.deliver { $0.onConnected?() }
      }
    }
    transport.onPeerDisconnected = { [weak self] peer in
      guard let self, peer == self.hostPeer else { return }
      self.lostHost()
    }
    transport.onData = { [weak self] peer, bytes in
      guard let self, peer == self.hostPeer, let message = Wire.decode(bytes) else { return }
      self.lastHeard[peer] = Date()
      guard message.event != "pong" else { return }
      if message.event == "joined_room" { self.joined = true }
      self.deliver { $0.onEvent?(message.event, message.data) }
    }
    transport.onFailure = { [weak self] in
      self?.deliver { $0.onEvent?("error", ["code": "nearby_failed", "message": "Nearby play isn't available."]) }
    }
    transport.seek(code: code)
    startPulse()
  }

  private func lostHost() {
    hostPeer = nil
    lastHeard = [:]
    if joined {
      isConnected = false
      deliver { $0.onDisconnected?() }
    }
    transport?.seek(code: code)
  }

  // MARK: Plumbing

  private func write(_ event: String, _ data: [String: Any], to peer: String) {
    guard let bytes = Wire.encode(event, data) else { return }
    transport?.send(bytes, to: peer)
  }

  /// Notices phones that vanished without the radio saying so.
  private func startPulse() {
    pulse?.cancel()
    let interval = heartbeat
    pulse = Task { [weak self] in
      var last = Date()
      while !Task.isCancelled {
        try? await Task.sleep(for: .seconds(interval))
        guard !Task.isCancelled, let self else { return }
        let now = Date()
        if now.timeIntervalSince(last) > interval * 3 { self.lastHeard = self.lastHeard.mapValues { _ in now } }
        last = now
        if self.mode == .guest, let peer = self.hostPeer { self.write("ping", [:], to: peer) }
        let limit = interval * 5
        for (peer, heard) in self.lastHeard where Date().timeIntervalSince(heard) > limit {
          self.lastHeard[peer] = nil
          self.transport?.drop(peer)
          if self.mode == .hosting { self.room?.lost(peer) } else if peer == self.hostPeer { self.lostHost() }
        }
      }
    }
  }

  private func deliver(_ work: @escaping @MainActor (NearbyLink) -> Void) {
    let id = generation
    onMain { [weak self] in
      guard let self, self.generation == id else { return }
      work(self)
    }
  }
}
