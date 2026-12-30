import XCTest

final class GradeUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() {
        continueAfterFailure = false
        app.launchArguments = ["-freshLibrary"]
        app.launch()
    }

    func testOpeningSampleReachesTheEditorAndLegalPages() {
        XCTAssertTrue(app.buttons["Try it on this one"].waitForExistence(timeout: 8))
        XCTAssertTrue(app.buttons["Choose photos"].exists)
        app.buttons["Terms & Privacy"].tap()
        XCTAssertTrue(app.navigationBars["Terms & Privacy"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts["Privacy"].exists)
        app.buttons["Done"].tap()

        app.buttons["Try it on this one"].tap()
        XCTAssertTrue(app.buttons["Save"].waitForExistence(timeout: 12))
        XCTAssertTrue(app.buttons["Looks"].exists || app.segmentedControls.buttons["Looks"].exists)
        XCTAssertTrue(app.buttons["Auto"].exists || app.segmentedControls.buttons["Auto"].exists)
    }

    func testLibraryShowsTheGradedSample() {
        XCTAssertTrue(app.buttons["Try it on this one"].waitForExistence(timeout: 8))
        app.buttons["Try it on this one"].tap()
        let save = app.buttons["Save"]
        XCTAssertTrue(save.waitForExistence(timeout: 12))
        let graded = expectation(for: NSPredicate(format: "enabled == true"), evaluatedWith: save)
        wait(for: [graded], timeout: 25)
        let back = app.navigationBars.buttons.firstMatch
        XCTAssertTrue(back.waitForExistence(timeout: 4))
        back.tap()
        XCTAssertTrue(app.buttons["Save all"].waitForExistence(timeout: 6))
        XCTAssertTrue(app.staticTexts["Graded"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.buttons["More"].exists)
        XCTAssertTrue(app.buttons["Photo"].waitForExistence(timeout: 6))
        XCTAssertTrue(app.buttons["Save all"].isEnabled)
    }

    func testEditorToolsStayReachableAfterAuto() {
        XCTAssertTrue(app.buttons["Try it on this one"].waitForExistence(timeout: 8))
        app.buttons["Try it on this one"].tap()
        let save = app.buttons["Save"]
        XCTAssertTrue(save.waitForExistence(timeout: 12))
        let graded = expectation(for: NSPredicate(format: "enabled == true"), evaluatedWith: save)
        wait(for: [graded], timeout: 25)

        let tools = ["Auto", "Looks", "Tune", "Color", "Match", "Crop"]
        for tool in tools {
            let button = app.buttons[tool]
            let segment = app.segmentedControls.buttons[tool]
            XCTAssertTrue(button.waitForExistence(timeout: 3) || segment.waitForExistence(timeout: 1), tool)
            if button.exists { button.tap() } else { segment.tap() }
        }
        XCTAssertTrue(app.buttons["Share"].exists)
        XCTAssertTrue(save.exists)
    }

    func testCaptureCurrentScreens() {
        shot("opening")
        app.buttons["Terms & Privacy"].tap()
        XCTAssertTrue(app.navigationBars["Terms & Privacy"].waitForExistence(timeout: 4))
        shot("legal")
        app.buttons["Done"].tap()

        app.buttons["Try it on this one"].tap()
        let save = app.buttons["Save"]
        XCTAssertTrue(save.waitForExistence(timeout: 12))
        wait(for: [expectation(for: NSPredicate(format: "enabled == true"), evaluatedWith: save)], timeout: 25)
        shot("editor-auto")
        for tool in ["Looks", "Tune", "Color", "Match", "Crop"] {
            let button = app.buttons[tool]
            if button.exists { button.tap() } else { app.segmentedControls.buttons[tool].tap() }
            shot("editor-\(tool.lowercased())")
        }
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.buttons["Save all"].waitForExistence(timeout: 6))
        shot("library")
    }

    private func shot(_ name: String) {
        let image = XCUIScreen.main.screenshot()
        let url = URL(fileURLWithPath: "/tmp/grade-screen/\(name).png")
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? image.pngRepresentation.write(to: url)
        let attachment = XCTAttachment(screenshot: image)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
