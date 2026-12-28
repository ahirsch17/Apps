import XCTest
@testable import Hideout

final class RoomTests: XCTestCase {
  private let now = Date(timeIntervalSince1970: 1_000_000)

  private func started(me: String, spy: String = "Cy") -> Room {
    var room = Room(code: "db9b41", me: me)
    room.apply("player_joined", ["room": "db9b41", "players": ["Ana", "Ben", "Cy"]], now: now)
    room.apply("game_started", [
      "room": "db9b41", "starter": "Ana", "spy": spy, "location": "Beach",
      "time_limit_minutes": 6, "locations": ["Beach", "Zoo"],
    ], now: now)
    return room
  }

  func testJoiningFillsTheRoomAndFirstPlayerHosts() {
    var room = Room(code: "db9b41", me: "Ben")
    room.apply("player_joined", ["room": "db9b41", "players": ["Ana", "Ben"]])
    XCTAssertEqual(room.players, ["Ana", "Ben"])
    XCTAssertFalse(room.isHost)
    XCTAssertFalse(room.canStart)
    room.apply("player_left", ["room": "db9b41", "user": "Ana", "players": ["Ben"]])
    XCTAssertTrue(room.isHost)
  }

  func testAgentSeesThePlaceAndSpyDoesNot() {
    XCTAssertEqual(started(me: "Ana").location, "Beach")
    let spy = started(me: "Cy")
    XCTAssertTrue(spy.isSpy)
    XCTAssertNil(spy.location)
    XCTAssertEqual(spy.endsAt, now.addingTimeInterval(360))
  }

  func testVotes() {
    var room = started(me: "Ana")
    room.apply("vote_recorded", ["room": "db9b41", "votes": ["Ana": "Ben", "Cy": "Ben"]])
    XCTAssertEqual(room.voters, ["Ana"])
    XCTAssertEqual(room.votesNeeded, 2)

    var caught = room
    caught.apply("vote_results", ["room": "db9b41", "voted_spy": "Cy", "tie_breaker": false])
    XCTAssertEqual(caught.outcome, .spyCaught)
    XCTAssertEqual(caught.outcome?.spyWins, false)

    // The live server reports spy_won false here even though the wrong person was accused.
    var wrong = room
    wrong.apply("vote_results", ["room": "db9b41", "voted_spy": "Ben", "tie_breaker": false, "spy_won": false])
    XCTAssertEqual(wrong.outcome, .wrongPerson("Ben"))
    XCTAssertEqual(wrong.outcome?.spyWins, true)

    var tie = room
    tie.apply("vote_results", ["room": "db9b41", "voted_spy": "Ben", "tie_breaker": true])
    XCTAssertEqual(tie.outcome, .tie)
  }

  func testSpyGuess() {
    var room = started(me: "Cy")
    room.apply("spy_guess_result", ["room": "db9b41", "guess": "Zoo", "success": false, "actual_location": "Beach"])
    XCTAssertEqual(room.outcome, .spyMissed("Zoo"))
    XCTAssertEqual(room.location, "Beach")
    room.apply("game_ended", ["room": "db9b41", "reason": "done"])
    XCTAssertEqual(room.outcome, .spyMissed("Zoo"), "a finished round keeps its result")
  }

  func testTimeRunsOutOnThePhone() {
    var room = started(me: "Ana")
    room.tick(now: now.addingTimeInterval(359))
    XCTAssertEqual(room.stage, .playing)
    room.tick(now: now.addingTimeInterval(360))
    XCTAssertEqual(room.outcome, .timeUp)

    var spy = started(me: "Cy")
    spy.tick(now: now.addingTimeInterval(360))
    XCTAssertEqual(spy.location, "Beach", "the spy finds out where everyone was")
  }

  func testSpyLeavingEndsTheRoundWithNoWinner() {
    var room = started(me: "Ana")
    // The live server still lists the person who tapped Leave.
    room.apply("player_left", ["room": "db9b41", "user": "Cy", "players": ["Ana", "Ben", "Cy"], "in_game": true])
    XCTAssertEqual(room.outcome, .spyLeft)
    XCTAssertNil(room.outcome?.spyWins)
  }

