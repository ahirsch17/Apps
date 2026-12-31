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
        XCTAssertTrue(app.staticTexts["Player 2 is out of the game."].waitForExistence(timeout: 4))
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

    func testCaptureCurrentScreens() {
        XCTAssertTrue(app.staticTexts["Morvane"].waitForExistence(timeout: 4))
        shot("home")
        app.buttons["New game"].tap()
        XCTAssertTrue(app.buttons["Light the lantern"].waitForExistence(timeout: 4))
        shot("setup")
        app.buttons["Light the lantern"].tap()

        var sawHunter = false
        var sawSeer = false
        for index in 1...5 {
            let hold = app.buttons["I'm Player \(index)"]
            XCTAssertTrue(hold.waitForExistence(timeout: 4))
            hold.tap()
            if app.staticTexts["Player \(index), Hunter"].waitForExistence(timeout: 2) {
                if !sawHunter { shot("hunter"); sawHunter = true }
                app.buttons["Player 2"].tap()
            } else if app.staticTexts["Player \(index), Seer"].exists {
                app.buttons["Player 1"].tap()
                XCTAssertTrue(app.buttons["Hide and pass"].waitForExistence(timeout: 3))
                if !sawSeer { shot("seer"); sawSeer = true }
                app.buttons["Hide and pass"].tap()
            } else if app.staticTexts["Player \(index), Guardian"].exists {
                app.buttons["Player 3"].tap()
            } else if app.buttons["Hide and pass"].exists {
                app.buttons["Hide and pass"].tap()
            } else {
                XCTFail("Player \(index) had no night action")
            }
        }
        XCTAssertTrue(app.buttons["Talk, then vote"].waitForExistence(timeout: 4))
        shot("morning")
        app.buttons["Talk, then vote"].tap()
        var sawVote = false
        for index in [1, 3, 4, 5] {
            let voter = app.buttons["I'm Player \(index)"]
            XCTAssertTrue(voter.waitForExistence(timeout: 3))
            voter.tap()
            XCTAssertTrue(app.staticTexts["Who should go home?"].waitForExistence(timeout: 3))
            if !sawVote { shot("vote"); sawVote = true }
            let target = index == 1 ? "Player 3" : "Player 1"
            app.buttons[target].tap()
        }
        app.buttons["Count the votes"].tap()
        XCTAssertTrue(app.staticTexts["The village wins"].waitForExistence(timeout: 4))
        shot("result")
        XCTAssertTrue(sawHunter && sawSeer && sawVote)
    }

    func testLeavingDuringASecretDoesNotShowItOnContinue() {
        app.buttons["New game"].tap()
        app.buttons["Light the lantern"].tap()
        XCTAssertTrue(app.buttons["I'm Player 1"].waitForExistence(timeout: 4))
        app.buttons["I'm Player 1"].tap()
        XCTAssertTrue(app.staticTexts["Player 1, Hunter"].waitForExistence(timeout: 3))
        app.buttons["Leave"].tap()
        XCTAssertTrue(app.buttons["Continue"].waitForExistence(timeout: 3))
        app.buttons["Continue"].tap()
        XCTAssertFalse(app.staticTexts["Player 1, Hunter"].waitForExistence(timeout: 1), "Continue should not reopen a secret the last player left on screen")
        XCTAssertTrue(app.buttons["I'm Player 1"].waitForExistence(timeout: 3))
    }

    func testTwoHuntersCanChangeTheNightPick() {
        app.terminate()
        app.launchArguments = ["-freshStart", "-players", "7", "-stacked"]
        app.launch()
        if app.buttons["I agree"].waitForExistence(timeout: 3) { app.buttons["I agree"].tap() }
        app.buttons["New game"].tap()
        app.buttons["Light the lantern"].tap()
        app.buttons["I'm Player 1"].tap()
        XCTAssertTrue(app.staticTexts["Player 1, Hunter"].waitForExistence(timeout: 3))
        app.buttons["Player 3"].tap()
        app.buttons["I'm Player 2"].tap()
        XCTAssertTrue(app.staticTexts["The other Hunter picked Player 3. You may change it, then hide the screen."].waitForExistence(timeout: 3))
        app.buttons["Player 4"].tap()
        for index in 3...7 {
            app.buttons["I'm Player \(index)"].tap()
            if app.staticTexts["Player \(index), Seer"].waitForExistence(timeout: 2) {
                app.buttons["Player 1"].tap()
                app.buttons["Hide and pass"].tap()
            } else if app.staticTexts["Player \(index), Guardian"].exists {
                app.buttons["Player 5"].tap()
            } else {
                app.buttons["Hide and pass"].tap()
            }
        }
        XCTAssertTrue(app.staticTexts["Player 4 is out of the game."].waitForExistence(timeout: 4))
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

    private func shot(_ name: String) {
        let image = XCUIScreen.main.screenshot()
        let url = URL(fileURLWithPath: "/tmp/morvane-screen/\(name).png")
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? image.pngRepresentation.write(to: url)
    }
}
