import XCTest
@testable import Stoke

private func snapshot(
    id: String = "abc", name: String = "Sam", percent: Int = 80, weekEnd: Date = Cal.date(2026, 1, 10, hour: 0),
    sentAt: TimeInterval = 1_000
) -> FamilySnapshot {
    FamilySnapshot(
        id: id, name: name, percent: percent, earned: 80, target: 100, streak: 3, weekNumber: 4,
        weekEnd: Cal.cal.startOfDay(for: weekEnd).timeIntervalSince1970, litDays: 4, days: 7, buildings: 5, sentAt: sentAt
    )
}

final class FamilyLinkTests: XCTestCase {
    func testALinkRoundTrips() throws {
        let original = snapshot()
        let url = try XCTUnwrap(FamilyLink.url(for: original))
        XCTAssertEqual(url.scheme, "stoke")
        XCTAssertEqual(url.host, "family")
        XCTAssertEqual(FamilyLink.snapshot(from: url), original)
    }

    func testALinkSurvivesBeingPastedInsideAMessage() throws {
        let url = try XCTUnwrap(FamilyLink.url(for: snapshot(name: "Maya")))
        for text in ["\(url.absoluteString)", "Add me!! \(url.absoluteString) thanks", "<\(url.absoluteString)>", "see (\(url.absoluteString))"] {
            XCTAssertEqual(FamilyLink.snapshot(fromText: text)?.name, "Maya", text)
        }
        XCTAssertNil(FamilyLink.snapshot(fromText: "just some words"))
        XCTAssertNil(FamilyLink.snapshot(fromText: ""))
    }

    func testNamesWithSymbolsAndEmojiSurvive() throws {
        let url = try XCTUnwrap(FamilyLink.url(for: snapshot(name: "Zoë & José 🔥")))
        XCTAssertEqual(FamilyLink.snapshot(from: url)?.name, "Zoë & José 🔥")
    }

    func testWrongOrDamagedLinksAreRejectedNotCrashed() {
        let bad = [
            "https://family?d=abc", "stoke://other?d=abc", "stoke://family", "stoke://family?d=",
            "stoke://family?d=!!!notbase64!!!", "stoke://family?d=e30", // "{}"
            "stoke://family?d=" + String(repeating: "A", count: 10_000),
            "stoke://family?x=1",
        ]
        for string in bad {
            XCTAssertNil(URL(string: string).flatMap(FamilyLink.snapshot(from:)), string)
        }
    }

    func testHostileNamesAreCleanedAndLimited() throws {
        var s = snapshot(name: "  Eve\nLine2\t\u{0007}  ")
        var url = try XCTUnwrap(FamilyLink.url(for: s))
        let cleaned = try XCTUnwrap(FamilyLink.snapshot(from: url))
        XCTAssertFalse(cleaned.name.contains("\n"))
        XCTAssertFalse(cleaned.name.unicodeScalars.contains { CharacterSet.controlCharacters.contains($0) })

        s = snapshot(name: String(repeating: "W", count: 500))
        url = try XCTUnwrap(FamilyLink.url(for: s))
        XCTAssertEqual(FamilyLink.snapshot(from: url)?.name.count, FamilySnapshot.maxNameLength)

        XCTAssertNil(snapshot(name: "   ").sanitized(), "A blank name isn't a person.")
        XCTAssertNil(snapshot(id: "").sanitized())
    }

    func testAbsurdNumbersAreClamped() throws {
        var s = snapshot()
        s.percent = 9_999_999; s.earned = -5; s.target = 0; s.streak = 1 << 40
        s.litDays = 99; s.days = 0; s.buildings = 1_000_000; s.weekNumber = -3
        s.landmarks = -4; s.boats = 1 << 30; s.villagers = 1 << 30
        let clean = try XCTUnwrap(s.sanitized())
        XCTAssertEqual(clean.percent, 999)
        XCTAssertEqual(clean.earned, 0)
        XCTAssertEqual(clean.target, 1)
        XCTAssertEqual(clean.streak, 9_999)
        XCTAssertEqual(clean.litDays, 7)
        XCTAssertEqual(clean.days, 1)
        XCTAssertEqual(clean.buildings, 999, "Two years of builds is about 400, so the cap leaves room.")
        XCTAssertEqual(clean.landmarks, 0)
        XCTAssertEqual(clean.boats, 999)
        XCTAssertEqual(clean.villagers, 9_999)
        XCTAssertEqual(clean.weekNumber, 1)
        s.weekEnd = .nan
        XCTAssertNil(s.sanitized())
    }
}

