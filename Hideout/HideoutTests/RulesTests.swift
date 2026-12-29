import XCTest
@testable import Hideout

/// The rules one at a time, watched through each player's own view of the table.
@MainActor
final class RulesTests: XCTestCase {
  private var host: HostRoom!
  private var seats: [String: Room] = [:]
  private var errors: [String: String] = [:]

  override func tearDown() async throws { host?.close() }

  private let names = ["Ana", "Ben", "Cy", "Di", "Eve", "Fox", "Gus", "Hal"]

  @discardableResult
  private func table(_ count: Int = 4, spy: String? = "Cy", starter: String? = "Ana",
                     timing: HostRoom.Timing = .init()) -> HostRoom {
    host?.close()
    seats = [:]
    errors = [:]
    let code = "abcdef"
    host = HostRoom(code: code, host: "Ana", peer: "Ana", token: "Ana", minutes: 8, timing: timing)
    host.emit = { [unowned self] peer, event, data in
      if event == "error" { self.errors[peer] = data["code"] as? String }
      self.seats[peer]?.apply(event, data)
    }
    if let spy { host.chooseSpy = { _ in spy } }
    if let starter { host.chooseStarter = { _ in starter } }
    seats["Ana"] = Room(code: code, me: "Ana")
    host.open()
    seats["Ana"]?.apply("player_joined", ["players": ["Ana"], "host": "Ana"])
    for name in names[1..<count] {
      seats[name] = Room(code: code, me: name)
      send(name, "join_game", ["room": code, "user": name, "token": name])
    }
    return host
  }

  private func send(_ who: String, _ event: String, _ data: [String: Any] = [:]) {
    host.handle(event, data, from: who)
  }

  private func view(_ who: String = "Ana") -> Room { seats[who]! }

  private func start() { send("Ana", "start_game") }

  func testEachAgentGetsADifferentRole() {
    table(8).choosePlace = { "Zoo" }
    start()
    let roles = names.prefix(8).filter { $0 != "Cy" }.compactMap { view($0).role }
    XCTAssertEqual(Set(roles).count, 7)
    XCTAssertTrue(roles.allSatisfy(Place.named("Zoo").roles.contains))
    XCTAssertNil(view("Cy").role)
    send("Cy", "guess_location", ["location": "Zoo"])
    send("Ana", "update_settings", ["roles": false])
    XCTAssertFalse(view("Ben").settings.roles)
    start()
    XCTAssertNil(view("Ben").role)
  }

  func testQuestionsPassAndCannotGoStraightBack() {
    table()
    start()
    XCTAssertEqual(view("Ben").asker, "Ana")
    send("Ben", "ask", ["target": "Cy"])
    XCTAssertEqual(errors["Ben"], "not_your_turn")
    send("Ana", "ask", ["target": "Ana"])
    XCTAssertEqual(errors["Ana"], "bad_target")
    send("Ana", "ask", ["target": "Ben"])
    send("Ana", "question", ["id": 0])
    send("Ben", "answer", ["yes": true])
    XCTAssertEqual(view("Di").asker, "Ben")
    XCTAssertEqual(view("Ben").questionTargets, ["Cy", "Di"])
    send("Ben", "ask", ["target": "Ana"])
    XCTAssertEqual(errors["Ben"], "bad_target")
    send("Ben", "ask", ["target": "Cy"])
    send("Ben", "question", ["id": 1])
    send("Cy", "answer", ["yes": false])
    send("Cy", "ask", ["target": "Ana"])
    send("Cy", "question", ["id": 2])
    send("Ana", "answer", ["yes": true])
    XCTAssertEqual(view("Ana").asker, "Ana")
    XCTAssertEqual(view("Ana").turn, 3)
  }

  func testThreePlayersAlwaysHaveSomeoneToAsk() {
    table(3)
    start()
    send("Ana", "ask", ["target": "Ben"])
    send("Ana", "question", ["id": 0])
    send("Ben", "answer", ["yes": true])
    XCTAssertEqual(view("Ben").questionTargets, ["Cy"])
    send("Ben", "ask", ["target": "Cy"])
    send("Ben", "question", ["id": 1])
    send("Cy", "answer", ["yes": false])
    XCTAssertEqual(view("Cy").questionTargets, ["Ana"])
  }

