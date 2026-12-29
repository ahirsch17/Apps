import XCTest
@testable import Hideout

/// Whole games between several copies of the app, each running the real link and host rules.
@MainActor
final class PlayTests: XCTestCase {
  private var network = LoopbackNetwork()
  private var stores: [HideoutStore] = []
  private var links: [NearbyLink] = []
  private var transports: [LoopbackTransport] = []

  override func setUp() async throws {
    network = LoopbackNetwork()
  }

  override func tearDown() async throws {
    stores.forEach { $0.leave() }
    stores = []
    links = []
    transports = []
  }

  private func phone(timing: HostRoom.Timing = .init(secondsPerMinute: 60, lobbyGrace: 0.6, spyGrace: 0.8),
                     search: Duration = .milliseconds(400), patience: Duration = .seconds(3)) -> HideoutStore {
    let network = network
    let link = NearbyLink(transport: { [unowned self] in
      let transport = network.transport()
      self.transports.append(transport)
      return transport
    }, timing: timing, heartbeat: 0.1)
    let store = HideoutStore(link: link, retry: .milliseconds(50), searchTime: search, patience: patience)
    stores.append(store)
    links.append(link)
    return store
  }

  private func table(_ names: [String] = ["Ana", "Ben", "Cy", "Di"], spy: String = "Cy", place: String = "Farm",
                     timing: HostRoom.Timing = .init(secondsPerMinute: 60, lobbyGrace: 0.6, spyGrace: 0.8),
                     patience: Duration = .seconds(3)) async throws -> [HideoutStore] {
    let all = names.map { _ in phone(timing: timing, patience: patience) }
    links[0].configureRoom = { room in
      room.chooseSpy = { players in players.contains(spy) ? spy : players[players.count - 1] }
      room.choosePlace = { place }
    }
    all[0].create(name: names[0])
    try await until("room opens") { all[0].room?.players == [names[0]] }
    let code = try XCTUnwrap(all[0].room?.code)
    for i in 1..<names.count {
      all[i].join(code: code.uppercased(), name: names[i])
      try await until("\(names[i]) is in") { all.prefix(i + 1).allSatisfy { $0.room?.players.count == i + 1 } }
    }
    return all
  }

  private func start(_ all: [HideoutStore]) async throws {
    all[0].start()
    try await until("round starts") { all.allSatisfy { $0.room?.stage == .playing } }
  }

  private func everyone(_ all: [HideoutStore], sees outcome: Outcome) async throws {
    try await until("everyone sees \(outcome)") { all.allSatisfy { $0.room?.outcome == outcome } }
    for store in all {
      XCTAssertNotNil(store.room?.spy)
      XCTAssertNotNil(store.room?.location)
    }
  }

  private func until(_ what: String, steps: Int = 300, _ done: () -> Bool) async throws {
    for _ in 0..<steps {
      if done() { return }
      try await Task.sleep(for: .milliseconds(10))
    }
    XCTFail("Never happened: \(what)")
    throw CancellationError()
  }

  func testLobbyAndJoinErrors() async throws {
    let all = try await table(["Ana", "Ben"])
    let code = try XCTUnwrap(all[0].room?.code)
    XCTAssertTrue(all[0].room?.isHost == true)
    XCTAssertFalse(all[1].room?.isHost == true)
    XCTAssertFalse(all[0].room?.canStart == true)

    let copy = phone()
    copy.join(code: code, name: "ben")
    try await until("taken name") { copy.message == "Someone in that game is already called ben." }
    XCTAssertNil(copy.room)

    let lost = phone()
    lost.join(code: "zzzzzz", name: "Zed")
    try await until("unknown code") { !lost.isEntering && lost.message?.hasPrefix("Couldn't find that game") == true }
    XCTAssertTrue(lost.suggestsSettings)

    all[0].setMinutes(12)
    try await until("minutes sync") { all[1].room?.minutes == 12 }
    all[0].setMinutes(99)
    try await until("minutes capped") { all[1].room?.minutes == 15 }
  }

