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
    XCTAssertTrue(app.buttons["Start"].exists)
  }

  func testSpySeesEveryPlaceWithoutScrolling() {
    let app = launch("spy")
    XCTAssertTrue(app.staticTexts["You're the spy"].waitForExistence(timeout: 4))
    for place in ["Hotel", "Beach", "Wedding Reception", "Aquarium", "Farm"] {
      let button = app.buttons[place]
      XCTAssertTrue(button.waitForExistence(timeout: 2), place)
      XCTAssertTrue(button.isHittable, "\(place) should be on screen without scrolling")
    }
    app.buttons["Wedding Reception"].tap()
    let guess = app.buttons["Guess Wedding Reception"]
    if !guess.waitForExistence(timeout: 2) {
      app.buttons["Wedding Reception"].tap()
    }
    XCTAssertTrue(guess.waitForExistence(timeout: 2))
  }

  func testResultsLetTheSameGroupPlayAgain() {
    let app = launch("result")
    XCTAssertTrue(app.buttons["Play again"].waitForExistence(timeout: 5))
    XCTAssertTrue(roundLength(app, minutes: 8).exists)
    app.buttons["More time"].tap()
    XCTAssertTrue(roundLength(app, minutes: 9).waitForExistence(timeout: 2))
    app.buttons["Play again"].tap()
    XCTAssertTrue(app.buttons["Tap to peek"].waitForExistence(timeout: 4) || app.staticTexts["Tap to peek"].waitForExistence(timeout: 1))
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