  func testALostConnectionIsNotLeaving() {
    var room = started(me: "Ana")
    room.apply("player_left", ["room": "db9b41", "user": "Cy"])
    XCTAssertEqual(room.stage, .playing, "the spy's phone locked; the round goes on")
    XCTAssertEqual(room.suspects, ["Ben", "Cy"])
    room.apply("player_left", ["room": "db9b41", "user": "Ben"])
    XCTAssertEqual(room.votesNeeded, 1)
    room.apply("player_joined", ["room": "db9b41", "user": "Ben", "players": ["Ana", "Ben", "Late"]])
    XCTAssertEqual(room.away, ["Cy"])
    XCTAssertEqual(room.players, ["Ana", "Ben", "Cy"], "nobody new sits down during a round")
  }

  func testAHostWhoVanishesFromTheLobbyHandsOver() {
    var room = Room(code: "db9b41", me: "Ben")
    room.apply("player_joined", ["room": "db9b41", "players": ["Ana", "Ben", "Cy", "Di"]])
    room.apply("player_left", ["room": "db9b41", "user": "Ana"])
    XCTAssertTrue(room.isHost)
    XCTAssertTrue(room.canStart)
  }

  func testARoundThatEndedWhileOffline() {
    let base: [String: Any] = ["room": "db9b41", "status": "ended", "players": ["Ana", "Ben", "Cy"], "location": "Beach"]
    var voted = started(me: "Cy")
    voted.apply("state_sync", base.merging(["votes": ["Ana": "Cy", "Ben": "Cy"]]) { $1 }, now: now)
    XCTAssertEqual(voted.outcome, .spyCaught)
    XCTAssertEqual(voted.location, "Beach")
    var unknown = started(me: "Ana")
    unknown.apply("state_sync", base.merging(["votes": [String: String]()]) { $1 }, now: now)
    XCTAssertEqual(unknown.outcome, .missed)
  }

  func testNextRoundStartsClean() {
    var room = started(me: "Ana")
    room.myVote = "Ben"
    room.apply("vote_results", ["room": "db9b41", "voted_spy": "Cy"])
    room.apply("game_started", ["room": "db9b41", "spy": "Ana", "location": "Zoo", "starter": "Ben"], now: now)
    XCTAssertEqual(room.stage, .playing)
    XCTAssertTrue(room.isSpy)
    XCTAssertNil(room.location)
    XCTAssertNil(room.myVote)
    XCTAssertNil(room.outcome)
  }

  func testOtherRoomsAreIgnored() {
    var room = started(me: "Ana")
    room.apply("vote_results", ["room": "other", "voted_spy": "Cy"])
    XCTAssertEqual(room.stage, .playing)
  }

  func testCodesTypedInCapitalsStillWork() {
    XCTAssertEqual(RoomCode.clean(" D9E 610 "), "d9e610")
    XCTAssertEqual(RoomCode.clean("d9e6101234"), "d9e610")
  }

  func testHiddenSpyIsRevealedAtTheEnd() {
    var room = Room(code: "db9b41", me: "Ana")
    room.apply("game_started", [
      "room": "db9b41", "host": "Ben", "round_id": 1, "is_spy": false, "location": "Beach",
      "room_state": ["players": ["Ana", "Ben", "Cy"]],
    ], now: now)
    XCTAssertEqual(room.host, "Ben")
    XCTAssertNil(room.spy)
    XCTAssertEqual(room.votesNeeded, 2)
    room.apply("vote_results", ["room": "db9b41", "voted_spy": "Cy", "spy": "Cy", "location": "Beach"])
    XCTAssertEqual(room.outcome, .spyCaught)
  }

  func testNameRules() {
    XCTAssertEqual(NameRules.clean("  Ana \u{200B}  Lee "), "Ana Lee")
    XCTAssertNil(NameRules.problem("Cassie"))
    XCTAssertNil(NameRules.problem("Dickens"))
    XCTAssertNil(NameRules.problem("José"))
    XCTAssertEqual(NameRules.problem("fuuuck"), .unkind)
    XCTAssertEqual(NameRules.problem("a s s"), .unkind)
    XCTAssertEqual(NameRules.problem(String(repeating: "x", count: 15)), .tooLong)
  }

  func testPlacesAreFamilyFriendlyAndHaveClues() {
    let names = Set(Place.all.map(\.name))
    XCTAssertFalse(names.contains("Casino"))
    XCTAssertFalse(names.contains("Nightclub"))
    XCTAssertEqual(Set(Clues.byPlace.keys), names)
  }

  func testEveryPlaceHasItsOwnPicture() {
    XCTAssertEqual(Place.all.count, 30)
    XCTAssertEqual(Set(Place.all.map(\.symbol)).count, 30)
    for place in Place.all { XCTAssertNotNil(UIImage(systemName: place.symbol), place.symbol) }
  }
}
