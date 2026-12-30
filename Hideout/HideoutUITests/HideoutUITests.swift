import XCTest

/// Walks the screens a player actually uses, on staged games.
final class HideoutUITests: XCTestCase {
  override func setUp() {
    continueAfterFailure = false
  }

  func testLobbyStartsAtEightMinutesAndTheHostCanChangeIt() {
    let app = launch("lobby")
    XCTAssertTrue(roundLength(app, minutes: 8).waitForExistence(timeout: 4))
    app.buttons["More time"].tap()
    XCTAssertTrue(roundLength(app, minutes: 9).waitForExistence(timeout: 2))
    app.buttons["Less time"].tap()
    XCTAssertTrue(roundLength(app, minutes: 8).waitForExistence(timeout: 2))
    let stepper = app.steppers["rounds"]
    if !stepper.isHittable { app.swipeUp() }
    XCTAssertTrue(stepper.exists)
    XCTAssertTrue(app.switches["Give everyone a role"].exists)
    XCTAssertTrue(app.buttons["Start"].exists)
    let places = app.buttons["See all places"]
    if !places.isHittable { app.swipeDown() }
    places.tap()
    XCTAssertTrue(app.staticTexts["Aquarium"].waitForExistence(timeout: 3))
  }

  func testAgentSeesAPlaceAndRole() {
    let app = launch("agent")
    let card = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Amusement Park, '")).firstMatch
    XCTAssertTrue(card.waitForExistence(timeout: 4))
    XCTAssertFalse(app.buttons["Step forward and guess"].exists)
  }

  func testSpyStepsForwardAndSeesEveryPlaceWithoutScrolling() {
    let app = launch("spy")
    let reveal = app.buttons["Step forward and guess"]
    XCTAssertTrue(reveal.waitForExistence(timeout: 4))
    reveal.tap()
    let confirm = app.buttons["Reveal and guess"]
    XCTAssertTrue(confirm.waitForExistence(timeout: 2))
    confirm.tap()
    for place in ["Lodge", "Clinic", "Ice Rink", "Aquarium", "Farm", "Zoo"] {
      let button = app.buttons[place]
      XCTAssertTrue(button.waitForExistence(timeout: 2), place)
      XCTAssertTrue(button.isHittable, "\(place) should be on screen without scrolling")
    }
    app.buttons["Ice Rink"].tap()
    let guess = app.buttons["Guess Ice Rink"]
    if !guess.waitForExistence(timeout: 2) {
      app.buttons["Ice Rink"].tap()
    }
    XCTAssertTrue(guess.waitForExistence(timeout: 2))
    guess.tap()
    XCTAssertTrue(app.buttons["Next round"].waitForExistence(timeout: 4))
  }

  func testARoundOfQuestionsAndAnAccusation() {
    let app = launch("play")
    let theo = app.buttons["Theo"]
    XCTAssertTrue(theo.waitForExistence(timeout: 4))
    XCTAssertTrue(app.staticTexts["Your turn to ask"].exists)
    theo.tap()
    XCTAssertTrue(app.staticTexts["You are asking"].waitForExistence(timeout: 2))
    XCTAssertFalse(app.staticTexts["You is asking"].exists)
    let question = app.buttons["Is it indoors?"]
    XCTAssertTrue(question.waitForExistence(timeout: 4))
    question.tap()
    let asked = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Answer yes or no'")).firstMatch
    let answered = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'answered Yes'")).firstMatch
    XCTAssertTrue(asked.waitForExistence(timeout: 6) || answered.exists)
    if app.buttons["Yes"].exists { app.buttons["Yes"].tap() }
    XCTAssertTrue(answered.waitForExistence(timeout: 4))
    XCTAssertFalse(app.buttons["Rosa"].isEnabled, "you can't ask straight back")

    app.buttons["Accuse someone"].tap()
    app.buttons["Kai"].tap()
    app.buttons["Accuse Kai"].tap()
    XCTAssertTrue(app.buttons["Next round"].waitForExistence(timeout: 5))
    XCTAssertTrue(app.staticTexts["You win!"].exists)
    XCTAssertTrue(app.descendants(matching: .any)["Maya: 2 points"].exists)
  }

