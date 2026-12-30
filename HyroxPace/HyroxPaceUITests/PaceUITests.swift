import XCTest

final class PaceUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() {
        continueAfterFailure = false
        app.launchEnvironment = ["HYROX_NEW": "1"]
        app.launch()
    }

    func testSetupBuildsAPlanAndOpensTheEditors() {
        XCTAssertTrue(app.staticTexts["Which race?"].waitForExistence(timeout: 6))
        shot("race")
        XCTAssertTrue(app.buttons["Terms & Privacy"].exists)
        app.buttons["Next"].tap()
        XCTAssertTrue(app.staticTexts["Who's racing?"].waitForExistence(timeout: 4))
        shot("people")
        app.buttons["Next"].tap()
        XCTAssertTrue(app.buttons["Build my plan"].waitForExistence(timeout: 4))
        shot("goal")
        app.buttons["Build my plan"].tap()
        XCTAssertTrue(app.buttons["Put it on your Watch"].waitForExistence(timeout: 6))
        shot("plan")
        XCTAssertTrue(app.buttons["Terms & Privacy"].exists)
        app.buttons["Terms & Privacy"].tap()
        XCTAssertTrue(app.buttons["Done"].waitForExistence(timeout: 4))
        app.buttons["Done"].tap()
        XCTAssertTrue(app.buttons["Put it on your Watch"].waitForExistence(timeout: 4))
    }

    func testExamplePlanShowsTheRaceAndAStationEditor() {
        app.terminate()
        app.launchEnvironment = ["HYROX_EXAMPLE": "1"]
        app.launch()
        XCTAssertTrue(app.buttons["Put it on your Watch"].waitForExistence(timeout: 6))
        XCTAssertTrue(app.staticTexts["Paceplan"].waitForExistence(timeout: 3))
        shot("plan")
        app.buttons.matching(NSPredicate(format: "label CONTAINS 'Row'")).firstMatch.tap()
        XCTAssertTrue(app.buttons["Done"].waitForExistence(timeout: 4))
        shot("row")
        app.buttons["Done"].tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Run 1'")).firstMatch.tap()
        XCTAssertTrue(app.buttons["Done"].waitForExistence(timeout: 4))
        shot("runs")
    }

    private func shot(_ name: String) {
        let image = XCUIScreen.main.screenshot()
        let url = URL(fileURLWithPath: "/tmp/paceplan-screen/\(name).png")
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? image.pngRepresentation.write(to: url)
    }
}
