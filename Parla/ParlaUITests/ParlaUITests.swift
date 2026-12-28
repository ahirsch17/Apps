import XCTest

final class ParlaUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    private func tap(_ element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(element.waitForExistence(timeout: 15), "\(element)", file: file, line: line)
        element.tap()
    }

    func testNewLearnerReachesHome() {
        let app = XCUIApplication()
        app.launchArguments = ["-ParlaReset"]
        app.launch()

        tap(app.buttons["Start talking"])
        XCTAssertFalse(app.buttons.containing(NSPredicate(format: "label CONTAINS 'Tagalog'")).firstMatch.exists)
        tap(app.buttons["Meet Sofía"])
        tap(app.buttons["I can't talk right now"])

        let name = app.textFields["Your first name"]
        XCTAssertTrue(name.waitForExistence(timeout: 10))
        name.tap()
        name.typeText("Maya\n")
        let age = app.textFields["Your age"]
        age.typeText("24")
        let town = app.textFields["Where you're from"]
        town.tap()
        town.typeText("Denver\n")

        tap(app.buttons["This is me"])
        tap(app.buttons["Next"])

        let menu = app.buttons["Menu: journey, talk, you and settings"]
        tap(menu)
        tap(app.buttons.containing(NSPredicate(format: "label BEGINSWITH 'Settings'")).firstMatch)
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 10))
        app.swipeUp()
        XCTAssertTrue(app.buttons["Erase all my data"].waitForExistence(timeout: 5))
    }

    func testTalkMenuWithoutKeyIsNotADeadEnd() {
        let app = XCUIApplication()
        app.launchArguments = ["-ParlaDemo"]
        app.launch()
        tap(app.buttons["Menu: journey, talk, you and settings"])
        tap(app.buttons.containing(NSPredicate(format: "label BEGINSWITH 'Talk freely'")).firstMatch)
        tap(app.buttons["Back to my lessons"])
        XCTAssertTrue(app.buttons["Menu: journey, talk, you and settings"].waitForExistence(timeout: 10))
    }
}
