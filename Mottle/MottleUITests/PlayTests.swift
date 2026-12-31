import XCTest

final class PlayTests: XCTestCase {
    func testHomeShowsTheName() {
        let app = XCUIApplication()
        app.launchArguments = ["-freshStart", "-previewHome"]
        app.launch()
        XCTAssertTrue(app.staticTexts["Mottle"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.buttons["Begin"].exists)
    }

    func testTheStoredPathFinishesTheFirstPicture() {
        let app = XCUIApplication()
        app.launchArguments = ["-freshStart", "-autoplay"]
        app.launch()
        XCTAssertTrue(app.staticTexts["The picture is finished."].waitForExistence(timeout: 6))
    }
}
