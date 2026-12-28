#if DEBUG
import Foundation

/// Stages screens for screenshots: launch with `-hideoutDemo lobby`.
@MainActor
enum Demo {
  static let players = ["Maya", "Theo", "Rosa", "Kai", "June"]
  private static var others: [HideoutStore] = []

  static let scene: String? = {
    let args = ProcessInfo.processInfo.arguments
    guard let index = args.firstIndex(of: "-hideoutDemo"), index + 1 < args.count else { return nil }
    return args[index + 1]
  }()

  static var cardUp: Bool { scene == "agent" || scene == "spy" }
  static var pick: String? {
    switch scene {
    case "agent": return "Kai"
    case "spy": return "Beach"
    default: return nil
    }
  }

  static func makeStore() -> HideoutStore {
    let network = LoopbackNetwork()
    let link = NearbyLink(transport: { network.transport() })
    link.makeCode = { "k7mq4p" }
    let spy = scene == "spy" ? players[0] : "Kai"
    link.configureRoom = { room in
      room.chooseSpy = { _ in spy }
      room.choosePlace = { "Amusement Park" }
    }
    let store = HideoutStore(link: link)
    guard let scene, !["menu", "rules", "privacy"].contains(scene) else { return store }

    Task {
      store.create(name: players[0])
      try? await Task.sleep(for: .milliseconds(100))
      for name in players.dropFirst() {
        let other = HideoutStore(link: NearbyLink(transport: { network.transport() }))
        others.append(other)
        other.join(code: "k7mq4p", name: name)
        try? await Task.sleep(for: .milliseconds(60))
      }
      guard scene != "lobby" else { return }
      store.start()
      try? await Task.sleep(for: .milliseconds(100))
      if scene == "result" {
        for player in [store] + others where player.room?.isSpy == false { player.accuse(spy) }
      }
    }
    return store
  }
}
#endif