  func testStartKeepsSecrets() async throws {
    let all = try await table()
    try await start(all)
    for store in all {
      let room = try XCTUnwrap(store.room)
      if room.me == "Cy" {
        XCTAssertTrue(room.isSpy)
        XCTAssertNil(room.location)
      } else {
        XCTAssertFalse(room.isSpy)
        XCTAssertNil(room.spy, "agents don't know who the spy is")
        XCTAssertEqual(room.location, "Farm")
        XCTAssertNotNil(room.role)
        XCTAssertTrue(room.canAccuse)
      }
    }
  }

  private func accuse(_ all: [HideoutStore], by: Int, _ suspect: String) async throws {
    all[by].accuse(suspect)
    try await until("vote opens") { all.allSatisfy { $0.room?.accusation?.suspect == suspect } }
  }

  func testVoteCatchesSpyAndPlayAgain() async throws {
    let all = try await table()
    try await start(all)
    let asker = try XCTUnwrap(all.first { $0.room?.myTurn == true })
    let next = try XCTUnwrap(asker.room?.questionTargets.first)
    asker.ask(next)
    try await until("question opens") { all.allSatisfy { $0.room?.asked == next } }
    asker.askQuestion(Conversation.questions[0])
    try await until("answer opens") { all.allSatisfy { $0.room?.questionID == 0 } }
    try XCTUnwrap(all.first { $0.room?.me == next }).answer(true)
    try await until("turn passes") { all.allSatisfy { $0.room?.asker == next && $0.room?.turn == 1 } }

    try await accuse(all, by: 0, "Cy")
    all[1].vote(true)
    try await until("Ben voted") { all.allSatisfy { $0.room?.accusation?.voted.contains("Ben") == true } }
    all[3].vote(true)
    try await everyone(all, sees: .spyCaught)
    XCTAssertEqual(all[0].room?.spy, "Cy")
    XCTAssertTrue(all.allSatisfy { $0.room?.scores == ["Ana": 2, "Ben": 1, "Cy": 0, "Di": 1] })

    let code = try XCTUnwrap(all[0].room?.code)
    try await start(all)
    for store in all {
      XCTAssertEqual(store.room?.code, code)
      XCTAssertEqual(store.room?.players, ["Ana", "Ben", "Cy", "Di"])
      XCTAssertNil(store.room?.accusation)
      XCTAssertNil(store.room?.outcome)
      XCTAssertEqual(store.room?.matchRound, 2)
      XCTAssertEqual(store.room?.asker, "Cy")
      XCTAssertEqual(store.room?.scores["Ana"], 2)
    }
  }

  func testAFullGameEndsWithAWinner() async throws {
    let all = try await table()
    all[0].setRounds(2)
    try await until("rounds sync") { all.allSatisfy { $0.room?.settings.rounds == 2 } }
    for round in 1...2 {
      try await start(all)
      XCTAssertEqual(all[1].room?.matchRound, round)
      all[2].revealSpy()
      try await until("spy revealed") { all.allSatisfy { $0.room?.spyRevealed == true && $0.room?.spy == "Cy" } }
      all[2].guess("Farm")
      try await everyone(all, sees: .spyGuessed("Farm"))
    }
    XCTAssertTrue(all.allSatisfy { $0.room?.matchOver == true && $0.room?.leaders == ["Cy"] && $0.room?.scores["Cy"] == 8 })
    try await start(all)
    XCTAssertTrue(all.allSatisfy { $0.room?.matchOver == false && $0.room?.scores["Cy"] == 0 })
  }

  func testHostCanLockThePhoneWithoutEndingTheGame() async throws {
    let all = try await table()
    try await start(all)
    all[0].scene(.background)
    XCTAssertEqual(all[0].room?.stage, .playing)
    XCTAssertTrue(all.dropFirst().allSatisfy { $0.room?.stage == .playing })
    all[0].scene(.active)
    try await Task.sleep(for: .milliseconds(200))
    XCTAssertTrue(all.allSatisfy { $0.room?.stage == .playing && $0.isConnected })
    all[2].guess("Farm")
    try await everyone(all, sees: .spyGuessed("Farm"))
  }

