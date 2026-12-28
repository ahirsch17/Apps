import XCTest
@testable import Hideout

@MainActor
final class HostRoomTests: XCTestCase {
  private var room: HostRoom!
  private var heard: [(peer: String, event: String, data: [String: Any])] = []

  override func setUp() async throws {
    heard = []
    room = HostRoom(code: "abcdef", host: "Ana", peer: "h", token: "t0", minutes: 8)
    room.emit = { [unowned self] in self.heard.append(($0, $1, $2)) }
    room.chooseSpy = { _ in "Cy" }
    room.choosePlace = { "Zoo" }
    room.open()
    for (i, name) in ["Ben", "Cy", "Di"].enumerated() {
      room.handle("join_game", ["room": "abcdef", "user": name, "token": "t\(i + 1)"], from: "p\(i + 1)")
    }
  }

  override func tearDown() async throws { room.close() }

  private func last(_ event: String, to peer: String) -> [String: Any]? {
    heard.last { $0.event == event && $0.peer == peer }?.data
  }

  func testOnlyHostControlsTheRoom() {
    for event in ["start_game", "update_time_limit", "end_game", "kick_player"] {
      heard = []
      room.handle(event, ["user": "Ana", "minutes": 5, "target": "Cy"], from: "p1")
      XCTAssertEqual(last("error", to: "p1")?["code"] as? String, "host_only", event)
    }
    XCTAssertEqual(room.minutes, 8)
    XCTAssertEqual(room.playerNames.count, 4)
  }

  func testStrangersCannotAct() {
    room.handle("vote_spy", ["user": "Ben", "vote_for": "Cy"], from: "x")
    XCTAssertEqual(last("error", to: "x")?["code"] as? String, "not_member")
  }

  func testSecretsStayOnTheHost() {
    room.handle("start_game", [:], from: "h")
    let spy = last("game_started", to: "p2")
    XCTAssertNil(spy?["location"])
    XCTAssertNil(spy?["spy"])
    XCTAssertEqual(spy?["is_spy"] as? Bool, true)
    XCTAssertNil(last("game_started", to: "p1")?["spy"])
    room.handle("sync_state", [:], from: "p2")
    XCTAssertNil(last("state_sync", to: "p2")?["location"])
  }

  func testVotesUseTheConnectionIdentity() {
    room.handle("start_game", [:], from: "h")
    room.handle("vote_spy", ["user": "Di", "vote_for": "Cy"], from: "p1")
    XCTAssertEqual(last("vote_recorded", to: "h")?["voters"] as? [String], ["Ben"])
    room.handle("vote_spy", ["vote_for": "Ben"], from: "p2")
    XCTAssertEqual(last("vote_recorded", to: "h")?["voters"] as? [String], ["Ben"], "the spy has no vote")
    room.handle("vote_spy", ["vote_for": "Nobody"], from: "p3")
    XCTAssertEqual(last("error", to: "p3")?["code"] as? String, "bad_vote")
    room.handle("guess_location", ["user": "Cy", "location": "Zoo"], from: "p1")
    XCTAssertEqual(last("error", to: "p1")?["code"] as? String, "not_spy")
  }

  func testEarlyTimeoutIsIgnored() {
    room.handle("start_game", [:], from: "h")
    room.handle("end_game", ["reason": "time"], from: "h")
    XCTAssertNil(last("game_ended", to: "h"))
  }

  func testRejoinNeedsTheSameToken() {
    room.lost("p1")
    room.handle("join_game", ["room": "abcdef", "user": "Ben", "token": "other"], from: "x")
    XCTAssertEqual(last("error", to: "x")?["code"] as? String, "name_taken")
    room.handle("join_game", ["room": "abcdef", "user": "Ben", "token": "t1"], from: "y")
    XCTAssertEqual(last("joined_room", to: "y")?["user"] as? String, "Ben")
  }

  func testNamesAreChecked() {
    room.handle("join_game", ["room": "abcdef", "user": String(repeating: "a", count: 30), "token": "n1"], from: "x")
    XCTAssertEqual(last("error", to: "x")?["code"] as? String, "bad_name")
    room.handle("join_game", ["room": "abcdef", "user": "fuck", "token": "n2"], from: "y")
    XCTAssertEqual(last("error", to: "y")?["code"] as? String, "bad_name")
  }

  func testDefaultRoundIsEightMinutesAndTheHostCanChangeIt() {
    XCTAssertEqual(room.minutes, 8)
    room.handle("start_game", [:], from: "h")
    room.handle("update_time_limit", ["minutes": 4], from: "h")
    XCTAssertEqual(room.minutes, 8, "the clock stays put during a round")
    room.handle("guess_location", ["location": "Zoo"], from: "p2")
    room.handle("update_time_limit", ["minutes": 4], from: "h")
    XCTAssertEqual(room.minutes, 4)
    XCTAssertEqual(last("time_limit_updated", to: "p1")?["minutes"] as? Int, 4)
    room.handle("update_time_limit", ["minutes": 1], from: "h")
    XCTAssertEqual(room.minutes, 3)
    room.handle("update_time_limit", ["minutes": 40], from: "h")
    XCTAssertEqual(room.minutes, 15)
  }

  func testPlayAgainKeepsTheSamePlayers() {
    room.handle("start_game", [:], from: "h")
    room.handle("guess_location", ["location": "Beach"], from: "p2")
    heard = []
    room.handle("start_game", [:], from: "h")
    XCTAssertEqual(room.playerNames, ["Ana", "Ben", "Cy", "Di"])
    let started = heard.filter { $0.event == "game_started" }
    XCTAssertEqual(started.count, 4)
    XCTAssertEqual(started.first?.data["time_limit_minutes"] as? Int, 8)
    XCTAssertEqual((started.first?.data["locations"] as? [String])?.count, 30)
  }

  func testWireRejectsGarbage() {
    XCTAssertNil(Wire.decode(Data("nope".utf8)))
    XCTAssertNil(Wire.decode(Data(count: Wire.maxBytes + 1)))
    let bytes = Wire.encode("vote_spy", ["vote_for": "Cy"])!
    XCTAssertEqual(Wire.decode(bytes)?.event, "vote_spy")
  }
}