  func testAUnanimousAccusationEndsTheRound() {
    table(8)
    start()
    send("Ben", "accuse", ["target": "Cy"])
    XCTAssertFalse(view("Di").clockRunning)
    XCTAssertFalse(view("Cy").mayVote, "the suspect doesn't vote")
    send("Cy", "ballot", ["yes": false])
    for name in names.prefix(8) where name != "Ben" && name != "Cy" {
      XCTAssertEqual(view().stage, .playing)
      send(name, "ballot", ["yes": true])
    }
    XCTAssertEqual(view().outcome, .spyCaught)
    XCTAssertEqual(host.scores["Ben"], 2)
    XCTAssertEqual(host.scores["Ana"], 1)
    XCTAssertEqual(host.scores["Cy"], 0)
  }

  func testOneNoResumesTheRoundAndUsesUpTheAccusation() {
    table()
    start()
    send("Ana", "accuse", ["target": "Ben"])
    send("Cy", "ballot", ["yes": true])
    send("Di", "accuse", ["target": "Cy"])
    XCTAssertEqual(errors["Di"], "no_accusation")
    send("Di", "ballot", ["yes": false])
    XCTAssertTrue(view().clockRunning)
    XCTAssertEqual(view().failed?.suspect, "Ben")
    send("Ana", "accuse", ["target": "Cy"])
    XCTAssertEqual(errors["Ana"], "no_accusation")
    // The same suspect can be named again by someone else, including the spy.
    send("Cy", "accuse", ["target": "Ben"])
    send("Ana", "ballot", ["yes": true])
    send("Di", "ballot", ["yes": true])
    XCTAssertEqual(view().outcome, .wrongPerson("Ben"))
    XCTAssertEqual(host.scores["Cy"], 4)
  }

  func testTheSpyCanVeto() {
    table()
    start()
    send("Ana", "accuse", ["target": "Ben"])
    send("Di", "ballot", ["yes": true])
    send("Cy", "ballot", ["yes": false])
    XCTAssertTrue(view().clockRunning)
  }

  func testStaleAndInvalidActionsAreIgnored() {
    table()
    start()
    send("Ana", "accuse", ["target": "Nobody"])
    XCTAssertEqual(errors["Ana"], "bad_vote")
    XCTAssertTrue(view().canAccuse, "a bad pick doesn't use up the accusation")
    send("Ana", "accuse", ["target": "Cy", "round_id": 0])
    XCTAssertNil(view().accusation)
    send("Ana", "accuse", ["target": "Cy"])
    send("Ben", "ballot", ["yes": true, "id": 99])
    send("Ben", "ballot", ["yes": "maybe"])
    XCTAssertTrue(view("Ben").mayVote)
    send("Ben", "ask", ["target": "Di"])
    XCTAssertEqual(view().asker, "Ana", "no questions during a vote")
    send("Di", "reveal_spy")
    XCTAssertEqual(errors["Di"], "not_spy")
  }

  func testAVoteThatWaitsTooLongFails() async throws {
    table(timing: .init(voteLimit: 0.1))
    start()
    send("Ana", "accuse", ["target": "Cy"])
    try await Task.sleep(for: .milliseconds(300))
    XCTAssertTrue(view().clockRunning)
  }

