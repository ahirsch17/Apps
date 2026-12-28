import SwiftData
import XCTest
@testable import Stoke

/// Guards for the ways a save could be lost: a wiped database, a new build with different rules, a trip abroad.
@MainActor
final class SaveSafetyTests: XCTestCase {
    private func played(_ days: Int = 18) async -> World {
        let world = World(start: Cal.date(2026, 1, 4))
        world.store.chooseFounder(.fisher)
        for day in 0..<days { await world.playDay(day % 2 == 0 ? .tempo(40) : nil) }
        return world
    }

    private func vault(_ world: World) -> SaveVault { SaveVault(directory: world.directory.appendingPathComponent("Saves", isDirectory: true)) }

    func testAWipedDatabaseComesBackFromTheCopy() async {
        let world = await played()
        defer { world.tearDown() }
        let before = world.snapshot()
        XCTAssertFalse(before.weeks.isEmpty)
        try? world.context.delete(model: WeekHistoryRecord.self)
        try? world.context.delete(model: DayPointsRecord.self)
        try? world.context.delete(model: WeekRecapRecord.self)
        try? world.context.save()
        world.relaunch()
        await world.openApp()
        XCTAssertEqual(world.snapshot(), before)
    }

    func testDeletingEverythingDeletesTheCopies() async {
        let world = await played(8)
        defer { world.tearDown() }
        XCTAssertNotNil(vault(world).latest)
        world.store.deleteAllLocalData(modelContext: world.context)
        XCTAssertNil(vault(world).latest)
        XCTAssertNil(vault(world).anchor)
    }

    func testOtherFilesAreRefused() {
        XCTAssertThrowsError(try StokeBackup.decode(Data("hello".utf8)))
    }

    func testAnUpdateWithTheSameRulesChangesNothing() async {
        let world = await played()
        defer { world.tearDown() }
        let before = world.store.harbor
        world.appBuild = "2.0-1"
        world.relaunch()
        await world.openApp()
        let after = world.store.harbor
        XCTAssertEqual(after.completedProjects, before.completedProjects)
        XCTAssertEqual(after.planksLaid, before.planksLaid)
        XCTAssertEqual(after.landmarks, before.landmarks)
        XCTAssertEqual(after.villagers, before.villagers)
        XCTAssertEqual(after.chests, before.chests)
        XCTAssertEqual(vault(world).anchor?.keep.planks, 0)
        XCTAssertFalse(world.store.hasPickedBuild)
    }

    func testAnUpdateThatWouldShrinkTheIslandKeepsWhatWasThere() async throws {
        let world = await played()
        defer { world.tearDown() }
        let before = world.store.harbor
        // As if the last build had shown more than this one works out.
        var anchor = try XCTUnwrap(vault(world).anchor)
        anchor.shown.builds += 3
        anchor.shown.currentPlanks = 5
        anchor.shown.landmarks += 1
        anchor.shown.people += 4
        anchor.shown.defenses += 1
        anchor.shown.branches["market", default: 0] += 2
        anchor.keep.chests["20260110-zone-11"] = [CollectibleCatalog.all[0].id]
        vault(world).save(anchor)

        world.appBuild = "2.0-1"
        world.relaunch()
        await world.openApp()
        let after = world.store.harbor
        XCTAssertGreaterThanOrEqual(after.completedProjects.count, before.completedProjects.count + 3)
        XCTAssertEqual(after.landmarks.count, before.landmarks.count + 1)
        XCTAssertGreaterThanOrEqual(after.villagers, before.villagers + 4)
        XCTAssertEqual(after.defenses.tier, before.defenses.tier + 1)
        XCTAssertEqual(after.branchBuilds.filter { $0.branch == .market }.count, before.branchBuilds.filter { $0.branch == .market }.count + 2)
        XCTAssertTrue(after.chests.contains { $0.id == "20260110-zone-11" })

        // It stays kept, and the next points still count.
        world.relaunch()
        await world.openApp()
        XCTAssertEqual(world.store.harbor.planksLaid, after.planksLaid)
        await world.playDay(.tempo(20))
        XCTAssertGreaterThan(world.store.harbor.planksLaid, after.planksLaid)
    }