  func testTimerChosenAfterARoundIsUsedNext() async throws {
    let all = try await table()
    XCTAssertTrue(all.allSatisfy { $0.room?.minutes == 8 })
    try await start(all)
    all[2].guess("Zoo")
    try await everyone(all, sees: .spyMissed("Zoo"))
    all[0].setMinutes(5)
    try await until("everyone sees the new length") { all.allSatisfy { $0.room?.minutes == 5 } }
    try await start(all)
    let left = try XCTUnwrap(all[1].room?.endsAt).timeIntervalSinceNow
    XCTAssertEqual(left, 5 * 60, accuracy: 3)
  }

  func testWrongPersonAndFailedVote() async throws {
    let all = try await table()
    try await start(all)
    try await accuse(all, by: 0, "Ben")
    all[2].vote(true)
    all[3].vote(false)
    try await until("clock resumes") { all.allSatisfy { $0.room?.clockRunning == true && $0.room?.failed?.suspect == "Ben" } }
    try await accuse(all, by: 2, "Ben")
    all[0].vote(true)
    all[3].vote(true)
    try await everyone(all, sees: .wrongPerson("Ben"))
    XCTAssertEqual(all[1].room?.scores["Cy"], 4)
  }

  func testSpyGuesses() async throws {
    let all = try await table()
    try await start(all)
    all[2].guess("Farm")
    try await everyone(all, sees: .spyGuessed("Farm"))
    XCTAssertEqual(all[2].room?.location, "Farm")

    try await start(all)
    all[2].guess("Zoo")
    try await everyone(all, sees: .spyMissed("Zoo"))
  }

  func testTimeoutAndStaleTimer() async throws {
    let timing = HostRoom.Timing(secondsPerMinute: 0.1, lobbyGrace: 0.6, spyGrace: 0.8, voteLimit: 30)
    let all = try await table(timing: timing)
    try await start(all)
    try await Task.sleep(for: .milliseconds(500))
    all[2].guess("Farm")
    try await everyone(all, sees: .spyGuessed("Farm"))
    try await start(all)
    // The first round's timer would have fired by now.
    try await Task.sleep(for: .milliseconds(450))
    XCTAssertTrue(all.allSatisfy { $0.room?.stage == .playing })
    try await until("time up") { all.allSatisfy { $0.room?.finale == true } }
    for _ in 0..<4 {
      let name = try XCTUnwrap(all[0].room?.finalAccuser)
      let player = try XCTUnwrap(all.first { $0.room?.me == name })
      player.accuse(try XCTUnwrap(player.room?.suspects.first))
      try await until("final vote") { all.allSatisfy { $0.room?.accusation != nil } }
      for store in all where store.room?.mayVote == true { store.vote(false) }
      try await until("vote fails") { all.allSatisfy { $0.room?.accusation == nil && $0.room?.finalAccuser != name } }
    }
    try await everyone(all, sees: .timeUp)
    XCTAssertEqual(all[2].room?.location, "Farm")
  }

  func testDisconnectAndRejoinMidRound() async throws {
    let all = try await table()
    try await start(all)
    let role = all[1].room?.role
    network.delay = .milliseconds(150)
    all[1].drop()
    try await until("Ben is away") { all[0].room?.away == ["Ben"] && !all[1].isConnected }
    all[0].accuse("Cy")
    all[1].vote(true)
    try await until("Ben is back") { all[1].isConnected && all[0].room?.away.isEmpty == true }
    try await until("Ben sees the vote") { all[1].room?.mayVote == true }
    XCTAssertEqual(all[1].room?.stage, .playing)
    XCTAssertEqual(all[1].room?.role, role)
    all[1].vote(true)
    all[3].vote(true)
    try await everyone(all, sees: .spyCaught)
  }

  func testRoundEndingWhileAwayIsRevealedOnReturn() async throws {
    let all = try await table()
    try await start(all)
    network.delay = .milliseconds(250)
    all[1].drop()
    try await until("Ben is away") { all[0].room?.away == ["Ben"] }
    all[2].guess("Zoo")
    try await until("round over") { all[0].room?.outcome == .spyMissed("Zoo") }
    try await until("Ben learns the result") { all[1].room?.outcome == .spyMissed("Zoo") }
    XCTAssertEqual(all[1].room?.spy, "Cy")
    try await until("Ben is listed again") { all.allSatisfy { $0.room?.players.count == 4 } }
  }

