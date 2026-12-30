import XCTest

final class ScheduleUITests: XCTestCase {
    func testHomeOffersPasteAndTheLegalPages() {
        let app = XCUIApplication()
        app.launch()
        let paste = app.buttons["Paste my schedule"]
        let again = app.buttons["Paste again"]
        XCTAssertTrue(paste.waitForExistence(timeout: 6) || again.waitForExistence(timeout: 1))
        XCTAssertTrue(app.buttons["Privacy"].exists)
        app.buttons["Privacy"].tap()
        XCTAssertTrue(app.navigationBars.firstMatch.waitForExistence(timeout: 4))
        let done = app.buttons["Done"]
        if done.waitForExistence(timeout: 2) { done.tap() }
        XCTAssertTrue(app.buttons["Terms"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.buttons["Support"].exists)
    }
}
