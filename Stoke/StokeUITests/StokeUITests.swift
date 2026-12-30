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

    func testCollectionAndHarborAreReachable() {
        let app = XCUIApplication()
        app.launchArguments = ["-stokeDemo", "-demoFounder", "fisher", "-demoWeeks", "12", "-demoThisWeek", "40", "-demoScreen", "collection"]
        app.launch()
        XCTAssertTrue(app.staticTexts["Collection"].waitForExistence(timeout: 12))
        XCTAssertTrue(app.staticTexts["Everything here came from working out."].exists)

        let harbor = XCUIApplication()
        harbor.launchArguments = ["-stokeDemo", "-demoFounder", "fisher", "-demoWeeks", "12", "-demoThisWeek", "40", "-demoScreen", "harbor"]
        harbor.launch()
        XCTAssertTrue(harbor.buttons["Close harbor"].waitForExistence(timeout: 12))
        harbor.buttons["Close harbor"].tap()
        XCTAssertTrue(harbor.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Week '")).firstMatch.waitForExistence(timeout: 8))
    }

    func testLiveDemoShowsTheWorkout() {
        let app = XCUIApplication()
        app.launchArguments = ["-stokeDemo", "-demoFounder", "fisher", "-demoWeeks", "12", "-demoThisWeek", "40", "-demoLive", "-demoScreen", "home"]
        app.launch()
        if app.buttons["Close harbor"].waitForExistence(timeout: 4) {
            app.buttons["Close harbor"].tap()
        }
        XCTAssertTrue(app.buttons["End session"].waitForExistence(timeout: 12))
        XCTAssertTrue(app.staticTexts["Tempo"].waitForExistence(timeout: 6) || app.staticTexts["Heart rate"].exists)
    }
}