  func testTheSpyCanOnlyStepForwardWhileTheClockRuns() {
    table().choosePlace = { "Zoo" }
    start()
    send("Ana", "accuse", ["target": "Ben"])
    send("Cy", "reveal_spy")
    XCTAssertEqual(errors["Cy"], "clock_stopped")
    send("Cy", "guess_location", ["location": "Zoo"])
    XCTAssertEqual(view().stage, .playing)
    send("Cy", "ballot", ["yes": false])
    send("Di", "ballot", ["yes": false])
    send("Cy", "reveal_spy")
    XCTAssertTrue(view("Di").spyRevealed)
    XCTAssertEqual(view("Di").spy, "Cy")
    send("Ben", "accuse", ["target": "Cy"])
    XCTAssertEqual(errors["Ben"], "no_accusation")
    send("Cy", "guess_location", ["location": "Atlantis"])
    XCTAssertEqual(errors["Cy"], "bad_guess")
    send("Cy", "guess_location", ["location": "Farm"])
    XCTAssertEqual(view().outcome, .spyMissed("Farm"))
    XCTAssertEqual(host.scores, ["Ana": 1, "Ben": 1, "Cy": 0, "Di": 1])
  }

  func testFinalAccusationsGoRoundTheTable() async throws {
    table(starter: "Ben", timing: .init(secondsPerMinute: 0.02, voteLimit: 30))
    start()
    try await Task.sleep(for: .milliseconds(400))
    XCTAssertTrue(view().finale)
    XCTAssertEqual(view().finalAccuser, "Ben")
    send("Cy", "guess_location", ["location": "Zoo"])
    send("Ana", "accuse", ["target": "Cy"])
    XCTAssertEqual(errors["Ana"], "no_accusation")
    send("Ben", "accuse", ["target": "Cy"])
    send("Ana", "ballot", ["yes": true])
    send("Di", "ballot", ["yes": false])
    XCTAssertEqual(view().finalAccuser, "Cy")
    send("Cy", "pass_final")
    XCTAssertEqual(view().finalAccuser, "Di")
    send("Di", "pass_final")
    XCTAssertEqual(view().finalAccuser, "Ana")
    send("Ana", "pass_final")
    XCTAssertEqual(view().outcome, .timeUp)
    XCTAssertEqual(host.scores["Cy"], 2)
  }

  func testAFinalAccusationCanCatchTheSpy() async throws {
    table(3, timing: .init(secondsPerMinute: 0.02, voteLimit: 30))
    start()
    send("Ben", "accuse", ["target": "Cy"])
    send("Ana", "ballot", ["yes": false])
    try await Task.sleep(for: .milliseconds(400))
    XCTAssertEqual(view().finalAccuser, "Ana")
    send("Ana", "pass_final")
    XCTAssertTrue(view("Ben").canAccuse, "a used-up player can accuse again at the end")
    send("Ben", "accuse", ["target": "Cy"])
    send("Ana", "ballot", ["yes": true])
    XCTAssertEqual(view().outcome, .spyCaught)
    XCTAssertEqual(host.scores["Ben"], 2)
  }

  func testASpyWhoNeverGuessesLoses() async throws {
    table(timing: .init(guessLimit: 0.05))
    start()
    send("Cy", "reveal_spy")
    try await Task.sleep(for: .milliseconds(300))
    XCTAssertEqual(view().outcome, .spyMissed(""))
    XCTAssertEqual(host.scores, ["Ana": 1, "Ben": 1, "Cy": 0, "Di": 1])
  }

  func testAnIdleFinaleEventuallyEnds() async throws {
    table(timing: .init(secondsPerMinute: 0.01, voteLimit: 0.05))
    start()
    try await Task.sleep(for: .milliseconds(800))
    XCTAssertEqual(view().outcome, .timeUp)
  }

  func testTheClockWaitsDuringAVote() async throws {
    table(timing: .init(secondsPerMinute: 0.1, voteLimit: 30))
    start()
    send("Ana", "accuse", ["target": "Cy"])
    try await Task.sleep(for: .milliseconds(1000))
    XCTAssertNotNil(view().accusation)
    XCTAssertFalse(view().finale)
    let left = view().secondsLeft()
    XCTAssertGreaterThan(left, 0.5)
    send("Ben", "ballot", ["yes": false])
    send("Di", "ballot", ["yes": false])
    try await Task.sleep(for: .milliseconds(1000))
    XCTAssertTrue(view().finale)
  }

