import XCTest

final class PlayTests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() {
        continueAfterFailure = false
        app.launchArguments = ["-freshStart", "-players", "5", "-stacked"]
        app.launch()
        XCTAssertTrue(app.buttons["I agree"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["New game"].exists)
        app.buttons["I agree"].tap()
    }

    func testVillageCanVoteOutTheHunter() {
        app.buttons["New game"].tap()
        XCTAssertTrue(app.buttons["Light the lantern"].waitForExistence(timeout: 4))
        app.buttons["Light the lantern"].tap()

        // Stacked roles: Player 1 Hunter, Player 4 Seer, Player 5 Guardian.
        night(hunt: "Player 2", see: "Player 1", protect: "Player 3")
        XCTAssertTrue(app.staticTexts["Player 2 did not see the morning."].waitForExistence(timeout: 4))
        app.buttons["Talk, then vote"].tap()
        for index in [1, 3, 4, 5] {
            let voter = app.buttons["I'm Player \(index)"]
            XCTAssertTrue(voter.waitForExistence(timeout: 3))
            voter.tap()
            let target = index == 1 ? "Player 3" : "Player 1"
            app.buttons[target].tap()
        }
        app.buttons["Count the votes"].tap()
        XCTAssertTrue(app.staticTexts["The village wins"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts["Player 1: Hunter"].exists)
    }

    func testASecretRoleIsHiddenUntilThatPlayerTakesThePhone() {
        app.buttons["New game"].tap()
        app.buttons["Light the lantern"].tap()
        XCTAssertTrue(app.buttons["I'm Player 1"].waitForExistence(timeout: 4))
        XCTAssertFalse(app.staticTexts["Player 1, Hunter"].exists)
        app.buttons["I'm Player 1"].tap()
        XCTAssertTrue(app.staticTexts["Player 1, Hunter"].waitForExistence(timeout: 3))
    }

    private func night(hunt: String, see: String, protect: String) {
        for index in 1...5 {
            let hold = app.buttons["I'm Player \(index)"]
            XCTAssertTrue(hold.waitForExistence(timeout: 4))
            hold.tap()
            if app.staticTexts["Player \(index), Hunter"].waitForExistence(timeout: 2) {
                app.buttons[hunt].tap()
            } else if app.staticTexts["Player \(index), Seer"].exists {
                app.buttons[see].tap()
                app.buttons["Hide and pass"].tap()
            } else if app.staticTexts["Player \(index), Guardian"].exists {
                app.buttons[protect].tap()
            } else if app.buttons["Hide and pass"].exists {
                app.buttons["Hide and pass"].tap()
            } else {
                XCTFail("Player \(index) had no night action")
            }
        }
    }
}
