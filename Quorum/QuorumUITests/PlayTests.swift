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
