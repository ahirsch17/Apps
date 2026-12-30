import XCTest

final class StokeUITests: XCTestCase {
    func testDemoHomeAndOnboardingAreReachable() {
        let home = XCUIApplication()
        home.launchArguments = ["-stokeDemo", "-demoFounder", "fisher", "-demoWeeks", "12", "-demoThisWeek", "40", "-demoScreen", "home"]
        home.launch()
        XCTAssertTrue(home.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Week '")).firstMatch.waitForExistence(timeout: 12))
        if home.buttons["Close harbor"].waitForExistence(timeout: 4) {
            home.buttons["Close harbor"].tap()
        }
        XCTAssertFalse(home.buttons["Close harbor"].waitForExistence(timeout: 1))
        let workout = home.buttons["Start workout"].waitForExistence(timeout: 4) || home.buttons["Connect a band"].exists
        XCTAssertTrue(workout)
        XCTAssertTrue(home.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Dec '")).firstMatch.exists)
        let image = XCUIScreen.main.screenshot()
        try? image.pngRepresentation.write(to: URL(fileURLWithPath: "/tmp/stoke-home-ui.png"))

        let fresh = XCUIApplication()
        fresh.launchArguments = ["-stokeDemo", "-demoOnboarding"]
        fresh.launch()
        XCTAssertTrue(fresh.buttons["Get started"].waitForExistence(timeout: 12) || fresh.buttons["Skip"].waitForExistence(timeout: 2))
    }
}
