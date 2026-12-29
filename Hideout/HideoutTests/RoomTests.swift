import XCTest
@testable import Hideout

final class RoomTests: XCTestCase {
  private let now = Date(timeIntervalSince1970: 1_000_000)

  private func started(me: String, spy: String = "Cy") -> Room {
    var room = Room(code: "db9b41", me: me)
    room.apply("player_joined", ["room": "db9b41", "players": ["Ana", "Ben", "Cy"]], now: now)
    var data: [String: Any] = [
      "room": "db9b41", "round_id": 1, "starter": "Ana", "is_spy": me == spy,
      "time_limit_minutes": 6, "locations": ["Farm", "Zoo"],
      "table": ["asker": "Ana", "turn": 0, "running": true, "left": 360.0] as [String: Any],
    ]
    if me != spy { data["location"] = "Farm"; data["role"] = "Farmer" }
    room.apply("game_started", data, now: now)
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
    let agent = started(me: "Ana")
    XCTAssertEqual(agent.location, "Farm")
    XCTAssertEqual(agent.role, "Farmer")
    XCTAssertTrue(agent.myTurn)
    let spy = started(me: "Cy")
    XCTAssertTrue(spy.isSpy)
    XCTAssertNil(spy.location)
    XCTAssertNil(spy.role)
    XCTAssertEqual(spy.endsAt, now.addingTimeInterval(360))
    XCTAssertTrue(spy.canAccuse)
    XCTAssertTrue(spy.canGuess)
  }

  func testVotes() {
    var room = started(me: "Ben")
    room.apply("table", ["room": "db9b41", "round_id": 1, "asker": "Ana", "used": ["Ana"], "running": false, "left": 100.0,
                         "accusation": ["id": 1, "by": "Ana", "suspect": "Cy", "voted": ["Ana"]] as [String: Any]], now: now)
    XCTAssertEqual(room.voters, ["Ana", "Ben"])
    XCTAssertTrue(room.mayVote)
    XCTAssertFalse(room.canAccuse)
    XCTAssertEqual(room.secondsLeft(now: now.addingTimeInterval(50)), 100, "the clock is stopped")

    var caught = room
    caught.apply("vote_results", ["room": "db9b41", "voted_spy": "Cy", "accuser": "Ana", "spy": "Cy", "location": "Farm",
                                  "earned": ["Ana": 2, "Ben": 1], "scores": ["Ana": 2, "Ben": 1, "Cy": 0]])
    XCTAssertEqual(caught.outcome, .spyCaught)
    XCTAssertEqual(caught.outcome?.spyWins, false)
    XCTAssertEqual(caught.accuser, "Ana")
    XCTAssertEqual(caught.leaders, ["Ana"])
    XCTAssertNil(caught.accusation)

    var wrong = room
    wrong.apply("vote_results", ["room": "db9b41", "voted_spy": "Ben", "spy": "Cy"])
    XCTAssertEqual(wrong.outcome, .wrongPerson("Ben"))
    XCTAssertEqual(wrong.outcome?.spyWins, true)
  }

  func testSpyGuess() {
    var room = started(me: "Cy")
    room.apply("spy_guess_result", ["room": "db9b41", "guess": "Zoo", "success": false, "location": "Farm", "spy": "Cy"])
    XCTAssertEqual(room.outcome, .spyMissed("Zoo"))
    XCTAssertEqual(room.location, "Farm")
    room.apply("game_ended", ["room": "db9b41", "reason": "done"])
    XCTAssertEqual(room.outcome, .spyMissed("Zoo"), "a finished round keeps its result")
  }

  func testALostConnectionIsNotLeaving() {
    var room = started(me: "Ana")
    room.apply("player_left", ["room": "db9b41", "user": "Cy"])
    XCTAssertEqual(room.stage, .playing)
    XCTAssertEqual(room.suspects, ["Ben", "Cy"])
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
    let base: [String: Any] = ["room": "db9b41", "round_id": 1, "status": "ended", "players": ["Ana", "Ben", "Cy"]]
    var known = started(me: "Ana")
    known.apply("state_sync", base.merging(["result": ["event": "game_ended", "data": ["reason": "time", "spy": "Cy", "location": "Farm"]]]) { $1 }, now: now)
    XCTAssertEqual(known.outcome, .timeUp)
    var unknown = started(me: "Ana")
    unknown.apply("state_sync", base, now: now)
    XCTAssertEqual(unknown.outcome, .missed)
  }