  func testVotingOnSomeoneElsesAccusation() {
    let app = launch("vote")
    let no = app.buttons["No"]
    XCTAssertTrue(no.waitForExistence(timeout: 4))
    XCTAssertTrue(app.buttons["Yes"].exists)
    no.tap()
    XCTAssertTrue(no.waitForNonExistence(timeout: 3))
    XCTAssertTrue(app.descendants(matching: .any)["2 of 4 votes in"].waitForExistence(timeout: 2))
  }

  func testTimeUpMovesToFinalAccusations() {
    let app = launch("finale")
    XCTAssertTrue(app.staticTexts["Time's up. Who's the spy?"].waitForExistence(timeout: 6))
    app.buttons["Pass"].tap()
    XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Theo is choosing'")).firstMatch.waitForExistence(timeout: 3))
  }

  func testResultsLetTheSameGroupPlayAgain() {
    let app = launch("result")
    XCTAssertTrue(app.buttons["Next round"].waitForExistence(timeout: 5))
    XCTAssertTrue(app.staticTexts["Round 1 of 5"].exists)
    XCTAssertTrue(roundLength(app, minutes: 8).exists)
    app.buttons["More time"].tap()
    XCTAssertTrue(roundLength(app, minutes: 9).waitForExistence(timeout: 2))
    app.buttons["Next round"].tap()
    XCTAssertTrue(app.buttons["Your secret card. Tap to look."].waitForExistence(timeout: 4))
  }

  func testFinalResultStartsANewGame() {
    let app = launch("final")
    XCTAssertTrue(app.staticTexts["You won the game!"].waitForExistence(timeout: 5))
    app.buttons["New game"].tap()
    XCTAssertTrue(app.descendants(matching: .any)["Round 1 of 1"].waitForExistence(timeout: 4))
  }

  func testPracticeConversation() {
    let app = launch("practice")
    let ask = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Ask '")).firstMatch
    let prompt = app.staticTexts.matching(NSPredicate(format: "label CONTAINS ' asks: '")).firstMatch
    let deadline = Date().addingTimeInterval(40)
    var talked = false
    while Date() < deadline, !talked {
      if prompt.exists {
        app.buttons["Yes"].tap()
        if ask.waitForExistence(timeout: 3) {
          ask.tap()
          let question = app.buttons.matching(NSPredicate(format: "label ENDSWITH '?'")).firstMatch
          if question.waitForExistence(timeout: 3) { question.tap(); talked = true }
        }
      }
      usleep(300_000)
    }
    XCTAssertTrue(talked)
    let mine = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'You to '")).firstMatch
    XCTAssertTrue(mine.waitForExistence(timeout: 3))
  }

  func testRulesAndMenu() {
    let app = launch("menu")
    XCTAssertTrue(app.buttons["How to play"].waitForExistence(timeout: 4))
    app.buttons["How to play"].tap()
    XCTAssertTrue(app.staticTexts["Take turns asking"].waitForExistence(timeout: 3))
  }

  func testHostLeaveAsksBeforeEndingTheGame() {
    let app = launch("lobby")
    XCTAssertTrue(app.buttons["Leave game"].waitForExistence(timeout: 4))
    app.buttons["Leave game"].tap()
    XCTAssertTrue(app.buttons["End game"].waitForExistence(timeout: 2))
    app.buttons["End game"].tap()
    XCTAssertTrue(app.buttons["New game"].waitForExistence(timeout: 3))
  }

  private func roundLength(_ app: XCUIApplication, minutes: Int) -> XCUIElement {
    app.descendants(matching: .any)["Round length \(minutes) minutes"]
  }

  private func launch(_ scene: String) -> XCUIApplication {
    let app = XCUIApplication()
    app.launchArguments = ["-hideoutDemo", scene]
    app.launch()
    return app
  }
}
