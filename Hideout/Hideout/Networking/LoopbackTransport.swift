import Foundation

/// A network that lives inside one process. Practice mode and tests use it in place of the radio.
@MainActor
final class LoopbackNetwork {
  private var hosts: [String: LoopbackTransport] = [:]
  private var seekers: [LoopbackTransport] = []
  /// How long a connection takes to open.
  var delay: Duration = .milliseconds(10)

  func transport() -> LoopbackTransport { LoopbackTransport(network: self) }

  fileprivate func host(_ transport: LoopbackTransport, code: String) {
    hosts[code] = transport
    for seeker in seekers where seeker.code == code { pair(seeker) }
  }

  fileprivate func seek(_ transport: LoopbackTransport) {
    seekers.removeAll { $0 === transport }
    seekers.append(transport)
    pair(transport)
  }

  fileprivate func remove(_ transport: LoopbackTransport) {
    seekers.removeAll { $0 === transport }
    if hosts[transport.code] === transport { hosts[transport.code] = nil }
  }

  private func pair(_ guest: LoopbackTransport) {
    guard let host = hosts[guest.code] else { return }
    seekers.removeAll { $0 === guest }
    let delay = delay
    Task {
      try? await Task.sleep(for: delay)
      guard !guest.stopped, !host.stopped, guest.links.isEmpty else { return }
      let guestSide = UUID().uuidString, hostSide = UUID().uuidString
      guest.links[guestSide] = (host, hostSide)
      host.links[hostSide] = (guest, guestSide)
      host.onPeerConnected?(hostSide)
      guest.onPeerConnected?(guestSide)
    }
  }
}

@MainActor
final class LoopbackTransport: PeerTransport {
  var onPeerConnected: ((String) -> Void)?
  var onPeerDisconnected: ((String) -> Void)?
  var onData: ((String, Data) -> Void)?
  var onFailure: (() -> Void)?

  private let network: LoopbackNetwork
  fileprivate var code = ""
  fileprivate var stopped = false
  fileprivate var links: [String: (other: LoopbackTransport, id: String)] = [:]
  /// Silently swallows traffic, like a phone that walked out of range.
  var muted = false

  init(network: LoopbackNetwork) { self.network = network }

  func host(code: String) {
    self.code = code
    network.host(self, code: code)
  }

  func seek(code: String) {
    self.code = code
    guard links.isEmpty else { return }
    network.seek(self)
  }

  func send(_ data: Data, to peer: String) {
    guard !muted, let link = links[peer] else { return }
    onMain {
      guard link.other.links[link.id] != nil, !link.other.muted else { return }
      link.other.onData?(link.id, data)
    }
  }

  func drop(_ peer: String) {
    guard let link = links.removeValue(forKey: peer) else { return }
    onMain {
      guard link.other.links.removeValue(forKey: link.id) != nil else { return }
      link.other.onPeerDisconnected?(link.id)
    }
  }

  func refresh() {}

  func stop() {
    stopped = true
    network.remove(self)
    for id in Array(links.keys) { drop(id) }
  }
}
