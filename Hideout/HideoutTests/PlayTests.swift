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

  private func table(_ names: [String] = ["Ana", "Ben", "Cy", "Di"], spy: String = "Cy", place: String = "Beach",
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

  private func until(_ what: String, _ done: () -> Bool) async throws {
    for _ in 0..<300 {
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
        XCTAssertEqual(room.location, "Beach")
        XCTAssertEqual(room.votesNeeded, 3)
      }
    }
  }

  func testVoteCatchesSpyAndPlayAgain() async throws {
    let all = try await table()
    try await start(all)
    for i in [0, 1, 3] { all[i].accuse("Cy") }
    try await everyone(all, sees: .spyCaught)
    XCTAssertEqual(all[0].room?.spy, "Cy")

    let code = try XCTUnwrap(all[0].room?.code)
    try await start(all)
    for store in all {
      XCTAssertEqual(store.room?.code, code)
      XCTAssertEqual(store.room?.players, ["Ana", "Ben", "Cy", "Di"])
      XCTAssertNil(store.room?.myVote)
      XCTAssertNil(store.room?.outcome)
      XCTAssertTrue(store.room?.voters.isEmpty == true)
    }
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
    all[2].guess("Beach")
    try await everyone(all, sees: .spyGuessed("Beach"))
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

  func testWrongPersonAndTie() async throws {
    let all = try await table()
    try await start(all)
    all[0].accuse("Ben")
    all[1].accuse("Di")
    all[3].accuse("Ben")
    try await everyone(all, sees: .wrongPerson("Ben"))

    try await start(all)
    all[0].accuse("Ben")
    all[1].accuse("Di")
    all[3].accuse("Ana")
    try await everyone(all, sees: .tie)
  }

  func testSpyGuesses() async throws {
    let all = try await table()
    try await start(all)
    all[2].guess("Beach")
    try await everyone(all, sees: .spyGuessed("Beach"))
    XCTAssertEqual(all[2].room?.location, "Beach")

    try await start(all)
    all[2].guess("Zoo")
    try await everyone(all, sees: .spyMissed("Zoo"))
  }

  func testTimeoutAndStaleTimer() async throws {
    let timing = HostRoom.Timing(secondsPerMinute: 0.1, lobbyGrace: 0.6, spyGrace: 0.8)
    let all = try await table(timing: timing)
    try await start(all)
    try await Task.sleep(for: .milliseconds(500))
    all[2].guess("Beach")
    try await everyone(all, sees: .spyGuessed("Beach"))
    try await start(all)
    // The first round's timer would have fired by now.
    try await Task.sleep(for: .milliseconds(450))
    XCTAssertTrue(all.allSatisfy { $0.room?.stage == .playing })
    try await everyone(all, sees: .timeUp)
    XCTAssertEqual(all[2].room?.location, "Beach")
  }

  func testDisconnectAndRejoinMidRound() async throws {
    let all = try await table()
    try await start(all)
    all[0].accuse("Cy")
    network.delay = .milliseconds(150)
    all[1].drop()
    try await until("Ben is away") { all[0].room?.away == ["Ben"] && !all[1].isConnected }
    all[1].accuse("Cy")
    try await until("Ben is back") { all[1].isConnected && all[0].room?.away.isEmpty == true }
    try await until("Ben's vote arrives") { all[0].room?.voters.contains("Ben") == true }
    XCTAssertEqual(all[1].room?.stage, .playing)
    all[3].accuse("Cy")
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

    all[0].accuse("Di")
    all[1].accuse("Cy")
    try await until("two votes") { all[0].room?.voters.count == 2 }
    all[3].leave()
    try await until("Ana may vote again") { all[0].room?.myVote == nil }
    all[0].accuse("Cy")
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
  }

  func testPracticeGame() async throws {
    let store = phone()
    store.startPractice(name: "", pace: 0.01)
    try await until("bots seated") { store.room?.players.count == 4 }
    XCTAssertTrue(store.isPractice)
    store.start()
    try await until("practice starts") { store.room?.stage == .playing }
    XCTAssertEqual(store.room?.isSpy, false)
    try await until("clues") { !store.clues.isEmpty }
    store.accuse(try XCTUnwrap(store.room?.suspects.first))
    try await until("practice ends") { store.room?.stage == .over }
    store.start()
    try await until("second practice") { store.room?.stage == .playing }
    XCTAssertEqual(store.room?.isSpy, true)
    store.leave()
    XCTAssertFalse(store.isPractice)
    XCTAssertNil(store.room)
    store.create(name: "Ana")
    try await until("real game after practice") { store.room?.players == ["Ana"] }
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