  func testNextRoundStartsClean() {
    var room = started(me: "Ana")
    room.apply("vote_results", ["room": "db9b41", "voted_spy": "Cy", "spy": "Cy", "accuser": "Ana"])
    room.apply("game_started", ["room": "db9b41", "round_id": 2, "is_spy": true, "starter": "Cy"], now: now)
    XCTAssertEqual(room.stage, .playing)
    XCTAssertTrue(room.isSpy)
    XCTAssertNil(room.location)
    XCTAssertNil(room.role)
    XCTAssertNil(room.accuser)
    XCTAssertNil(room.outcome)
    XCTAssertEqual(room.asker, "Cy")
  }

  func testOtherRoomsAndRoundsAreIgnored() {
    var room = started(me: "Ana")
    room.apply("vote_results", ["room": "other", "voted_spy": "Cy"])
    room.apply("table", ["room": "db9b41", "round_id": 9, "asker": "Ben"])
    XCTAssertEqual(room.stage, .playing)
    XCTAssertEqual(room.asker, "Ana")
  }

  func testScoring() {
    let players = ["Ana", "Ben", "Cy"]
    XCTAssertEqual(Scoring.points(.spyCaught, players: players, spy: "Cy", accuser: "Ana"), ["Ana": 2, "Ben": 1])
    XCTAssertEqual(Scoring.points(.spyMissed("Zoo"), players: players, spy: "Cy", accuser: nil), ["Ana": 1, "Ben": 1])
    XCTAssertEqual(Scoring.points(.timeUp, players: players, spy: "Cy", accuser: nil), ["Cy": 2])
    XCTAssertEqual(Scoring.points(.wrongPerson("Ben"), players: players, spy: "Cy", accuser: "Ana"), ["Cy": 4])
    XCTAssertEqual(Scoring.points(.spyGuessed("Farm"), players: players, spy: "Cy", accuser: nil), ["Cy": 4])
    XCTAssertEqual(Scoring.points(.spyLeft, players: players, spy: "Cy", accuser: nil), [:])
    XCTAssertEqual(Scoring.leaders(["Ana": 3, "Ben": 3, "Cy": 1]), ["Ana", "Ben"])
  }

  func testCodesTypedInCapitalsStillWork() {
    XCTAssertEqual(RoomCode.clean(" D9E 610 "), "d9e610")
    XCTAssertEqual(RoomCode.clean("d9e6101234"), "d9e610")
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

  func testPlacesAreFamilyFriendlyAndHaveRoles() {
    let names = Set(Place.all.map(\.name))
    XCTAssertEqual(names.count, 30)
    XCTAssertFalse(names.contains("Casino"))
    XCTAssertFalse(names.contains("Nightclub"))
    XCTAssertFalse(names.contains("Corporate Party"))
    XCTAssertEqual(Set(Conversation.traits.keys), names)
    for place in Place.all {
      XCTAssertGreaterThanOrEqual(Set(place.roles).count, Room.maximumPlayers - 1, place.name)
      XCTAssertTrue(place.roles.allSatisfy { !$0.isEmpty })
    }
  }

  func testEveryPracticeAnswerFitsSeveralPlaces() {
    for question in Conversation.questions {
      XCTAssertFalse(question.text.isEmpty)
      XCTAssertGreaterThanOrEqual(question.answers.count, 3)
      for answer in question.answers {
        XCTAssertFalse(answer.text.trimmingCharacters(in: .whitespaces).isEmpty)
        XCTAssertGreaterThanOrEqual(Conversation.places(fitting: answer).count, 3, answer.text)
      }
      for place in Place.all {
        let good = Conversation.goodAnswers(to: question, at: place.name)
        XCTAssertFalse(good.isEmpty, "\(place.name) has no answer to \(question.text)")
        XCTAssertLessThan(good.count, question.answers.count, "\(place.name) fits every answer")
      }
    }
  }

  func testEvidenceNarrowsPlacesAndFindsMisfits() {
    var evidence = Evidence()
    for question in Conversation.questions {
      evidence.add("Ana", Conversation.goodAnswers(to: question, at: "Zoo")[0])
    }
    XCTAssertTrue(evidence.likelyPlaces().contains("Zoo"))
    XCTAssertLessThan(evidence.likelyPlaces().count, 4)
    let question = Conversation.questions[0]
    let wrong = question.answers.first { !Conversation.fits("Zoo").contains($0.trait) }!
    evidence.add("Cy", wrong)
    XCTAssertEqual(evidence.suspicion(of: ["Ana", "Cy"], at: "Zoo"), ["Ana": 0, "Cy": 1])
  }

  func testEveryPlaceHasItsOwnPicture() {
    XCTAssertEqual(Place.all.count, 30)
    XCTAssertEqual(Set(Place.all.map(\.symbol)).count, 30)
    for place in Place.all { XCTAssertNotNil(UIImage(systemName: place.symbol), place.symbol) }
  }
}
