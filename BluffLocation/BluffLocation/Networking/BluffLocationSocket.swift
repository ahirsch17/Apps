import Foundation
import SocketIO

/// What the game needs from a connection. Tests swap in a pretend server.
@MainActor
protocol GameLink: AnyObject {
  var onConnected: (() -> Void)? { get set }
  var onDisconnected: (() -> Void)? { get set }
  var onFailed: (() -> Void)? { get set }
  var onEvent: ((String, [String: Any]) -> Void)? { get set }
  var isConnected: Bool { get }
  func connect()
  func disconnect()
  func reconnect()
  func send(_ event: String, _ payload: [String: Any])
}

/// Thin Socket.IO client: named events in, named events out.
@MainActor
final class BluffLocationSocket: GameLink {
  var onConnected: (() -> Void)?
  var onDisconnected: (() -> Void)?
  var onFailed: (() -> Void)?
  var onEvent: ((String, [String: Any]) -> Void)?

  private let manager: SocketManager
  private let socket: SocketIOClient

  static let events = [
    "room_created", "joined_room", "player_joined", "player_left",
    "game_started", "role_assignment", "game_ended",
    "vote_recorded", "vote_results", "spy_guess_result",
    "state_sync", "time_limit_updated", "error",
  ]

  init(url: URL) {
    manager = SocketManager(socketURL: url, config: [
      .log(false), .compress, .forceWebsockets(true),
      .reconnects(true), .reconnectAttempts(-1), .reconnectWait(1), .reconnectWaitMax(5),
    ])
    socket = manager.defaultSocket

    socket.on(clientEvent: .connect) { [weak self] _, _ in self?.onConnected?() }
    socket.on(clientEvent: .disconnect) { [weak self] _, _ in self?.onDisconnected?() }
    socket.on(clientEvent: .reconnect) { [weak self] _, _ in self?.onDisconnected?() }
    for event in Self.events {
      socket.on(event) { [weak self] data, _ in
        // Connection trouble arrives on "error" as plain text; the game's own errors carry a message.
        guard let payload = data.first as? [String: Any] else {
          if event == "error" { self?.onFailed?() }
          return
        }
        self?.onEvent?(event, payload)
      }
    }
  }

  var isConnected: Bool { socket.status == .connected }

  func connect() {
    guard socket.status != .connected, socket.status != .connecting else { return }
    socket.connect()
  }

  func disconnect() { socket.disconnect() }

  /// Drops a connection that may be dead without knowing it, and opens a new one.
  func reconnect() { manager.reconnect() }

  func send(_ event: String, _ payload: [String: Any]) {
    socket.emit(event, payload)
  }
}
