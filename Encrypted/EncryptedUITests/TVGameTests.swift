import XCTest

/// Plays the app the way a person would. TV games use a debug-only stand-in for the TV,
/// unless a real one is attached with `xcrun simctl io <device> screenConfig --display=TVOut power on`.
final class TVGameTests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() { continueAfterFailure = false }
    override func tearDown() { app.terminate() }

    private func launch(tv: Bool = false, fresh: Bool = true) {
        app.launchArguments = ["-fastReveals"] + (fresh ? ["-freshStart"] : []) + (tv ? ["-fakeTV"] : [])
        app.launch()
        XCTAssertTrue(app.buttons["Play on TV"].waitForExistence(timeout: 10))
    }

    /// Everything the key gives away is a label like "MOON, green".
    private var secrets: XCUIElementQuery {
        app.buttons.matching(NSPredicate(format: "label MATCHES %@", ".*, (green|purple|civilian|mole)"))
    }

    private func cards(_ kind: String) -> XCUIElementQuery {
        app.buttons.matching(NSPredicate(format: "label ENDSWITH %@", ", \(kind)"))
    }

    private func button(_ prefix: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", prefix)).firstMatch
    }

    private func wait(_ element: XCUIElement, _ timeout: TimeInterval = 8) {
        XCTAssertTrue(element.waitForExistence(timeout: timeout), "\(element) never appeared")
    }

    private func gone(_ element: XCUIElement, _ timeout: TimeInterval = 8) {
        let expectation = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: element)
        XCTAssertEqual(XCTWaiter.wait(for: [expectation], timeout: timeout), .completed, "\(element) never went away")
    }

    private func enabled(_ element: XCUIElement, _ timeout: TimeInterval = 8) {
        let expectation = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == true AND enabled == true"), object: element)
        XCTAssertEqual(XCTWaiter.wait(for: [expectation], timeout: timeout), .completed, "\(element) never became usable")
    }

    private func background() {
        XCUIDevice.shared.press(.home)
        sleep(2)
        app.activate()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 10))
    }

    // MARK: One phone

    private func dealPhone() {
        app.buttons["Play on this phone"].tap()
        wait(app.buttons["Deal the board"])
        app.buttons["Deal the board"].tap()
    }

    /// Opens the handler's board and returns every secret word by kind, plus whose turn it is.
    private func handler() -> (team: String, words: [String: [String]]) {
        let me = button("I'm ")
        wait(me)
        let team = me.label.contains("Green") ? "green" : "purple"
        me.tap()
        wait(cards("mole").firstMatch)
        var words: [String: [String]] = [:]
        for element in secrets.allElementsBoundByIndex {
            let parts = element.label.components(separatedBy: ", ")
            words[parts[1], default: []].append(parts[0])
        }
        return (team, words)
    }

    private func cluePhone(_ clue: String = "ZEBRAFISH", more: Int = 0) {
        for _ in 0..<more { app.buttons["More"].tap() }
        let field = app.textFields.firstMatch
        field.tap()
        field.typeText(clue + "\n")
        enabled(app.buttons["Send clue"])
        app.buttons["Send clue"].tap()
        wait(app.buttons["Ready"])
        app.buttons["Ready"].tap()
        wait(app.buttons["Pick a card"])
        XCTAssertEqual(secrets.count, 0, "guessers never see a color")
    }

    private func openPhone(_ word: String) {
        let card = app.buttons[word]
        wait(card)
        card.tap()
        let open = app.buttons["Open \(word)"]
        enabled(open)
        open.tap()
        gone(open)
    }

    func testAFullGameOnOnePhone() {
        launch()
        app.buttons["How to play"].tap()
        wait(app.staticTexts["How to play"])
        let gotIt = app.buttons["Got it"]
        for _ in 0..<6 where !gotIt.isHittable { app.swipeUp() }
        gotIt.tap()
        gone(app.staticTexts["How to play"])

        app.buttons["Play on this phone"].tap()
        wait(app.buttons["Deal the board"])
        XCTAssertEqual(app.textFields.count, 0, "nobody types a name to play")
        app.buttons["3 min"].tap()
        app.buttons["Deal the board"].tap()

        let first = handler()
        let other = first.team == "green" ? "purple" : "green"
        XCTAssertEqual(first.words[first.team]?.count, 9)
        XCTAssertEqual(first.words[other]?.count, 8)
        cluePhone()
        XCTAssertTrue(app.descendants(matching: .any)["0 right, 3 guesses left"].exists, "a clue for 2 allows 3 guesses")
        XCTAssertFalse(app.buttons["End turn"].exists, "at least one guess first")
        openPhone(first.words[first.team]![0])
        enabled(app.buttons["End turn"])
        app.buttons["End turn"].tap()

        let second = handler()
        XCTAssertEqual(second.team, other)
        cluePhone("QUOKKA")
        openPhone(second.words["civilian"]![0])

        let third = handler()
        XCTAssertEqual(third.team, first.team)
        cluePhone("ZEPPELIN", more: 7)
        for word in third.words[third.team]! { openPhone(word) }
        wait(app.buttons["Play again"])
        XCTAssertTrue(app.staticTexts["\(first.team.capitalized) wins"].exists)

        app.buttons["Play again"].tap()
        let again = handler()
        cluePhone("ZEBRAFISH")
        openPhone(again.words["mole"]![0])
        wait(app.buttons["Play again"])
        XCTAssertTrue(app.staticTexts["\(again.team.capitalized) opened the mole."].exists)
        app.buttons["Home"].tap()
        wait(app.buttons["Play on TV"])
        XCTAssertFalse(app.buttons["Continue"].exists)
    }

    func testPhoneBackgroundingAndPersistence() {
        launch()
        dealPhone()
        let me = button("I'm ")
        wait(me)
        me.tap()
        wait(cards("mole").firstMatch)
        background()
        wait(button("I'm "))
        XCTAssertEqual(secrets.count, 0, "coming back doesn't show the secret board")

        let turn = handler()
        cluePhone()
        let word = turn.words[turn.team]![0]
        openPhone(word)
        enabled(app.buttons["End turn"])
        background()
        wait(app.buttons["End turn"])

        app.buttons["Leave game"].tap()
        wait(app.buttons["Leave"])
        app.buttons["Leave"].tap()
        wait(app.buttons["Continue"])

        app.terminate()
        launch(fresh: false)
        app.buttons["Continue"].tap()
        wait(app.buttons["End turn"])
        XCTAssertTrue(app.buttons["\(word), \(turn.team), opened"].exists)

        app.buttons["Leave game"].tap()
        wait(app.buttons["Leave"])
        app.buttons["Leave"].tap()
        wait(app.buttons["Play on this phone"])
        app.buttons["Play on this phone"].tap()
        wait(app.buttons["Deal the board"])
        app.buttons["Deal the board"].tap()
        wait(app.buttons["Start new game"])
        app.buttons["Start new game"].tap()
        wait(button("I'm "))
    }

    func testClueRulesOnThePhone() {
        launch()
        dealPhone()
        let turn = handler()
        XCTAssertFalse(app.buttons["Send clue"].isEnabled)
        let field = app.textFields.firstMatch
        field.tap()
        let word = turn.words["mole"]![0]
        field.typeText(word)
        wait(app.buttons["Too close to \(word)"])
        XCTAssertFalse(app.buttons["Too close to \(word)"].isEnabled)
    }

    func testExpertCluesFoulsAndHistory() {
        launch()
        app.buttons["Play on this phone"].tap()
        let expert = app.switches["expertRules"]
        wait(expert)
        if !expert.isHittable { app.swipeUp() }
        let toggle = expert.switches.firstMatch.exists ? expert.switches.firstMatch : expert
        toggle.tap()
        app.buttons["Deal the board"].tap()

        let first = handler()
        for _ in 0..<3 { app.buttons["Fewer"].tap() }
        XCTAssertTrue(app.staticTexts["Unlimited cards"].exists)
        app.textFields.firstMatch.tap()
        app.textFields.firstMatch.typeText("ZEBRAFISH\n")
        app.buttons["Send clue"].tap()
        wait(app.buttons["Call a foul"])
        app.buttons["Call a foul"].tap()
        let confirm = button("End ")
        wait(confirm)
        confirm.tap()

        let second = handler()
        XCTAssertNotEqual(second.team, first.team)
        let bonus = second.words[second.team]![0]
        app.buttons["\(bonus), \(second.team)"].tap()
        wait(app.buttons["\(bonus), \(second.team), opened"])

        for _ in 0..<2 { app.buttons["Fewer"].tap() }
        cluePhone("QUOKKA")
        XCTAssertTrue(app.descendants(matching: .any)["0 right, no guess limit"].exists)
        app.buttons["Clue history"].tap()
        wait(app.staticTexts["Clues so far"])
        XCTAssertTrue(app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'ZEBRAFISH'")).firstMatch.exists)
    }

    // MARK: Team split

    func testRandomTeams() {
        launch()
        app.buttons["Play on this phone"].tap()
        wait(app.buttons["Split teams at random"])
        app.buttons["Split teams at random"].tap()
        let name = app.textFields.firstMatch
        wait(name)
        XCTAssertFalse(app.buttons["Use these teams"].isEnabled)
        name.tap()
        for person in ["Juniper", "Milo", "Wren", "Otis", "Cleo"] { name.typeText(person + "\n") }
        let left = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Remove '"))
        XCTAssertEqual(left.count, 5)
        app.buttons["Shuffle"].tap()
        app.buttons["Remove Milo"].tap()
        gone(app.buttons["Remove Milo"])
        app.buttons["Use these teams"].tap()
        wait(app.buttons["Shuffle again"])
        app.buttons["Shuffle again"].tap()
        app.buttons["Deal the board"].tap()
        wait(button("I'm "))
        XCTAssertFalse(app.staticTexts["Juniper"].exists, "names stay out of the game")

        app.terminate()
        launch(fresh: false)
        app.buttons["Play on this phone"].tap()
        wait(app.buttons["Split teams at random"])
        XCTAssertFalse(app.buttons["Shuffle again"].exists, "names aren't saved")
    }

    // MARK: TV

    private func dealTV() {
        launch(tv: true)
        app.buttons["Play on TV"].tap()
        wait(app.staticTexts["The TV is ready"])
        app.buttons["Deal the board"].tap()
        wait(cards("mole").firstMatch)
        XCTAssertEqual(secrets.count, 25)
    }

    private var tvTurn: String {
        wait(app.buttons["Start guessing"])
        return app.staticTexts["Green, give a clue out loud"].exists ? "green" : "purple"
    }

    private func giveTV(_ clue: String?, more: Int = 0) {
        let start = app.buttons["Start guessing"]
        wait(start)
        for _ in 0..<more { app.buttons["More"].tap() }
        if let clue {
            app.textFields.firstMatch.tap()
            app.textFields.firstMatch.typeText(clue + "\n")
        }
        start.tap()
        wait(app.buttons["Pick a card"])
    }

    private func openTV(_ kind: String) {
        let card = cards(kind).firstMatch
        wait(card)
        card.tap()
        let open = button("Open ")
        enabled(open)
        open.tap()
        gone(open)
    }

    func testAWholeGameOnTheTV() {
        dealTV()
        let first = tvTurn
        let second = first == "green" ? "purple" : "green"
        giveTV("ZEBRAFISH")
        XCTAssertFalse(app.buttons["End turn"].isEnabled)
        openTV(first)
        enabled(app.buttons["End turn"])
        openTV("civilian")

        XCTAssertEqual(tvTurn, second)
        giveTV(nil)
        openTV(first)

        XCTAssertEqual(tvTurn, first)
        giveTV("QUOKKA", more: 7)
        while cards(first).count > 0 {
            openTV(first)
            if cards(first).count > 0 { enabled(app.buttons["End turn"]) }
        }
        wait(app.buttons["Deal again"])
        XCTAssertTrue(app.staticTexts["\(first.capitalized) wins"].exists)

        app.buttons["Deal again"].tap()
        let next = tvTurn
        giveTV("ZEPPELIN")
        openTV("mole")
        wait(app.buttons["Deal again"])
        XCTAssertTrue(app.staticTexts["\(next.capitalized) opened the mole."].exists)
    }

    func testLosingTheTVHidesTheKey() {
        dealTV()
        giveTV(nil)
        app.buttons["Test TV"].tap()
        wait(app.staticTexts["The colors are hidden until the TV is back"])
        XCTAssertEqual(secrets.count, 0)
        app.buttons["Test TV"].tap()
        wait(cards("mole").firstMatch)
        XCTAssertEqual(secrets.count, 25)
        XCTAssertTrue(app.buttons["Pick a card"].exists, "the turn carries on")
    }

    func testTVBackgroundingAndPersistence() {
        dealTV()
        let team = tvTurn
        giveTV("ZEBRAFISH")
        openTV(team)
        enabled(app.buttons["End turn"])
        background()
        wait(cards("mole").firstMatch, 10)
        XCTAssertEqual(secrets.count, 24)

        app.terminate()
        launch(tv: true, fresh: false)
        app.buttons["Continue"].tap()
        wait(cards("mole").firstMatch)
        XCTAssertEqual(secrets.count, 24)
        XCTAssertTrue(app.buttons["End turn"].isEnabled)
    }

    func testWithoutATVThePhoneModeIsOffered() {
        launch()
        app.buttons["Play on TV"].tap()
        let fallback = app.buttons["Play on this phone instead"]
        if app.staticTexts["The TV is ready"].waitForExistence(timeout: 2) { return }
        wait(fallback)
        fallback.tap()
        wait(app.staticTexts["Pass this phone around"])
    }

    // MARK: About

    func testAboutAndPrivacy() {
        launch()
        app.buttons["About & Privacy"].tap()
        wait(app.staticTexts["Encrypted Privacy Policy"])
        XCTAssertTrue(app.descendants(matching: .any)["Privacy policy online"].exists)
        XCTAssertTrue(app.descendants(matching: .any)["Support"].exists)
        let done = app.buttons["Done"]
        for _ in 0..<12 where !done.isHittable { app.swipeUp() }
        done.tap()
        gone(app.staticTexts["Encrypted Privacy Policy"])
    }
}
