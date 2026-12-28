import CryptoKit
import Foundation
@preconcurrency import MultipeerConnectivity

/// Encrypted phone-to-phone links over Apple's MultipeerConnectivity.
/// The host keeps a separate session for each guest, so guests only ever talk to the host.
@MainActor
final class MultipeerTransport: NSObject, PeerTransport {
  static let serviceType = "hideout-game"

  var onPeerConnected: ((String) -> Void)?
  var onPeerDisconnected: ((String) -> Void)?
  var onData: ((String, Data) -> Void)?
  var onFailure: (() -> Void)?

  private struct Link {
    let session: MCSession
    let peer: MCPeerID
    var connected = false
  }

  private var code = ""
  private var isHost = false
  private var me = MultipeerTransport.anonymousPeer()
  private var advertiser: MCNearbyServiceAdvertiser?
  private var browser: MCNearbyServiceBrowser?
  private var links: [String: Link] = [:]
  private var search: Task<Void, Never>?
  private var inviting = false

  /// A random name, so the phone's own name is never broadcast.
  private static func anonymousPeer() -> MCPeerID {
    MCPeerID(displayName: "hideout-" + UUID().uuidString.prefix(8))
  }

  /// Only a fingerprint of the code is advertised.
  static func fingerprint(_ code: String) -> String {
    SHA256.hash(data: Data("hideout:\(code)".utf8)).prefix(8).map { String(format: "%02x", $0) }.joined()
  }

  func host(code: String) {
    self.code = code
    isHost = true
    advertise()
  }

  func seek(code: String) {
    self.code = code
    isHost = false
    guard !links.values.contains(where: \.connected) else { return }
    startSearch()
  }

  func send(_ data: Data, to peer: String) {
    guard let link = links[peer], link.connected else { return }
    try? link.session.send(data, toPeers: [link.peer], with: .reliable)
  }

  func drop(_ peer: String) {
    guard let link = links.removeValue(forKey: peer) else { return }
    link.session.delegate = nil
    link.session.disconnect()
  }

  func refresh() {
    if isHost {
      advertise()
    } else if !code.isEmpty, !links.values.contains(where: \.connected) {
      startSearch()
    }
  }

  func stop() {
    search?.cancel()
    search = nil
    advertiser?.stopAdvertisingPeer()
    advertiser?.delegate = nil
    advertiser = nil
    stopBrowsing()
    for id in Array(links.keys) { drop(id) }
    code = ""
  }

  // MARK: Discovery

  private func advertise() {
    advertiser?.stopAdvertisingPeer()
    advertiser?.delegate = nil
    let advertiser = MCNearbyServiceAdvertiser(peer: me, discoveryInfo: ["r": Self.fingerprint(code)], serviceType: Self.serviceType)
    advertiser.delegate = self
    advertiser.startAdvertisingPeer()
    self.advertiser = advertiser
  }

  /// Keeps looking, starting over every so often in case a search or invitation stalls.
  private func startSearch() {
    search?.cancel()
    search = Task { [weak self] in
      while !Task.isCancelled {
        guard let self, !self.links.values.contains(where: \.connected) else { return }
        self.browse()
        try? await Task.sleep(for: .seconds(12))
      }
    }
  }

  private func browse() {
    stopBrowsing()
    for id in Array(links.keys) { drop(id) }
    inviting = false
    me = Self.anonymousPeer()
    let browser = MCNearbyServiceBrowser(peer: me, serviceType: Self.serviceType)
    browser.delegate = self
    browser.startBrowsingForPeers()
    self.browser = browser
  }

  private func stopBrowsing() {
    browser?.stopBrowsingForPeers()
    browser?.delegate = nil
    browser = nil
  }

  private func makeSession() -> MCSession {
    let session = MCSession(peer: me, securityIdentity: nil, encryptionPreference: .required)
    session.delegate = self
    return session
  }

  // MARK: Callbacks on the main actor

  private func found(_ peer: MCPeerID, info: [String: String]?, from browser: MCNearbyServiceBrowser) {
    guard browser === self.browser, !inviting, info?["r"] == Self.fingerprint(code) else { return }
    inviting = true
    let session = makeSession()
    links[UUID().uuidString] = Link(session: session, peer: peer)
    browser.invitePeer(peer, to: session, withContext: Data(code.utf8), timeout: 10)
  }

  private func invited(_ peer: MCPeerID, context: Data?, reply: (Bool, MCSession?) -> Void) {
    guard isHost, !code.isEmpty, context == Data(code.utf8), links.count < Room.maximumPlayers + 2 else {
      return reply(false, nil)
    }
    let session = makeSession()
    let id = UUID().uuidString
    links[id] = Link(session: session, peer: peer)
    reply(true, session)
    // Forget invitations that never finish connecting.
    Task { [weak self] in
      try? await Task.sleep(for: .seconds(15))
      if let link = self?.links[id], !link.connected { self?.drop(id) }
    }
  }

  private func changed(_ session: MCSession, peer: MCPeerID, state: MCSessionState) {
    guard let (id, link) = links.first(where: { $0.value.session === session }), link.peer == peer else { return }
    switch state {
    case .connected:
      guard !link.connected else { return }
      links[id]?.connected = true
      if !isHost {
        search?.cancel()
        search = nil
        stopBrowsing()
        inviting = false
      }
      onPeerConnected?(id)
    case .notConnected:
      drop(id)
      if link.connected {
        onPeerDisconnected?(id)
      } else if !isHost {
        inviting = false
        Task { [weak self] in
          try? await Task.sleep(for: .seconds(1))
          guard let self, !self.code.isEmpty, self.links.isEmpty else { return }
          self.startSearch()
        }
      }
    default:
      break
    }
  }

  private func received(_ data: Data, from peer: MCPeerID, in session: MCSession) {
    guard let (id, link) = links.first(where: { $0.value.session === session }), link.peer == peer else { return }
    if !link.connected { changed(session, peer: peer, state: .connected) }
    onData?(id, data)
  }
}

extension MultipeerTransport: MCNearbyServiceAdvertiserDelegate, MCNearbyServiceBrowserDelegate, MCSessionDelegate {
  nonisolated func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID,
                              withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
    DispatchQueue.main.async { MainActor.assumeIsolated { self.invited(peerID, context: context, reply: invitationHandler) } }
  }

  nonisolated func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didNotStartAdvertisingPeer error: Error) {
    DispatchQueue.main.async { MainActor.assumeIsolated { self.onFailure?() } }
  }

  nonisolated func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String: String]?) {
    DispatchQueue.main.async { MainActor.assumeIsolated { self.found(peerID, info: info, from: browser) } }
  }

  nonisolated func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {}

  nonisolated func browser(_ browser: MCNearbyServiceBrowser, didNotStartBrowsingForPeers error: Error) {
    DispatchQueue.main.async { MainActor.assumeIsolated { self.onFailure?() } }
  }

  nonisolated func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
    DispatchQueue.main.async { MainActor.assumeIsolated { self.changed(session, peer: peerID, state: state) } }
  }

  nonisolated func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
    DispatchQueue.main.async { MainActor.assumeIsolated { self.received(data, from: peerID, in: session) } }
  }

  nonisolated func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}
  nonisolated func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {}
  nonisolated func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {}
}
