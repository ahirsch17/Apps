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

        XCTAssertTrue(app.staticTexts["Hi, what's your name?"].waitForExistence(timeout: 15))
        XCTAssertFalse(app.buttons["Continue"].isEnabled)
        let name = app.textFields["Your first name"]
        name.tap()
        name.typeText("Maya\n")
        let age = app.textFields["Your age"]
        age.tap()
        age.typeText("24")
        let town = app.textFields["Where you're from"]
        town.tap()
        town.typeText("Denver\n")
        tap(app.buttons["Continue"])
        XCTAssertTrue(app.staticTexts["Choose your character"].waitForExistence(timeout: 10))
        tap(app.buttons["Feminine character 1"])
        tap(app.buttons["Continue"])

        XCTAssertTrue(app.staticTexts["What do you want to speak, Maya?"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons.containing(NSPredicate(format: "label CONTAINS 'Tagalog'")).firstMatch.exists)
        tap(app.buttons["Spanish"])
        tap(app.buttons["German"])
        tap(app.buttons["Continue with 2 languages"])

        XCTAssertTrue(app.staticTexts["How much Spanish do you know?"].waitForExistence(timeout: 10))
        tap(app.buttons["Continue"])
        XCTAssertTrue(app.staticTexts["How much German do you know?"].waitForExistence(timeout: 10))
        tap(app.buttons["Continue"])

        XCTAssertTrue(app.staticTexts["Hi, Maya"].waitForExistence(timeout: 15))
        let spanish = app.buttons["study-es"], german = app.buttons["study-de"]
        XCTAssertTrue(spanish.isSelected)
        tap(german)
        XCTAssertTrue(waitForSelection(german))
        tap(spanish)
        XCTAssertTrue(waitForSelection(spanish))

        let menu = app.buttons["Menu: journey, talk, you and settings"]
        tap(menu)
        tap(app.buttons.containing(NSPredicate(format: "label BEGINSWITH 'Settings'")).firstMatch)
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 10))
        let erase = app.buttons["Erase all my data"]
        let legal = app.buttons.containing(NSPredicate(format: "label BEGINSWITH 'Privacy, terms and licenses'")).firstMatch
        var sawLegal = legal.exists
        for _ in 0..<4 where !(erase.exists && erase.isHittable) {
            app.swipeUp()
            sawLegal = sawLegal || legal.exists
        }
        XCTAssertTrue(sawLegal)
        XCTAssertTrue(erase.waitForExistence(timeout: 5))
    }

    func testAgeGateStopsYoungLearners() {
        let app = XCUIApplication()
        app.launchArguments = ["-ParlaReset"]
        app.launch()
        let name = app.textFields["Your first name"]
        tap(name)
        name.typeText("Sam\n")
        let age = app.textFields["Your age"]
        age.tap()
        age.typeText("11")
        let town = app.textFields["Where you're from"]
        town.tap()
        town.typeText("Denver\n")
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'ages 13 and up'")).firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Continue"].isEnabled)
    }

    private func waitForSelection(_ element: XCUIElement) -> Bool {
        let selected = expectation(for: NSPredicate(format: "isSelected == true"), evaluatedWith: element)
        return XCTWaiter().wait(for: [selected], timeout: 10) == .completed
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
