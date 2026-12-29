import SwiftUI
import UIKit

@MainActor
final class HideoutStore: ObservableObject {
  @Published var room: Room?
  @Published var isConnected = false
  /// True while opening or looking for a game.
  @Published var isEntering = false
  @Published var message: String?
  /// True when the message is about nearby permissions and Settings may help.
  @Published var suggestsSettings = false
  @Published private(set) var isPractice = false
  @Published private(set) var conversation: [Exchange] = []
  @Published private(set) var prompt: PracticePrompt = .wait

  private var link: GameLink
  private let makeLink: () -> GameLink
  private var practice: PracticeGame?
  private var name = ""
  private var joining: String?
  private var waiting: [(String, [String: Any])] = []
  private var entryTimeout: Task<Void, Never>?
  private var rejoining: Task<Void, Never>?
  private var giveUp: Task<Void, Never>?
  private let retry: Duration
  private let searchTime: Duration
  private let patience: Duration
  private var backgroundTask = UIBackgroundTaskIdentifier.invalid
  private var wentAway: Date?
  private var askedToEnd: Int?
  /// The last game this phone joined, so getting back is one tap.
  private(set) var lastCode = ""

  init(link: GameLink? = nil, retry: Duration = .seconds(3), searchTime: Duration = .seconds(25),
       patience: Duration = .seconds(90)) {
    let make: () -> GameLink = { link ?? NearbyLink() }
    makeLink = make
    self.link = make()
    self.retry = retry
    self.searchTime = searchTime
    self.patience = patience
    bind(self.link)
  }

  private func bind(_ link: GameLink) {
    link.onConnected = { [weak self] in self?.connected() }
    link.onDisconnected = { [weak self] in self?.disconnected() }
    link.onFailed = { [weak self] in self?.disconnected() }
    link.onEvent = { [weak self] event, data in self?.receive(event, data) }
  }

  private func use(_ next: GameLink) {
    guard next !== link else { return }
    link.onConnected = nil
    link.onDisconnected = nil
    link.onFailed = nil
    link.onEvent = nil
    link.disconnect()
    link = next
    bind(next)
  }

  func create(name: String) {
    guard enter(name: name) else { return }
    joining = nil
    send("create_game", ["user": self.name, "time_limit_minutes": 8])
  }

  func join(code: String, name: String) {
    let code = RoomCode.clean(code)
    guard code.count == RoomCode.length else {
      return show("Type the six characters of the host's code.")
    }
    guard enter(name: name) else { return }
    joining = code
    send("join_game", ["room": code, "user": self.name])
  }

  func startPractice(name: String, pace: Double = 1) {
    let chosen = NameRules.clean(name).isEmpty ? "You" : name
    guard enter(name: chosen) else { return }
    let game = PracticeGame(pace: pace)
    practice = game
    game.onChange = { [weak self, weak game] in
      guard let self, let game else { return }
      self.conversation = game.log
      self.prompt = game.prompt
    }
    isPractice = true
    use(game.link)
    joining = nil
    send("create_game", ["user": self.name, "time_limit_minutes": 3])
  }

  func cancelEntry() {
    guard isEntering else { return }
    close(nil)
  }

  func leave() {
    if let room, link.isConnected { link.send("leave_game", ["room": room.code, "user": room.me]) }
    close(nil)
  }

  func show(_ text: String?) {
    message = text
    suggestsSettings = false
  }

  private func close(_ message: String?, settings: Bool = false) {
    rejoining?.cancel()
    rejoining = nil
    giveUp?.cancel()
    giveUp = nil
    entryTimeout?.cancel()
    isEntering = false
    waiting = []
    joining = nil
    room = nil
    conversation = []
    prompt = .wait
    askedToEnd = nil
    self.message = message
    suggestsSettings = settings
    link.disconnect()
    isConnected = false
    if let practice {
      practice.stop()
      self.practice = nil
      isPractice = false
      use(makeLink())
    }
  }

