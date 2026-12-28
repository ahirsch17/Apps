import XCTest

/// Plays on the phone with a TV attached. Turn one on first: `xcrun simctl io <device> screenConfig --display=TVOut power on`.
final class TVGameTests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() { continueAfterFailure = false }

    /// Everything the key gives away is a label like "MOON, green".
    private var secrets: XCUIElementQuery {
        app.buttons.matching(NSPredicate(format: "label MATCHES %@", ".*, (green|purple|civilian|mole)"))
    }

    private func cards(_ kind: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label ENDSWITH %@", ", \(kind)")).firstMatch
    }

    private func deal() throws {
        app.launch()
        app.buttons["Play on TV"].tap()
        photo("connect")
        guard app.staticTexts["The TV is ready"].waitForExistence(timeout: 10) else { throw XCTSkip("No TV attached") }
        app.buttons["Deal the board"].tap()
        XCTAssertTrue(cards("mole").waitForExistence(timeout: 5))
        XCTAssertEqual(secrets.count, 25)
    }

    private func give(_ clue: String?) {
        let start = app.buttons["Start guessing"]
        XCTAssertTrue(start.waitForExistence(timeout: 8))
        if let clue {
            app.textFields.firstMatch.tap()
            app.textFields.firstMatch.typeText(clue + "\n")
        }
        start.tap()
    }

    private func open(_ kind: String, photos: String? = nil) {
        let card = cards(kind)
        XCTAssertTrue(card.waitForExistence(timeout: 8))
        card.tap()
        if let photos { photo(photos + "-pick") }
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Open '")).firstMatch.tap()
        if let photos { usleep(700_000); photo(photos + "-reveal") }
    }

    /// Lets a script outside take a picture of both screens at once: it waits for the file, shoots, and deletes it.
    private func photo(_ name: String) {
        let file = "/tmp/encrypted-photos/\(name)"
        guard FileManager.default.fileExists(atPath: "/tmp/encrypted-photos") else { return }
        FileManager.default.createFile(atPath: file, contents: nil)
        for _ in 0..<100 where FileManager.default.fileExists(atPath: file) { usleep(100_000) }
    }

    private var turn: String {
        app.staticTexts["Green, give a clue out loud"].waitForExistence(timeout: 8) ? "green" : "purple"
    }

    /// A few turns, leaving the app in the middle, then a win.
    func testAWholeGameOnTheTV() throws {
        try deal()
        photo("dealt")
        give("ORBITAL")
        let first = app.staticTexts["Tap the word Green calls out"].exists ? "green" : "purple"
        let second = first == "green" ? "purple" : "green"
        open(first)
        sleep(4)
        open("civilian")

        XCTAssertEqual(turn, second)
        XCUIDevice.shared.press(.home)
        sleep(2)
        app.activate()
        XCTAssertTrue(cards("mole").waitForExistence(timeout: 10), "the key comes back once the TV shows the board again")
        give(nil)
        open(second)
        sleep(4)
        open(first)

        XCTAssertEqual(turn, first)
        var opened = 2
        let words = ["WINTERTIME", "ORCHESTRA", "VOLTAGE", "FOLKLORE", "MIDNIGHT"]
        while !app.buttons["Deal again"].exists, opened < 9 {
            if app.buttons["Start guessing"].exists { give(words[opened % words.count]) }
            open(turnIsGuessing(first) ? first : "civilian", photos: "turn\(opened)")
            if turnIsGuessing(first) { opened += 1 }
            sleep(4)
        }
        XCTAssertTrue(app.buttons["Deal again"].waitForExistence(timeout: 8))
        sleep(3)
        photo("win")
        app.buttons["Deal again"].tap()
        give("SHADOW")
        open("mole", photos: "mole")
        XCTAssertTrue(app.buttons["Deal again"].waitForExistence(timeout: 10))
        sleep(3)
    }

    private func turnIsGuessing(_ team: String) -> Bool { app.staticTexts["Tap the word \(team.capitalized) calls out"].exists }

    /// Unplug the TV in the middle of a game. Whoever runs this turns the TV off and on again when the marker files appear.
    func testLosingTheTVHidesTheKey() throws {
        try deal()
        let folder = ProcessInfo.processInfo.environment["TV_MARKERS"] ?? "/tmp/encrypted-tv"
        guard FileManager.default.fileExists(atPath: folder) else { throw XCTSkip("Nobody to unplug the TV") }
        FileManager.default.createFile(atPath: folder + "/unplug", contents: nil)
        XCTAssertTrue(app.staticTexts["The colors are hidden until the TV is back"].waitForExistence(timeout: 30))
        XCTAssertEqual(secrets.count, 0)
        FileManager.default.createFile(atPath: folder + "/plug", contents: nil)
        XCTAssertTrue(cards("mole").waitForExistence(timeout: 30))
        XCTAssertEqual(secrets.count, 25)
    }

    /// Home, then the app switcher: neither may show a color. Watch a recording of the phone to judge the switcher.
    func testLeavingTheAppHidesTheKey() throws {
        try deal()
        sleep(2)
        XCUIDevice.shared.press(.home)
        sleep(2)
        app.activate()
        XCTAssertTrue(cards("mole").waitForExistence(timeout: 10))
        sleep(1)
        let screen = XCUIApplication(bundleIdentifier: "com.apple.springboard").coordinate(withNormalizedOffset: .zero)
        let size = app.frame.size
        screen.withOffset(CGVector(dx: size.width / 2, dy: size.height - 2))
            .press(forDuration: 0.05, thenDragTo: screen.withOffset(CGVector(dx: size.width / 2, dy: size.height * 0.5)), withVelocity: .slow, thenHoldForDuration: 1.5)
        sleep(2)
    }

    /// Without a TV: straight to a board, then the phone goes from encoder to team and back.
    func testATurnOnOnePhone() {
        app.launch()
        photo("p1-home")
        app.buttons["How to play"].tap()
        XCTAssertTrue(app.buttons["Got it"].waitForExistence(timeout: 5))
        sleep(1); photo("p2-help")
        app.swipeUp(); sleep(1); photo("p3-help")
        app.buttons["Got it"].tap()
        app.buttons["Play on this phone"].tap()
        XCTAssertTrue(app.buttons["Deal the board"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Split teams at random"].exists || app.buttons["Shuffle again"].exists)
        XCTAssertEqual(app.textFields.count, 0, "nobody types a name to play")
        sleep(1); photo("p4-setup")
        app.buttons["Deal the board"].tap()
        let me = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "I'm ")).firstMatch
        XCTAssertTrue(me.waitForExistence(timeout: 5))
        XCTAssertTrue(["I'm Green's handler", "I'm Purple's handler"].contains(me.label))
        sleep(1); photo("p5-pass")
        me.tap()
        XCTAssertTrue(cards("mole").waitForExistence(timeout: 5))
        sleep(1); photo("p6-clue")
        let word = app.buttons.matching(NSPredicate(format: "label ENDSWITH ', mole'")).firstMatch.label.components(separatedBy: ",")[0]
        app.textFields.firstMatch.tap()
        app.textFields.firstMatch.typeText("ORBITAL\n")
        app.buttons["Send clue"].tap()
        XCTAssertTrue(app.buttons["Ready"].waitForExistence(timeout: 5))
        sleep(1)
        app.buttons["Ready"].tap()
        XCTAssertTrue(app.buttons[word].waitForExistence(timeout: 5))
        XCTAssertEqual(secrets.count, 0, "guessers never see a color")
        let marks = app.staticTexts["0 right, 3 guesses left"].exists || app.otherElements["0 right, 3 guesses left"].exists
        XCTAssertTrue(marks, "a clue for 2 allows 3 guesses")
        app.buttons[word].tap()
        sleep(1); photo("p7-guess")
        app.buttons["Open \(word)"].tap()
        usleep(500_000); photo("p8-flash")
        XCTAssertTrue(app.buttons["Play again"].waitForExistence(timeout: 8))
        sleep(1); photo("p9-result")
    }

    func testRandomTeams() {
        app.launch()
        app.buttons["Play on this phone"].tap()
        let open = app.buttons["Change names"].exists ? app.buttons["Change names"] : app.buttons["Split teams at random"]
        XCTAssertTrue(open.waitForExistence(timeout: 5))
        open.tap()
        let name = app.textFields.firstMatch
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        let left = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Remove '"))
        while left.count > 0 { left.firstMatch.tap() }
        XCTAssertFalse(app.buttons["Use these teams"].isEnabled)
        name.tap()
        for person in ["Mom", "Dad", "Alexis", "Tyler", "Grandma"] { name.typeText(person + "\n") }
        photo("p10-typing")
        app.buttons["Shuffle"].tap()
        sleep(1); photo("p11-teams")
        XCTAssertEqual(left.count, 5)
        app.buttons["Remove Dad"].tap()
        XCTAssertFalse(app.staticTexts["Dad"].exists)
        app.buttons["Use these teams"].tap()
        XCTAssertTrue(app.buttons["Deal the board"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Shuffle again"].waitForExistence(timeout: 5))
        app.buttons["Shuffle again"].tap()
        photo("p12-split")
        app.buttons["Deal the board"].tap()
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "I'm ")).firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Mom"].exists, "names stay out of the game")
    }
}