  func testSilentDisconnectIsNoticed() async throws {
    let all = try await table()
    transports[1].muted = true
    try await until("Ben's seat is freed") { all[0].room?.players.contains("Ben") == false }
  }

  func testLobbyDisconnectRejoins() async throws {
    let all = try await table()
    network.delay = .milliseconds(100)
    all[1].drop()
    try await until("Ben reconnects") { !all[1].isConnected }
    try await until("Ben is back") { all[1].isConnected }
    try await Task.sleep(for: .milliseconds(800))
    XCTAssertEqual(all[0].room?.players, ["Ana", "Ben", "Cy", "Di"])
  }

  func testLeavingMidRound() async throws {
    let all = try await table()
    try await start(all)
    let code = try XCTUnwrap(all[0].room?.code)
    let late = phone()
    late.join(code: code, name: "Eve")
    try await until("latecomer waits") { late.message == "A round is on. Join when it ends." }

    try await accuse(all, by: 0, "Di")
    all[1].vote(true)
    try await until("two votes") { all[0].room?.accusation?.voted.count == 2 }
    all[3].leave()
    try await until("Ana may accuse again") { all[0].room?.canAccuse == true && all[0].room?.players.count == 3 }
    try await accuse(Array(all.prefix(3)), by: 0, "Cy")
    all[1].vote(true)
    try await everyone(Array(all.prefix(3)), sees: .spyCaught)

    late.join(code: code, name: "Eve")
    let next = Array(all.prefix(3)) + [late]
    try await until("Eve joins") { next.allSatisfy { $0.room?.players.count == 4 } }
    try await start(next)
    all[2].leave()
    try await everyone([all[0], all[1], late], sees: .spyLeft)
  }

  func testSpyWhoNeverReturnsEndsTheRound() async throws {
    let all = try await table()
    try await start(all)
    transports[2].muted = true
    network.delay = .seconds(10)
    try await until("spy gone") { all[0].room?.outcome == .spyLeft }
  }

  func testHostLeaves() async throws {
    let all = try await table()
    try await start(all)
    all[0].leave()
    try await until("guests told") { all.dropFirst().allSatisfy { $0.room == nil && $0.message == "Ana ended the game." } }
  }

  func testHostVanishingEventuallyCloses() async throws {
    let all = try await table(["Ana", "Ben", "Cy"], patience: .milliseconds(400))
    transports[0].muted = true
    network.delay = .seconds(10)
    try await until("guest gives up") { all[1].room == nil && all[1].message?.hasPrefix("Lost the connection") == true }
  }

  func testHostRemovesPlayer() async throws {
    let all = try await table()
    let code = try XCTUnwrap(all[0].room?.code)
    all[0].remove("Di")
    try await until("Di removed") { all[3].room == nil && all[3].message == "The host removed you from the game." }
    try await until("others see it") { all.prefix(3).allSatisfy { $0.room?.players == ["Ana", "Ben", "Cy"] } }
    all[3].join(code: code, name: "Di")
    try await until("Di stays out") { all[3].message == "The host removed you from this game." }
  }

  func testRoomIsCapped() async throws {
    let all = try await table((1...8).map { "P\($0)" }, spy: "P2")
    let extra = phone()
    extra.join(code: try XCTUnwrap(all[0].room?.code), name: "P9")
    try await until("full") { extra.message?.hasPrefix("That game is full") == true }
    try await start(all)
    try await accuse(all, by: 0, "P2")
    for store in all { store.vote(true) }
    try await everyone(all, sees: .spyCaught)

  }

  func testThreePlayerGame() async throws {
    let all = try await table(["Ana", "Ben", "Cy"])
    try await start(all)
    try await accuse(all, by: 1, "Cy")
    all[0].vote(true)
    try await everyone(all, sees: .spyCaught)
  }

  func testHostLeavesDuringAFinalVote() async throws {
    let all = try await table(timing: .init(secondsPerMinute: 0.02, lobbyGrace: 0.6, spyGrace: 0.8, voteLimit: 30))
    try await start(all)
    try await until("time up") { all.allSatisfy { $0.room?.finale == true } }
    all[0].leave()
    try await until("guests told") { all.dropFirst().allSatisfy { $0.room == nil && $0.message == "Ana ended the game." } }
  }

