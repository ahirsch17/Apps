import XCTest
@testable import BluffLocation

/// Whole games between several copies of the app, first against a stand-in server that copies the real one's habits,
/// then the same games on the real one when BLUFF_LIVE=1.
@MainActor
final class PlayTests: XCTestCase {
  func testPlayOnTheStandInServer() async throws {
    let server = StandInServer()
    try await playEverything { BluffLocationStore(link: StandInLink(server), retry: .milliseconds(40)) }
  }

  func testPlayOnTheLiveServer() async throws {
    try XCTSkipUnless(ProcessInfo.processInfo.environment["BLUFF_LIVE"] == "1", "Set BLUFF_LIVE=1 to play on the real server")
    try await playEverything { BluffLocationStore() }
  }

  private func playEverything(_ make: () -> BluffLocationStore) async throws {
    let names = ["TAna", "TBen", "TCy", "TDi"]
    let all = names.map { _ in make() }
    all[0].create(name: names[0])
    try await until("room opens") { all[0].room?.players == ["TAna"] }
    let code = try XCTUnwrap(all[0].room?.code)

    // Alone in the lobby, the connection drops: the host gets a working game back.
    all[0].drop()
    try await until("host gets a new code") { all[0].room != nil && all[0].room?.code != code && all[0].isConnected }
    let game = try XCTUnwrap(all[0].room?.code)
    let wrong = make()
    wrong.join(code: code, name: "TX")
    try await until("old code is refused") { wrong.message == "No game with that code." }

    for i in 1..<4 {
      all[i].join(code: game.uppercased(), name: names[i])
      try await until("\(names[i]) is in") { all.prefix(i + 1).allSatisfy { $0.room?.players.count == i + 1 } }
    }
    let copy = make()
    copy.join(code: game, name: "TBen")
    try await until("taken name is refused") { copy.message == "Someone in that game is already called TBen." }

    // Round 1: caught by a vote.
    var (spy, agents) = try await start(all)
    XCTAssertNil(spy.room?.location)
    XCTAssertEqual(Set(agents.map { $0.room?.location }).count, 1)
    for agent in agents { agent.accuse(try XCTUnwrap(spy.room?.me)) }
    try await until("spy caught") { all.allSatisfy { $0.room?.outcome == .spyCaught } }

    // Round 2: the spy's phone drops, comes back, and guesses right.
    (spy, agents) = try await start(all)
    spy.drop()
    try await until("others notice") { agents.allSatisfy { $0.room?.away.count == 1 } }
    try await until("spy is back") { spy.isConnected && agents.allSatisfy { $0.room?.away.isEmpty == true } }
    XCTAssertEqual(spy.room?.stage, .playing)
    let place = try XCTUnwrap(agents[0].room?.location)
    spy.guess(place)
    try await until("spy wins") { all.allSatisfy { $0.room?.outcome == .spyGuessed(place) } }

    // Round 3: someone new tries to join, then the last voter leaves for good.
    (spy, agents) = try await start(all)
    let late = make()
    late.join(code: game, name: "TLate")
    try await until("latecomer is told to wait") { late.message == "A round is on. Join when it ends." && late.room == nil }
    let quitter = agents[2]
    let rest = all.filter { $0 !== quitter }
    for agent in agents.prefix(2) { agent.accuse(try XCTUnwrap(spy.room?.me)) }
    try await until("two votes in") { rest.allSatisfy { $0.room?.voters.count == 2 } }
    quitter.leave()
    try await until("the vote still finishes") { rest.allSatisfy { $0.room?.outcome == .spyCaught } }

    // Round 4: the latecomer is in, then the spy walks out.
    late.join(code: game, name: "TLate")
    let next = rest + [late]
    try await until("latecomer is in") { next.allSatisfy { $0.room?.players.count == 4 } }
    (spy, agents) = try await start(next)
    spy.leave()
    try await until("everyone hears the spy left") { agents.allSatisfy { $0.room?.outcome == .spyLeft } }

    // Round 5: three are left, and that's still a game. Then everyone goes home.
    try await until("the seat is free") { agents.allSatisfy { $0.room?.players.count == 3 } }
    (spy, agents) = try await start(agents)
    agents[0].accuse(try XCTUnwrap(agents[1].room?.me))
    agents[1].accuse(try XCTUnwrap(agents[0].room?.me))
    try await until("tie") { agents.allSatisfy { $0.room?.outcome == .tie } && spy.room?.outcome == .tie }
    for store in agents + [spy] { store.leave() }
    try await Task.sleep(for: .milliseconds(500))
    wrong.join(code: game, name: "TX")
    try await until("the empty game is closed") { !wrong.isEntering && wrong.message == "No game with that code." }
    for store in all + [late, wrong, copy] { store.leave() }
  }

  /// The host starts. Returns the spy and everyone else.
  private func start(_ stores: [BluffLocationStore]) async throws -> (BluffLocationStore, [BluffLocationStore]) {
    let host = try XCTUnwrap(stores.first { $0.room?.isHost == true }, "someone must be able to start")
    XCTAssertTrue(host.room?.canStart == true)
    host.start()
    try await until("round starts") { stores.allSatisfy { $0.room?.stage == .playing } }
    // Roles follow a moment after the start.
    try await Task.sleep(for: .milliseconds(200))
    let spies = stores.filter { $0.room?.isSpy == true }
    XCTAssertEqual(spies.count, 1)
    return (spies[0], stores.filter { $0 !== spies[0] })
  }

