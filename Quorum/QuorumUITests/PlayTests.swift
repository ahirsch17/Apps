import XCTest

final class PlayTests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() {
        continueAfterFailure = false
        app.launchArguments = ["-freshStart", "-players", "5", "-stack", "warden"]
        app.launch()
        XCTAssertTrue(app.buttons["I agree"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["New game"].exists)
        app.buttons["I agree"].tap()
    }

    func testWardensCanWinAFullGameOnOnePhone() {
        XCTAssertTrue(app.buttons["New game"].waitForExistence(timeout: 5))
        app.buttons["New game"].tap()
        app.buttons["Deal the seats"].tap()

        var roles: [String] = []
        for index in 1...5 {
            let hold = app.buttons["I'm Player \(index)"]
            XCTAssertTrue(hold.waitForExistence(timeout: 4))
            hold.tap()
            let seat = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "Player \(index), ")).firstMatch
            XCTAssertTrue(seat.waitForExistence(timeout: 3), "Player \(index) should see only their own seat")
            roles.append(seat.label)
            XCTAssertFalse(app.staticTexts["Player \(index == 5 ? 1 : index + 1), Warden"].exists)
            app.buttons["Hide and pass"].tap()
        }
        XCTAssertEqual(roles.filter { $0.contains("Warden") }.count, 3)
        XCTAssertEqual(roles.filter { $0.contains("Mask") }.count, 1)

        for _ in 0..<8 {
            if app.staticTexts["The Wardens win"].waitForExistence(timeout: 1) { break }
            XCTAssertTrue(app.buttons["President, take the phone"].waitForExistence(timeout: 4))
            app.buttons["President, take the phone"].tap()
            let clerk = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Player'")).firstMatch
            XCTAssertTrue(clerk.waitForExistence(timeout: 3))
            clerk.tap()
            for index in 1...5 {
                let voter = app.buttons["I'm Player \(index)"]
                XCTAssertTrue(voter.waitForExistence(timeout: 3))
                voter.tap()
                app.buttons["Yes"].tap()
            }
            app.buttons["Continue"].tap()
            let president = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'I\\'m Player'")).firstMatch
            XCTAssertTrue(president.waitForExistence(timeout: 3))
            president.tap()
            if app.buttons["Closed"].exists { app.buttons["Closed"].firstMatch.tap() }
            else { app.buttons["Open"].firstMatch.tap() }
            let handoff = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'I\\'m Player'")).firstMatch
            XCTAssertTrue(handoff.waitForExistence(timeout: 3))
            handoff.tap()
            XCTAssertTrue(app.buttons["Open"].firstMatch.waitForExistence(timeout: 3))
            app.buttons["Open"].firstMatch.tap()
        }

        XCTAssertTrue(app.staticTexts["The Wardens win"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Mask'")).firstMatch.exists)
    }

    func testCaptureCurrentScreens() {
        XCTAssertTrue(app.staticTexts["Quenby"].waitForExistence(timeout: 4))
        XCTAssertFalse(app.buttons["Continue"].exists, "A fresh start should not offer to continue a cleared game")
        shot("home")
        app.buttons["New game"].tap()
        XCTAssertTrue(app.buttons["Deal the seats"].waitForExistence(timeout: 4))
        shot("setup")
        app.buttons["Deal the seats"].tap()

        for index in 1...5 {
            let hold = app.buttons["I'm Player \(index)"]
            XCTAssertTrue(hold.waitForExistence(timeout: 4))
            hold.tap()
            XCTAssertTrue(app.buttons["Hide and pass"].waitForExistence(timeout: 3))
            if index == 1 { shot("seat") }
            app.buttons["Hide and pass"].tap()
        }

        var sawVote = false
        var sawCards = false
        for _ in 0..<8 {
            if app.staticTexts["The Wardens win"].waitForExistence(timeout: 1) { break }
            XCTAssertTrue(app.buttons["President, take the phone"].waitForExistence(timeout: 4))
            app.buttons["President, take the phone"].tap()
            let clerk = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Player'")).firstMatch
            XCTAssertTrue(clerk.waitForExistence(timeout: 3))
            clerk.tap()
            for index in 1...5 {
                let voter = app.buttons["I'm Player \(index)"]
                XCTAssertTrue(voter.waitForExistence(timeout: 3))
                voter.tap()
                app.buttons["Yes"].tap()
            }
            if !sawVote {
                XCTAssertTrue(app.buttons["Continue"].waitForExistence(timeout: 3))
                shot("vote")
                sawVote = true
            }
            app.buttons["Continue"].tap()
            let president = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'I\\'m Player'")).firstMatch
            XCTAssertTrue(president.waitForExistence(timeout: 3))
            president.tap()
            if !sawCards {
                XCTAssertTrue(app.buttons["Closed"].firstMatch.waitForExistence(timeout: 3) || app.buttons["Open"].firstMatch.exists)
                shot("cards")
                sawCards = true
            }
            if app.buttons["Closed"].exists { app.buttons["Closed"].firstMatch.tap() }
            else { app.buttons["Open"].firstMatch.tap() }
            let handoff = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'I\\'m Player'")).firstMatch
            XCTAssertTrue(handoff.waitForExistence(timeout: 3))
            handoff.tap()
            XCTAssertTrue(app.buttons["Open"].firstMatch.waitForExistence(timeout: 3))
            app.buttons["Open"].firstMatch.tap()
        }

        XCTAssertTrue(app.staticTexts["The Wardens win"].waitForExistence(timeout: 4))
        shot("result")
        XCTAssertTrue(sawVote && sawCards)
    }

    private func shot(_ name: String) {
        let image = XCUIScreen.main.screenshot()
        let url = URL(fileURLWithPath: "/tmp/quenby-screen/\(name).png")
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? image.pngRepresentation.write(to: url)
    }

    func testLeavingDuringASeatDoesNotShowItOnContinue() {
        app.buttons["New game"].tap()
        app.buttons["Deal the seats"].tap()
        app.buttons["I'm Player 1"].tap()
        XCTAssertTrue(app.staticTexts["Player 1, Mask"].waitForExistence(timeout: 3))
        app.buttons["Leave"].tap()
        XCTAssertTrue(app.buttons["Continue"].waitForExistence(timeout: 3))
        app.buttons["Continue"].tap()
        XCTAssertFalse(app.staticTexts["Player 1, Mask"].waitForExistence(timeout: 1), "Continue should not reopen a seat the last player left on screen")
        XCTAssertTrue(app.buttons["I'm Player 1"].waitForExistence(timeout: 3))
    }

    func testAFailedVotePlaysNoCard() {
        app.buttons["New game"].tap()
        app.buttons["Deal the seats"].tap()
        for index in 1...5 {
            app.buttons["I'm Player \(index)"].tap()
            app.buttons["Hide and pass"].tap()
        }
        app.buttons["President, take the phone"].tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Player'")).firstMatch.tap()
        for index in 1...5 {
            app.buttons["I'm Player \(index)"].tap()
            app.buttons["No"].tap()
        }
        XCTAssertTrue(app.staticTexts["The vote fails."].waitForExistence(timeout: 3))
        app.buttons["Continue"].tap()
        XCTAssertTrue(app.staticTexts["Failed votes 1 of 3"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.descendants(matching: .any)["Open 0 of 5"].exists)
        XCTAssertTrue(app.buttons["President, take the phone"].exists)
    }

    func testFreshHomeDoesNotOfferContinue() {
        XCTAssertTrue(app.staticTexts["Quenby"].waitForExistence(timeout: 4))
        shot("fresh-home")
        XCTAssertFalse(app.buttons["Continue"].exists, "A fresh start should not offer to continue a cleared game")
    }

    func testHowToPlayAndPrivacyAreReachable() {
        app.buttons["How to play"].tap()
        XCTAssertTrue(app.staticTexts["How to play"].waitForExistence(timeout: 3))
        app.buttons["Done"].tap()
        app.buttons["About & Privacy"].tap()
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'does not collect'")).firstMatch.waitForExistence(timeout: 3))
        app.buttons["Terms of Use"].tap()
        XCTAssertTrue(app.staticTexts["Limit of liability"].waitForExistence(timeout: 3))
    }
}