    func testStandingBuildsAreHeldWhenTheUsualOrderChanges() {
        let order = HarborBuildOrder(founder: .fisher)
        var anchor = IslandAnchor()
        anchor.founder = HarborFounder.fisher.rawValue
        anchor.builds = [0, 2, 1]
        anchor.heldBuilds = 3
        let held = anchor.holding(order)
        XCTAssertEqual((0..<3).map(held.code(at:)), [0, 2, 1])
        let picked = anchor.unheld(held.choosing(4, at: 3), chosen: order)
        XCTAssertEqual(picked.builds, [3: 4])
    }

    func testALedgerFromAnOlderVersionStillReads() throws {
        let old = Data(#"{"20260104":{"zoneMinutes":40}}"#.utf8)
        let ledger = try JSONDecoder().decode([String: HarborActivity].self, from: old)
        XCTAssertEqual(ledger["20260104"]?.zoneMinutes, 40)
    }

    func testAnUnreadableLedgerIsSetAside() {
        let suite = "stoke.tests.ledger.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let broken = Data(#"{"20260104":{"zoneMinutes":40},"20260105":"oops"}"#.utf8)
        defaults.set(broken, forKey: "harbor.activityLedger")
        _ = ProgramStore(defaults: defaults, health: FakeHealth(), sendsPaceNudges: false)
        XCTAssertEqual(defaults.data(forKey: "harbor.activityLedger.unreadable"), broken)
    }

    func testTravelingKeepsEveryDayAndWeekOnItsOwnDate() async {
        let world = await played(10)
        defer { world.tearDown() }
        let home = Calendar.current.timeZone
        let away = TimeZone(identifier: home.identifier == "Asia/Tokyo" ? "America/Los_Angeles" : "Asia/Tokyo")!
        var there = Calendar.current
        there.timeZone = away
        let days = world.dayRecords().map { HarborWeek.key(for: $0.dayStart) }
        let weeks = world.history().map { HarborWeek.key(for: $0.endDate) }
        world.store.followTimeZone(modelContext: world.context, to: away)
        XCTAssertEqual(world.dayRecords().map { HarborWeek.key(for: $0.dayStart, calendar: there) }, days)
        XCTAssertEqual(world.history().map { HarborWeek.key(for: $0.endDate, calendar: there) }, weeks)
        XCTAssertTrue(world.dayRecords().allSatisfy { there.startOfDay(for: $0.dayStart) == $0.dayStart })
        world.store.followTimeZone(modelContext: world.context, to: home)
        XCTAssertEqual(world.dayRecords().map { HarborWeek.key(for: $0.dayStart) }, days)
        XCTAssertEqual(world.history().map { HarborWeek.key(for: $0.endDate) }, weeks)
    }

    func testEverySavedSettingIsInABackup() throws {
        let source = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Stoke/Services/ProgramStore.swift")
        let text = try String(contentsOf: source, encoding: .utf8)
        let keys = try XCTUnwrap(text.range(of: "private enum Keys {"))
        let list = try XCTUnwrap(text.range(of: "static let all = ["))
        let end = try XCTUnwrap(text.range(of: "]", range: list.upperBound..<text.endIndex))
        let listed = Set(text[list.upperBound..<end.lowerBound].split { !$0.isLetter && !$0.isNumber }.map(String.init))
        for line in text[keys.upperBound..<list.lowerBound].split(separator: "\n") where line.contains("static let ") {
            let name = line.split(separator: " ")[2]
            XCTAssertTrue(listed.contains(String(name)), "Add Keys.\(name) to Keys.all so backups carry it.")
        }
    }
}