  /// Plays whatever the practice screen is asking for.
  private func practiceStep(_ store: HideoutStore, honestly: Bool = true) {
    guard let room = store.room, room.stage == .playing else { return }
    if room.mayVote { return store.vote(false) }
    if room.finale, room.canAccuse { return store.passFinal() }
    switch store.prompt {
    case .ask(_, let questions): store.practiceAsk(questions[0])
    case .answer(_, let question):
      let truth = room.location.map { Conversation.answer(to: question, at: $0) } ?? true
      store.practiceAnswer(honestly ? truth : !truth)
    case .wait:
      break
    case .choose:
      if let target = room.questionTargets.first {
        store.ask(target)
      }
    }
  }

  func testPracticeGame() async throws {
    let store = phone()
    store.startPractice(name: "", pace: 0.02)
    try await until("bots seated") { store.room?.players.count == 4 }
    XCTAssertTrue(store.isPractice)
    store.start()
    try await until("practice starts") { store.room?.stage == .playing }
    XCTAssertEqual(store.room?.isSpy, false)
    XCTAssertNotEqual(store.room?.asker, "You")
    var answered = false
    for _ in 0..<600 where store.room?.stage == .playing {
      if case .answer = store.prompt { answered = true }
      practiceStep(store)
      if store.conversation.filter({ $0.answer != nil }).count >= 5, answered { break }
      try await Task.sleep(for: .milliseconds(10))
    }
    XCTAssertGreaterThanOrEqual(store.conversation.filter { $0.answer != nil }.count, 5)
    XCTAssertTrue(answered, "the person gets asked questions")
    let log = store.conversation
    for (a, b) in zip(log, log.dropFirst()) {
      XCTAssertEqual(b.asker, a.answerer, "the answerer asks next")
      XCTAssertNotEqual(b.answerer, a.asker, "nobody asks straight back")
      XCTAssertFalse(a.answer?.isEmpty ?? true)
    }
    try await until("clock running") {
      practiceStep(store)
      return store.room?.canAccuse == true || store.room?.stage == .over
    }
    if store.room?.stage == .playing { store.accuse(try XCTUnwrap(store.room?.suspects.first)) }
    try await until("practice ends", steps: 1500) {
      practiceStep(store)
      return store.room?.stage == .over
    }
    store.start()
    try await until("second practice") { store.room?.stage == .playing && store.room?.matchRound == 2 }
    XCTAssertEqual(store.room?.isSpy, true)
    store.leave()
    XCTAssertFalse(store.isPractice)
    XCTAssertNil(store.room)
    store.create(name: "Ana")
    try await until("real game after practice") { store.room?.players == ["Ana"] }
  }

  func testAPracticeRoundFinishesOnItsOwn() async throws {
    let store = phone()
    store.startPractice(name: "Ana", pace: 0.02)
    try await until("bots seated") { store.room?.players.count == 4 }
    store.start()
    try await until("practice starts") { store.room?.stage == .playing }
    for _ in 0..<1500 where store.room?.stage == .playing {
      practiceStep(store)
      try await Task.sleep(for: .milliseconds(10))
    }
    XCTAssertEqual(store.room?.stage, .over, "a practice round ends on its own")
    XCTAssertNotNil(store.room?.outcome?.spyWins)
    let place = try XCTUnwrap(store.room?.location)
    let spy = try XCTUnwrap(store.room?.spy)
    for item in store.conversation where item.answerer != spy && item.answer != nil && item.answerer != "Ana" {
      let question = try XCTUnwrap(Conversation.questions.first { $0.text == item.question })
      let truth = Conversation.answer(to: question, at: place)
      XCTAssertEqual(item.answer, truth ? "Yes" : "No")
    }
  }

  func testBadNamesAreRefused() {
    let store = phone()
    store.create(name: "   ")
    XCTAssertEqual(store.message, NameRules.Problem.empty.message)
    store.create(name: "sh1t")
    XCTAssertEqual(store.message, NameRules.Problem.unkind.message)
    XCTAssertFalse(store.isEntering)
  }
}
