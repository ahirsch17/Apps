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

  static func makeStore() -> HideoutStore {
    let network = LoopbackNetwork()
    var timing = HostRoom.Timing()
    if scene == "finale" { timing.secondsPerMinute = 0.2; timing.voteLimit = 600 }
    if scene == "vote" || scene == "play" { timing.voteLimit = 600 }
    timing.guessLimit = 3600
    let link = NearbyLink(transport: { network.transport() }, timing: timing)
    link.makeCode = { "k7mq4p" }
    let spy = scene == "spy" || scene == "spyGuess" ? players[0] : "Kai"
    link.configureRoom = { room in
      room.chooseSpy = { _ in spy }
      room.choosePlace = { "Amusement Park" }
      room.chooseStarter = { _ in players[0] }
    }
    let store = HideoutStore(link: link)
    guard let scene, !["menu", "rules", "privacy"].contains(scene) else { return store }

    Task {
      if scene == "practice" {
        store.startPractice(name: players[0], pace: 0.15)
        while (store.room?.players.count ?? 0) < 4 { try? await Task.sleep(for: .milliseconds(50)) }
        store.start()
        return
      }
      store.create(name: players[0])
      await until { store.room != nil }
      for name in players.dropFirst() {
        let other = HideoutStore(link: NearbyLink(transport: { network.transport() }))
        others.append(other)
        other.join(code: "k7mq4p", name: name)
        await until { other.room != nil }
      }
      guard scene != "lobby" else { return }
      if scene == "final" {
        store.setRounds(1)
        try? await Task.sleep(for: .milliseconds(60))
      }
      if scene == "play" { follow(others) }
      store.start()
      await until { store.room?.stage == .playing && others.allSatisfy { $0.room?.stage == .playing } }
      switch scene {
      case "spyGuess": store.revealSpy()
      case "vote": others[0].accuse(spy)
      case "result", "final":
        store.accuse(spy)
        await until { others.allSatisfy { $0.room?.accusation != nil } }
        for player in others { player.vote(true) }
      default: break
      }
    }
    return store
  }

  private static func until(_ ready: () -> Bool) async {
    while !ready() { try? await Task.sleep(for: .milliseconds(20)) }
  }

  /// Guests who answer every question by asking Maya and agree with her accusations.
  private static func follow(_ guests: [HideoutStore]) {
    Task {
      while true {
        try? await Task.sleep(for: .milliseconds(300))
        for guest in guests {
          guard let room = guest.room else { continue }
          if room.owesAnswer { guest.answer(true) }
          else if room.asker == guest.room?.me, room.asked != nil, room.questionID == nil { guest.askQuestion(Conversation.questions[0]) }
          else if room.myTurn, let target = room.questionTargets.first { guest.ask(target) }
          if room.mayVote { guest.vote(true) }
        }
      }
    }
  }
}
#endif