@MainActor
final class FamilyStoreTests: XCTestCase {
    private var suite = ""
    private var defaults: UserDefaults!

    override func setUp() {
        suite = "stoke.tests.family.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)!
    }
    override func tearDown() { defaults.removePersistentDomain(forName: suite) }

    func testAddingThenUpdatingTheSamePersonNeverDuplicates() {
        let store = FamilyStore(defaults: defaults)
        XCTAssertEqual(store.add(snapshot(percent: 40, sentAt: 100)), .added)
        XCTAssertEqual(store.add(snapshot(percent: 90, sentAt: 200)), .updated)
        XCTAssertEqual(store.members.count, 1)
        XCTAssertEqual(store.members.first?.percent, 90)
    }

    func testADelayedOlderMessageNeverOverwritesNewerNumbers() {
        let store = FamilyStore(defaults: defaults)
        store.add(snapshot(percent: 90, sentAt: 200))
        XCTAssertEqual(store.add(snapshot(percent: 10, sentAt: 100)), .ignoredOlder)
        XCTAssertEqual(store.members.first?.percent, 90)
    }

    func testYourOwnLinkNeverAddsYouToYourOwnBoard() {
        let store = FamilyStore(defaults: defaults)
        XCTAssertEqual(store.add(snapshot(id: store.myID)), .ignoredSelf)
        XCTAssertTrue(store.members.isEmpty)
    }

    func testMyIDIsStableAcrossLaunches() {
        let first = FamilyStore(defaults: defaults).myID
        XCTAssertEqual(FamilyStore(defaults: defaults).myID, first)
    }

    func testTheBoardHasALimit() {
        let store = FamilyStore(defaults: defaults)
        for i in 0..<FamilyStore.maxMembers { XCTAssertEqual(store.add(snapshot(id: "p\(i)")), .added) }
        XCTAssertEqual(store.add(snapshot(id: "one-too-many")), .boardFull)
        XCTAssertEqual(store.add(snapshot(id: "p0", percent: 99, sentAt: 5_000)), .updated, "Existing people can still update.")
    }

    func testTheBoardSurvivesRelaunchAndRemovalSticks() {
        let a = FamilyStore(defaults: defaults)
        a.add(snapshot(id: "a", name: "Ana")); a.add(snapshot(id: "b", name: "Ben"))
        let b = FamilyStore(defaults: defaults)
        XCTAssertEqual(b.members.map(\.name), ["Ana", "Ben"])
        b.remove(id: "a")
        XCTAssertEqual(FamilyStore(defaults: defaults).members.map(\.name), ["Ben"])
    }

    func testNothingIsSavedUntilSomeoneSaysYes() throws {
        let store = FamilyStore(defaults: defaults)
        let url = try XCTUnwrap(FamilyLink.url(for: snapshot(name: "Maya")))
        store.receive(url: url)
        XCTAssertEqual(store.pendingInvite?.name, "Maya")
        XCTAssertTrue(store.members.isEmpty, "Opening a link alone adds nobody.")

        store.declinePendingInvite()
        XCTAssertTrue(store.members.isEmpty)
        XCTAssertNil(store.pendingInvite)

        store.receive(url: url)
        XCTAssertEqual(store.acceptPendingInvite(), .added)
        XCTAssertEqual(store.members.map(\.name), ["Maya"])
    }

    func testGarbageLinksNeverCreateAnInvite() {
        let store = FamilyStore(defaults: defaults)
        store.receive(url: URL(string: "stoke://family?d=garbage")!)
        XCTAssertNil(store.pendingInvite)
        XCTAssertFalse(store.receive(text: "nope"))
    }

    func testDeleteEverythingClearsTheBoardAndIdentity() {
        let store = FamilyStore(defaults: defaults)
        let oldID = store.myID
        store.add(snapshot())
        store.resetAll()
        XCTAssertTrue(store.members.isEmpty)
        XCTAssertNotEqual(store.myID, oldID)
        XCTAssertTrue(FamilyStore(defaults: defaults).members.isEmpty)
    }
}