  /// A quick switch to another app should not end the game, so it is held as long as iOS allows.
  func scene(_ phase: ScenePhase) {
    switch phase {
    case .background:
      wentAway = Date()
      guard room != nil, backgroundTask == .invalid else { return }
      backgroundTask = UIApplication.shared.beginBackgroundTask { [weak self] in self?.endBackgroundTask() }
    case .active:
      endBackgroundTask()
      if room != nil, let wentAway {
        link.resume()
        if Date().timeIntervalSince(wentAway) > 15, room?.isHost == false { link.reconnect() }
      }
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
    show(nil)
    send("start_game", ["room": room.code, "user": room.me])
  }

  func setMinutes(_ minutes: Int) {
    guard let room else { return }
    let minutes = HostRoom.clamp(minutes)
    self.room?.minutes = minutes
    send("update_time_limit", ["room": room.code, "minutes": minutes, "user": room.me])
  }

  func remove(_ player: String) {
    guard let room, room.isHost, player != room.me else { return }
    send("kick_player", ["room": room.code, "user": room.me, "target": player])
  }

  func setRounds(_ rounds: Int) {
    update(["rounds": MatchSettings.clamp(rounds)])
  }

  func setRoles(_ on: Bool) {
    update(["roles": on])
  }

  private func update(_ change: [String: Any]) {
    guard let room, room.isHost else { return }
    self.room?.settings.read(change)
    send("update_settings", change.merging(["room": room.code]) { a, _ in a })
  }

  /// Names who answers the next question.
  func ask(_ player: String) {
    guard let room, room.myTurn, room.questionTargets.contains(player) else { return }
    if let practice, !practice.choose() { return }
    act("ask", ["target": player])
  }

  func askQuestion(_ question: Conversation.Question) {
    guard let room, room.clockRunning, room.asker == meName, room.asked != nil, room.questionID == nil else { return }
    if practice != nil { practice?.ask(question); return }
    act("question", ["id": question.id])
  }

  func answer(_ yes: Bool) {
    guard let room, room.owesAnswer else { return }
    if practice != nil { practice?.answer(yes); return }
    act("answer", ["yes": yes])
  }

  private var meName: String? { room?.me }

  func skipTurn() { act("skip_turn") }

  func accuse(_ suspect: String) {
    guard let room, room.canAccuse, room.suspects.contains(suspect) else { return }
    act("accuse", ["target": suspect])
  }

  func passFinal() {
    guard let room, room.finale, room.canAccuse else { return }
    act("pass_final")
  }

  func vote(_ yes: Bool) {
    guard let room, room.mayVote, let accusation = room.accusation else { return }
    act("ballot", ["yes": yes, "id": accusation.id])
  }

  func revealSpy() {
    guard let room, room.canGuess, !room.spyRevealed else { return }
    act("reveal_spy")
  }

  func guess(_ place: String) {
    guard let room, room.canGuess else { return }
    act("guess_location", ["location": place])
  }

  func practiceAsk(_ question: Conversation.Question) { practice?.ask(question) }
  func practiceAnswer(_ yes: Bool) { practice?.answer(yes) }

  private func act(_ event: String, _ data: [String: Any] = [:]) {
    guard let room, room.stage == .playing else { return }
    guard link.isConnected else { return show("You're reconnecting. Try again in a moment.") }
    show(nil)
    var payload = data
    payload["room"] = room.code
    payload["round_id"] = room.round ?? 0
    link.send(event, payload)
  }

  /// Makes sure the host's clock notices time is up. Guests wait for the host.
  func tick(now: Date = Date()) {
    guard let room, room.clockRunning, let endsAt = room.endsAt, now >= endsAt else { return }
    if room.isHost, askedToEnd != room.round ?? 0 {
      askedToEnd = room.round ?? 0
      link.send("end_game", ["room": room.code, "user": room.me, "reason": "time", "round_id": room.round ?? 0])
    }
  }

  // MARK: - Private

  private func enter(name: String) -> Bool {
    guard !isEntering, room == nil else { return false }
    if let problem = NameRules.problem(name) {
      show(problem.message)
      return false
    }
    self.name = NameRules.clean(name)
    show(nil)
    isEntering = true
    waiting = []
    entryTimeout?.cancel()
    let limit = searchTime
    entryTimeout = Task { [weak self] in
      try? await Task.sleep(for: limit)
      guard let self, !Task.isCancelled, self.isEntering else { return }
      self.close("Couldn't find that game nearby. Check the code, stay close to the host, and make sure Wi-Fi and Local Network access are on.", settings: true)
    }
    return true
  }

  /// Anything sent before the connection opens is kept and sent once it does.
  private func send(_ event: String, _ payload: [String: Any]) {
    if link.isConnected {
      link.send(event, payload)
    } else {
      waiting.append((event, payload))
      link.connect()
    }
  }

  private func connected() {
    if room == nil { isConnected = true } else { rejoin() }
    let queued = waiting
    waiting = []
    for (event, payload) in queued { link.send(event, payload) }
  }

  private func disconnected() {
    isConnected = false
    guard room != nil, giveUp == nil else { return }
    rejoining?.cancel()
    let limit = patience
    giveUp = Task { [weak self] in
      try? await Task.sleep(for: limit)
      guard let self, !Task.isCancelled, self.room != nil, !self.isConnected else { return }
      self.close("Lost the connection to the host. Stay close and join again.")
    }
  }

  /// Being welcomed back into the room is the proof that we're really back.
  private func rejoin() {
    rejoining?.cancel()
    rejoining = Task { [weak self] in
      while !Task.isCancelled {
        guard let self, let room = self.room, self.link.isConnected else { return }
        self.link.send("join_game", ["room": room.code, "user": room.me])
        try? await Task.sleep(for: self.retry)
      }
    }
  }

  private func sync(_ code: String) { link.send("sync_state", ["room": code, "user": room?.me ?? name]) }

  private func open(_ code: String) {
    entryTimeout?.cancel()
    isEntering = false
    guard room?.code != code else { return }
    room = Room(code: code, me: name)
    isConnected = true
  }

  private func receive(_ event: String, _ data: [String: Any]) {
    switch event {
    case "error":
      handleError(data)
    case "room_created":
      guard isEntering, let code = data["room"] as? String else { return }
      open(code)
      room?.apply("player_joined", data)
    case "joined_room":
      guard let code = data["room"] as? String else { return }
      if isEntering, code == joining {
        open(code)
        lastCode = code.uppercased()
        room?.apply(event, data)
        sync(code)
      } else if let room, room.code == code {
        rejoining?.cancel()
        rejoining = nil
        giveUp?.cancel()
        giveUp = nil
        isConnected = true
        self.room?.apply(event, data)
        sync(code)
      }
    case "state_sync":
      guard let current = room, data["room"] as? String == current.code else { return }
      if current.missedStart(data) { return close("They started without you. Join when this round ends.") }
      room?.apply(event, data)
    case "room_closed":
      guard let room, data["room"] as? String == room.code else { return }
      lastCode = ""
      close("\(room.host ?? "The host") ended the game.")
    case "kicked":
      guard room != nil else { return }
      lastCode = ""
      close("The host removed you from the game.")
    default:
      guard room != nil else { return }
      if event == "game_started" {
        show(nil)
      }
      if event == "table", room?.accusation?.id != (data["accusation"] as? [String: Any])?["id"] as? Int, !suggestsSettings {
        message = nil
      }
      room?.apply(event, data)
    }
  }

  private func handleError(_ data: [String: Any]) {
    let code = data["code"] as? String ?? ""
    let text = data["message"] as? String ?? "That didn't work. Try again."
    if code == "nearby_failed" {
      let help = "Hideout couldn't use nearby connections. Turn on Wi-Fi and allow Local Network for Hideout in Settings."
      if isEntering { return close(help, settings: true) }
      message = help
      suggestsSettings = true
      return
    }
    if isEntering {
      if code == "in_progress", let joining { lastCode = joining.uppercased() }
      return close(text)
    }
    guard room != nil else { return }
    switch code {
    case "not_found", "removed", "in_progress", "full", "name_taken", "not_member":
      close(code == "in_progress" ? "They started without you. Join when this round ends." : text)
    default:
      show(text)
    }
  }

  #if DEBUG
  /// Loses the connection the way a dead signal does. For tests.
  func drop() { link.reconnect() }
  #endif
}
