import XCTest
@testable import Stoke

/// The things that go wrong in a real gym: straps slip, messages arrive late or twice, the app gets killed,
/// and Health is slow exactly when you're looking.
@MainActor
final class LiveSessionRobustnessTests: XCTestCase {
    private var now = Cal.date(2026, 1, 7, hour: 9)
    private let band = LiveHeartRateSource.bluetooth(name: "Polar")

    private func makeHub(_ url: URL? = nil) -> LiveHeartRateHub { LiveHeartRateHub(storeURL: url, clock: { self.now }) }

    private func stream(_ hub: LiveHeartRateHub, seconds: Int, bpm: Double = 135, source: LiveHeartRateSource = .watch) {
        for _ in stride(from: 0, to: seconds, by: 5) {
            now = now.addingTimeInterval(5)
            hub.ingest(bpm: bpm, at: now, source: source)
        }
    }

    // MARK: Hub

    func testTheSameWatchReadingOverBothChannelsIsKeptOnce() {
        let hub = makeHub()
        for _ in 0..<2 { hub.handle(.sample(130, at: now)) }
        XCTAssertEqual(hub.samples.count, 1)
        hub.handle(.sample(131, at: now.addingTimeInterval(1)))
        XCTAssertEqual(hub.samples.count, 2, "A second later is a new reading.")
    }

    func testADropoutKeepsTheSessionGoing() {
        let hub = makeHub()
        let start = now.addingTimeInterval(5)
        stream(hub, seconds: 600, source: band)
        now = now.addingTimeInterval(240)
        XCTAssertTrue(hub.sessionActive)
        XCTAssertFalse(hub.isLive)
        stream(hub, seconds: 60, source: band)
        XCTAssertEqual(hub.sessionStartedAt, start, "Same session, same clock.")
    }

    func testAnAbandonedSessionEndsAtItsLastReading() {
        let hub = makeHub()
        stream(hub, seconds: 600, source: band)
        let last = now
        now = now.addingTimeInterval(11 * 60)
        XCTAssertFalse(hub.sessionActive)
        hub.endSessionIfAbandoned()
        XCTAssertNil(hub.sessionStartedAt)
        XCTAssertEqual(hub.finished?.end, last)
        stream(hub, seconds: 10, source: band)
        XCTAssertEqual(hub.sessionStartedAt, last.addingTimeInterval(11 * 60 + 5), "Coming back later is a new session.")
    }

    func testALateEndedMessageCannotStopTheNextSession() {
        let hub = makeHub()
        let firstEnd = now
        hub.handle(.started(at: now.addingTimeInterval(-600)))
        hub.handle(.ended(at: firstEnd))
        now = now.addingTimeInterval(60)
        hub.handle(.started(at: now))
        stream(hub, seconds: 30)
        hub.handle(.ended(at: firstEnd))
        XCTAssertTrue(hub.sessionActive)
    }

    func testALateStartedMessageCannotReviveAnEndedSession() {
        let hub = makeHub()
        let start = now
        hub.handle(.started(at: start))
        stream(hub, seconds: 120)
        hub.handle(.ended(at: now))
        hub.handle(.started(at: start))
        XCTAssertNil(hub.sessionStartedAt)
    }

    func testLastReadingsAfterEndDoNotReopenButAWatchThatKeepsGoingDoes() {
        let hub = makeHub()
        hub.handle(.started(at: now))
        stream(hub, seconds: 120)
        hub.endSession()
        stream(hub, seconds: 10)
        XCTAssertFalse(hub.sessionActive, "Readings already on their way.")
        stream(hub, seconds: 30)
        XCTAssertTrue(hub.sessionActive, "The Watch never got the stop, so the phone shows the truth.")
    }

    func testAMissedStartedMessageStillShowsTheSession() {
        let hub = makeHub()
        stream(hub, seconds: 5)
        XCTAssertTrue(hub.sessionActive)
        let start = now.addingTimeInterval(-8)
        hub.handle(.started(at: start))
        XCTAssertEqual(hub.sessionStartedAt, start, "The real start wins when it turns up.")
    }

    func testABacklogFromEarlierIsNotALiveSession() {
        let hub = makeHub()
        hub.handle(.sample(130, at: now.addingTimeInterval(-3600)))
        XCTAssertFalse(hub.sessionActive)
        XCTAssertEqual(hub.samples.count, 1)
    }