  private func until(_ what: String, _ done: () -> Bool) async throws {
    for _ in 0..<400 {
      if done() { return }
      try await Task.sleep(for: .milliseconds(25))
    }
    XCTFail("Never happened: \(what)")
    throw CancellationError()
  }
}

/// Behaves like the live server, including its quirks, as seen on December 27, 2026.
@MainActor
private final class StandInServer {
  final class Game {
    var players: [(name: String, link: StandInLink)] = []
    var status = "waiting", spy = "", place = "", votes: [String: String] = [:], started = Date()
    var names: [String] { players.map(\.name) }
  }
  private var games: [String: Game] = [:]
  private var next = 0xa00000

  func handle(_ event: String, _ data: [String: Any], from link: StandInLink) {
    let user = data["user"] as? String ?? "", code = data["room"] as? String ?? ""
    if event == "create_game" {
      next += 1
      let game = Game()
      games[String(next, radix: 16)] = game
      game.players = [(user, link)]
      return link.hear("room_created", ["room": String(next, radix: 16)])
    }
    guard let game = games[code] else { return link.hear("error", ["message": "room '\(code)' not found"]) }
    func tell(_ event: String, _ data: [String: Any]) {
      for player in game.players { player.link.hear(event, data.merging(["room": code]) { $1 }) }
    }
    switch event {
    case "join_game":
      guard !game.names.contains(user) else { return link.hear("error", ["message": "user '\(user)' already in room"]) }
      game.players.append((user, link))
      let role = game.status == "started" ? "observer" : "player"
      tell("player_joined", ["user": user, "players": game.names, "role": role])
      link.hear("joined_room", ["room": code, "role": role])
    case "start_game":
      guard game.players.count >= 3 else { return link.hear("error", ["message": "need at least 3 players to start"]) }
      game.status = "started"
      game.votes = [:]
      game.started = Date()
      game.spy = game.names.randomElement()!
      game.place = Place.all.randomElement()!.name
      tell("game_started", ["spy": game.spy, "location": game.place, "starter": game.names[0], "time_limit_minutes": 8,
                            "room_state": ["players": game.names]])
    case "vote_spy":
      game.votes[user] = data["vote_for"] as? String
      tell("vote_recorded", ["votes": game.votes])
      guard game.names.filter({ $0 != game.spy }).allSatisfy({ game.votes[$0] != nil }) else { return }
      let tally = Dictionary(grouping: game.votes.values, by: { $0 }).mapValues(\.count)
      let top = tally.filter { $0.value == tally.values.max() }.keys.sorted()
      game.status = "ended"
      tell("vote_results", ["voted_spy": top[0], "tie_breaker": top.count > 1])
    case "guess_location":
      game.status = "ended"
      let guess = data["location"] as? String ?? ""
      tell("spy_guess_result", ["guess": guess, "success": guess == game.place, "actual_location": game.place])
    case "leave_game":
      // Mid-round the seat is kept until the connection closes.
      if game.status == "started" { return tell("player_left", ["user": user, "players": game.names, "in_game": true]) }
      game.players.removeAll { $0.name == user }
      tell("player_left", ["user": user, "players": game.names])
      if game.players.isEmpty { games[code] = nil }
    case "sync_state":
      let left = Int(480 - Date().timeIntervalSince(game.started))
      link.hear("state_sync", ["room": code, "status": game.status, "players": game.names, "votes": game.votes,
                               "time_remaining_seconds": left, "location": game.status == "ended" ? game.place : NSNull()])
    default:
      break
    }
  }

  func lost(_ link: StandInLink) {
    for (code, game) in games {
      guard let user = game.players.first(where: { $0.link === link })?.name else { continue }
      game.players.removeAll { $0.link === link }
      for player in game.players { player.link.hear("player_left", ["room": code, "user": user]) }
      if game.players.isEmpty { games[code] = nil }
    }
  }
}

@MainActor
private final class StandInLink: GameLink {
  var onConnected: (() -> Void)?
  var onDisconnected: (() -> Void)?
  var onFailed: (() -> Void)?
  var onEvent: ((String, [String: Any]) -> Void)?
  private(set) var isConnected = false
  private let server: StandInServer

  init(_ server: StandInServer) { self.server = server }

  func connect() {
    guard !isConnected else { return }
    Task { isConnected = true; onConnected?() }
  }

  func disconnect() {
    guard isConnected else { return }
    isConnected = false
    onDisconnected?()
    Task { server.lost(self) }
  }

  func reconnect() {
    disconnect()
    Task { try? await Task.sleep(for: .milliseconds(150)); connect() }
  }

  func send(_ event: String, _ payload: [String: Any]) { Task { server.handle(event, payload, from: self) } }
  func hear(_ event: String, _ data: [String: Any]) { Task { if isConnected { onEvent?(event, data) } } }
}