final class FamilyBoardTests: XCTestCase {
    private let thisWeekEnd = Cal.date(2026, 1, 10, hour: 0)

    func testBestPercentFirstAndLastWeeksNumbersNeverOutrankThisWeeks() {
        let members = [
            snapshot(id: "old", name: "Old", percent: 300, weekEnd: Cal.date(2026, 1, 3, hour: 0)),
            snapshot(id: "a", name: "Ana", percent: 40),
            snapshot(id: "b", name: "Ben", percent: 120),
            snapshot(id: "c", name: "Cy", percent: 40),
        ]
        let order = FamilyBoard.ordered(members, currentWeekEnd: thisWeekEnd).map(\.name)
        XCTAssertEqual(order, ["Ben", "Ana", "Cy", "Old"], "Ties break by name, stale numbers go last.")
    }

    func testFamilyFireCountsOnlyThisWeek() {
        let members = [
            snapshot(id: "a", percent: 100), snapshot(id: "b", percent: 99), snapshot(id: "c", percent: 250),
            snapshot(id: "old", percent: 500, weekEnd: Cal.date(2026, 1, 3, hour: 0)),
        ]
        let fire = FamilyBoard.atGoal(members, currentWeekEnd: thisWeekEnd)
        XCTAssertEqual(fire.met, 2)
        XCTAssertEqual(fire.total, 3)
    }
}

@MainActor
final class FamilyIntegrationTests: XCTestCase {
    func testMySnapshotReflectsTheRealWeek() async {
        let world = World(start: Cal.date(2026, 1, 7))
        defer { world.tearDown() }
        world.store.updateDisplayName("Alex")
        await world.playDay(.tempo(30)) // 60 of 60 = 100%

        let s = world.store.familySnapshot()
        XCTAssertEqual(s.name, "Alex")
        XCTAssertEqual(s.percent, 100)
        XCTAssertEqual(s.earned, 60)
        XCTAssertEqual(s.target, 60)
        XCTAssertEqual(s.litDays, 1)
        XCTAssertEqual(s.days, 4)
        XCTAssertEqual(s.id, world.store.family.myID)
        XCTAssertEqual(s.weekEnd, Cal.cal.startOfDay(for: Cal.date(2026, 1, 10)).timeIntervalSince1970)

        // And it makes a link another phone can read.
        XCTAssertEqual(FamilyLink.url(for: s).flatMap(FamilyLink.snapshot(from:)), s)
    }

    func testTheBoardSurvivesRelaunchAndIsErasedByDeleteAll() async {
        let world = World(start: Cal.date(2026, 1, 7))
        defer { world.tearDown() }
        world.store.family.add(snapshot(id: "friend", name: "Maya"))
        world.relaunch()
        XCTAssertEqual(world.store.family.members.map(\.name), ["Maya"])

        world.store.deleteAllLocalData(modelContext: world.context)
        XCTAssertTrue(world.store.family.members.isEmpty)
        world.relaunch()
        XCTAssertTrue(world.store.family.members.isEmpty)
    }

    func testTheShareCardPayloadCarriesTheHarborAndTheLitDays() async {
        let world = World(start: Cal.date(2026, 1, 7))
        defer { world.tearDown() }
        await world.playDay(.tempo(30))
        let payload = world.store.sharePayload()
        XCTAssertEqual(payload.litDays, [true, false, false, false])
        XCTAssertEqual(payload.dayLetters, ["W", "T", "F", "S"])
        // 60 points: pier (12), net rack (16), first hut (20) are done, and the goal week raised a landmark.
        XCTAssertEqual(payload.harborBuilds, 3)
        XCTAssertEqual(payload.harborLandmarks, 1)
        let link = world.store.familySnapshot()
        XCTAssertEqual(link.buildings, 3)
        XCTAssertEqual(link.landmarks, 1)
        XCTAssertEqual(link.villagers, world.store.harbor.villagers)
        XCTAssertEqual(payload.percent, 100)
        XCTAssertEqual(payload.earnedFraction, 1.0, accuracy: 0.001)
    }
}