    func testAForceQuitMidSessionKeepsTheClock() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("hub-\(UUID()).json")
        defer { try? FileManager.default.removeItem(at: url) }
        let hub = makeHub(url)
        stream(hub, seconds: 300)
        hub.persist()
        let again = makeHub(url)
        XCTAssertEqual(again.sessionStartedAt, hub.sessionStartedAt)
        XCTAssertEqual(again.samples, hub.samples)
    }

    func testReadingsSavedByTheOlderVersionStillLoad() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("hub-\(UUID()).json")
        defer { try? FileManager.default.removeItem(at: url) }
        let old = [LiveHeartRateHub.Sample(bpm: 120, at: now.addingTimeInterval(-60), source: .watch)]
        try JSONEncoder().encode(old).write(to: url)
        XCTAssertEqual(makeHub(url).samples, old)
    }

    // MARK: Store

    func testPointsMoveWhileHealthIsStillAnswering() async {
        let world = World(start: Cal.date(2026, 1, 7, hour: 7))
        defer { world.tearDown() }
        await world.openApp()
        world.health.stall = true
        let refresh = Task { await world.openApp() }
        while !world.health.isStalled { await Task.yield() }

        await world.streamLive(minutes: 5, bpm: Effort.tempo)
        XCTAssertEqual(world.store.todayPoints, 10, accuracy: 0.3, "Live points don't wait for Health.")

        world.health.release()
        await refresh.value
        XCTAssertEqual(world.store.todayPoints, 10, accuracy: 0.3, "The slow answer doesn't undo or repeat them.")
        XCTAssertEqual(world.store.weekPoints, world.store.todayPoints, accuracy: 0.001)
    }

    func testPointsClimbBetweenReadingsAndNeverDrop() async {
        let world = World(start: Cal.date(2026, 1, 7, hour: 7))
        defer { world.tearDown() }
        await world.openApp()
        var seen: [Double] = []
        for second in 0..<60 {
            world.clock.now = world.clock.now.addingTimeInterval(1)
            if second % 6 == 0 { world.live.ingest(bpm: Effort.tempo, at: world.clock.now, source: .watch) }
            await world.store.refreshLive(modelContext: world.context)
            seen.append(world.store.todayPoints)
        }
        for (a, b) in zip(seen, seen.dropFirst()) { XCTAssertGreaterThan(b, a) }
        await world.openApp()
        XCTAssertGreaterThanOrEqual(world.store.todayPoints, seen.last!)
        XCTAssertEqual(world.store.todayPoints, 2, accuracy: 0.1)
    }

    func testAMorningWorkoutStaysCountedUnderAnEveningSession() async {
        let world = World(start: Cal.date(2026, 1, 7, hour: 7))
        defer { world.tearDown() }
        world.health.addWorkout(start: world.clock.now, minutes: 20, bpm: Effort.easy)
        world.moveClock(to: Cal.date(2026, 1, 7, hour: 18))
        await world.openApp()
        XCTAssertEqual(world.store.todayPoints, 20, accuracy: 0.1)
        await world.streamLive(minutes: 10, bpm: Effort.tempo)
        // 20 in the morning, 5 for the last morning reading (the cap on any gap), 20 tonight.
        XCTAssertEqual(world.store.todayPoints, 45, accuracy: 0.5)
    }

    func testReadingYesterdayDuringASessionDoesNotStretchItsLastReading() {
        let hub = makeHub()
        hub.ingest(bpm: 135, at: now, source: band)
        let last = now
        now = now.addingTimeInterval(20 * 60)
        stream(hub, seconds: 60, source: band)
        XCTAssertEqual(hub.readings(from: last, to: last.addingTimeInterval(600)).last?.end, last)
    }

    func testAWatchClockSlightlyAheadStillScores() {
        let hub = makeHub()
        stream(hub, seconds: 30)
        hub.ingest(bpm: 135, at: now.addingTimeInterval(2), source: .watch)
        now = now.addingTimeInterval(1)
        XCTAssertEqual(hub.readings(from: .distantPast, to: now).last?.end, now)
    }

    func testASessionAcrossSundayMidnightDoesNotCarryLastWeekIntoTheNew() async {
        // Saturday Jan 10, 2026, 23:50.
        let world = World(start: Cal.date(2026, 1, 9, hour: 7))
        defer { world.tearDown() }
        world.moveClock(to: Cal.date(2026, 1, 10, hour: 23, minute: 50))
        await world.openApp()
        await world.streamLive(minutes: 20, bpm: Effort.tempo)
        XCTAssertEqual(world.store.weekPoints, 20, accuracy: 1, "Only the ten minutes after midnight belong to the new week.")
        XCTAssertEqual(world.store.harbor.lifetimePoints, 40, accuracy: 1.5, "Nothing earned before midnight is lost.")
    }

    func testLiveProgressReachesDiskWithoutAFullRefresh() async {
        let world = World(start: Cal.date(2026, 1, 7, hour: 7))
        defer { world.tearDown() }
        await world.openApp()
        await world.streamLive(minutes: 10, bpm: Effort.tempo)
        world.store.saveLiveProgress(modelContext: world.context)
        world.relaunch()
        XCTAssertEqual(world.store.harbor.lifetimePoints, 20, accuracy: 0.5, "The harbor is whole at launch, before Health is read.")
    }

    // MARK: Warm-up

    func testWarmUpMovesFromTheFirstReadingAndStopsAtEasy() {
        let zones = HeartRateZones.compute(age: 34, gender: .woman, restingHeartRate: 60)
        let edge = zones.zone2.lowerBound
        var last = 0.0
        for bpm in stride(from: 66.0, to: edge - 1, by: 4) {
            let warm = LiveSessionSummary.warmUp(bpm: bpm, zones: zones)!
            XCTAssertGreaterThan(warm.fraction, last)
            XCTAssertEqual(Double(warm.bpmToGo), (edge - bpm).rounded(.up))
            last = warm.fraction
        }
        XCTAssertNil(LiveSessionSummary.warmUp(bpm: edge, zones: zones))
    }

    func testEarlyPointsShowTenthsAndNeverRoundUp() {
        XCTAssertEqual(LiveSessionSummary.pointsText(0), "+0.0")
        XCTAssertEqual(LiveSessionSummary.pointsText(0.39), "+0.3")
        XCTAssertEqual(LiveSessionSummary.pointsText(9.99), "+9.9")
        XCTAssertEqual(LiveSessionSummary.pointsText(12.9), "+12")
        XCTAssertEqual(LiveSessionSummary.clockText(seconds: 247), "4:07")
        XCTAssertEqual(LiveSessionSummary.clockText(seconds: 3847), "1:04:07")
    }

    func testTheWatchProfileSurvivesTheTrip() {
        let profile = WatchProfile(age: 34, gender: .woman, restingHeartRate: 58, weekPoints: 41, weekTarget: 90, weekEnds: now)
        XCTAssertEqual(WatchProfile(dictionary: profile.dictionary), profile)
        XCTAssertNil(WatchProfile(dictionary: ["kind": "sample"]))
    }
}
