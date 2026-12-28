import Foundation

/// What the game needs from a connection. Tests swap in a pretend network.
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
  /// The app came back to the foreground.
  func resume()
}

extension GameLink {
  func resume() {}
}

/// A star of connections: one host and the guests who find it by code.
@MainActor
protocol PeerTransport: AnyObject {
  var onPeerConnected: ((String) -> Void)? { get set }
  var onPeerDisconnected: ((String) -> Void)? { get set }
  var onData: ((String, Data) -> Void)? { get set }
  var onFailure: (() -> Void)? { get set }
  /// Accepts guests who know this code.
  func host(code: String)
  /// Looks for the host with this code and connects to it.
  func seek(code: String)
  func send(_ data: Data, to peer: String)
  func drop(_ peer: String)
  func refresh()
  func stop()
}

enum Wire {
  static let maxBytes = 32_768

  static func encode(_ event: String, _ data: [String: Any]) -> Data? {
    let message: [String: Any] = ["event": event, "data": data]
    guard JSONSerialization.isValidJSONObject(message) else { return nil }
    return try? JSONSerialization.data(withJSONObject: message)
  }

  static func decode(_ bytes: Data) -> (event: String, data: [String: Any])? {
    guard bytes.count <= maxBytes,
          let object = try? JSONSerialization.jsonObject(with: bytes) as? [String: Any],
          let event = object["event"] as? String,
          let data = object["data"] as? [String: Any] else { return nil }
    return (event, data)
  }
}

/// Runs `work` on the main queue after whatever is already waiting there.
@MainActor
func onMain(_ work: @escaping @MainActor () -> Void) {
  DispatchQueue.main.async { MainActor.assumeIsolated(work) }
}
