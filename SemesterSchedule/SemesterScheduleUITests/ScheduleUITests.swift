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

    func testSampleScheduleShowsTheWeekAndCalendarActions() {
        let app = XCUIApplication()
        app.launchArguments = ["-SampleSchedule"]
        app.launch()
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Biology'")).firstMatch.waitForExistence(timeout: 8))
        XCTAssertTrue(app.buttons["Paste again"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.buttons["Add to iPhone Calendar"].exists || app.buttons["iPhone"].exists)
        XCTAssertTrue(app.buttons["Share file"].exists || app.buttons["Both"].exists)
    }

    func testTypedSampleOpensTheWeek() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.buttons["Type or paste text"].waitForExistence(timeout: 6))
        app.buttons["Type or paste text"].tap()
        XCTAssertTrue(app.buttons["Use a sample"].waitForExistence(timeout: 4))
        app.buttons["Use a sample"].tap()
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Biology'")).firstMatch.waitForExistence(timeout: 8))
        XCTAssertTrue(app.buttons["Paste again"].exists)
    }
}