  func testAwayPlayersDontHoldUpAVote() {
    table()
    start()
    send("Ana", "accuse", ["target": "Cy"])
    send("Ben", "ballot", ["yes": true])
    host.lost("Di")
    XCTAssertEqual(view().outcome, .spyCaught)
  }

  func testReturningPlayersSeeTheVote() {
    table()
    start()
    send("Ana", "ask", ["target": "Ben"])
    send("Ana", "question", ["id": 0])
    send("Ben", "answer", ["yes": true])
    host.lost("Di")
    send("Ana", "accuse", ["target": "Cy"])
    seats["Di2"] = Room(code: "abcdef", me: "Di")
    seats["Di2"] = view("Di")
    send("Di2", "join_game", ["room": "abcdef", "user": "Di", "token": "Di"])
    send("Di2", "sync_state")
    XCTAssertEqual(view("Di2").asker, "Ben")
    XCTAssertEqual(view("Di2").role, view("Di").role)
    XCTAssertTrue(view("Di2").mayVote)
  }

  func testLeavingMovesThingsAlong() {
    table(5)
    start()
    send("Ana", "ask", ["target": "Ben"])
    send("Ben", "leave_game")
    XCTAssertEqual(view().asker, "Ana")
    XCTAssertNil(view().asked)
    send("Ana", "accuse", ["target": "Di"])
    send("Di", "leave_game")
    XCTAssertTrue(view().clockRunning)
    XCTAssertTrue(view().canAccuse, "the accusation is given back")
    host.lost("Ana")
    send("Eve", "skip_turn")
    XCTAssertEqual(view("Eve").asker, "Cy")
  }

  func testLeavingDuringTheFinale() async throws {
    table(5, starter: "Ben", timing: .init(secondsPerMinute: 0.01, voteLimit: 30, awayLimit: 0.05))
    start()
    try await Task.sleep(for: .milliseconds(300))
    send("Ben", "leave_game")
    XCTAssertEqual(view().finalAccuser, "Cy")
    send("Cy", "pass_final")
    host.lost("Di")
    try await Task.sleep(for: .milliseconds(300))
    XCTAssertEqual(view().finalAccuser, "Eve")
  }

  func testScoresCarryAcrossRoundsAndResetForANewGame() {
    table(spy: nil, starter: nil)
    send("Ana", "update_settings", ["rounds": 2])
    start()
    let first = host.currentSpy!
    let firstPlace = host.currentPlace!
    send(first, "guess_location", ["location": firstPlace])
    send("Ana", "update_settings", ["rounds": 6])
    XCTAssertEqual(host.settings.rounds, 2, "the agreed length stays for the whole game")
    start()
    XCTAssertEqual(view().matchRound, 2)
    XCTAssertEqual(view().asker, first, "last round's spy asks first")
    XCTAssertNotEqual(host.currentPlace, firstPlace)
    let second = host.currentSpy!
    send(second, "guess_location", ["location": host.currentPlace!])
    XCTAssertTrue(view("Ben").matchOver)
    XCTAssertEqual(view("Ben").scores.values.reduce(0, +), 8)
    XCTAssertTrue(view("Ben").leaders.contains(first))
    send("Ana", "update_settings", ["rounds": 40])
    XCTAssertEqual(host.settings.rounds, 10)
    start()
    XCTAssertEqual(view().matchRound, 1)
    XCTAssertEqual(view().scores.values.reduce(0, +), 0)
    XCTAssertFalse(view().matchOver)
  }

  func testACalledOffRoundDoesNotCount() {
    table()
    start()
    send("Ana", "end_game")
    XCTAssertEqual(view().outcome, .stopped)
    XCTAssertEqual(view().matchRound, 0)
  }

  func testPlacesNeverRepeatWithinAGame() {
    table(spy: nil, starter: nil)
    send("Ana", "update_settings", ["rounds": 10])
    var seen: Set<String> = []
    for _ in 0..<10 {
      start()
      let place = host.currentPlace!
      XCTAssertTrue(seen.insert(place).inserted)
      send(host.currentSpy!, "guess_location", ["location": place])
    }
    XCTAssertTrue(view().matchOver)
  }
}
