import XCTest
@testable import Stoke

/// "I've been running for 20 minutes and the app shows nothing." Live heart rate from the Watch app or a Bluetooth
/// band must move points within seconds, whether or not Apple Health has synced, and must never count twice once
/// Health catches up.
@MainActor
final class LiveHeartRateTests: XCTestCase {
    var world: World!

    override func setUp() async throws {
        world = World(start: Cal.date(2026, 1, 7, hour: 7))
        await world.openApp()
    }

    override func tearDown() async throws {
        world.tearDown()
        world = nil
    }

    // MARK: - The real complaint

    func testTwentyMinutesOnTheStairmasterShowsUpWhileHealthHasNothingYet() async {
        await world.streamLive(minutes: 20, bpm: Effort.tempo)
        XCTAssertEqual(world.store.todayPoints, 40, accuracy: 0.5, "20 tempo minutes = 40 points, live.")
        XCTAssertEqual(world.store.weekPoints, 40, accuracy: 0.5)
        XCTAssertEqual(world.store.todayZoneMinutes["zone3"] ?? 0, 20, accuracy: 0.2)
    }

    func testPointsClimbEveryFewSecondsNotJustAtTheEnd() async {
        var seen: [Double] = []
        let start = world.clock.now
        for second in stride(from: 0, through: 180, by: 5) {
            world.clock.now = start.addingTimeInterval(TimeInterval(second))
            world.live.ingest(bpm: Effort.tempo, at: world.clock.now, source: .bluetooth(name: "Whoop"))
            if second % 15 == 0 {
                await world.store.refreshLive(modelContext: world.context)
                seen.append(world.store.todayPoints)
            }
        }
        XCTAssertEqual(seen.count, 13)
        for (earlier, later) in zip(seen, seen.dropFirst()) {
            XCTAssertGreaterThan(later, earlier, "Every 15 seconds of tempo adds points: \(seen)")
        }
        XCTAssertEqual(seen.last ?? 0, 6, accuracy: 0.3, "3 tempo minutes = 6 points")
    }

    func testWhenHealthLaterSyncsTheSameWorkoutItIsNotCountedTwice() async {
        let start = world.clock.now
        await world.streamLive(minutes: 30, bpm: Effort.tempo)
        let live = world.store.todayPoints

        // The Watch syncs its copy of the same session into Health: same timestamps, sparser.
        for second in stride(from: 0, through: 30 * 60, by: 5) {
            let t = start.addingTimeInterval(TimeInterval(second))
            world.health.readings.append(HeartRateReading(bpm: Effort.tempo, start: t, end: t))
        }
        world.clock.now = start.addingTimeInterval(45 * 60)
        await world.openApp()
        XCTAssertEqual(world.store.todayPoints, live, accuracy: 0.5)
        XCTAssertEqual(world.store.todayPoints, 60, accuracy: 0.5)
    }

    func testHealthSyncingWithSlightlyOffsetTimestampsStillDoesNotInflate() async {
        let start = world.clock.now
        await world.streamLive(minutes: 30, bpm: Effort.tempo, everySeconds: 1, tickSeconds: 30, source: .bluetooth(name: "Polar H10"))
        // Health has a Watch copy every ~5s, 2.5s out of phase with the band.
        for second in stride(from: 0, through: 30 * 60, by: 5) {
            let t = start.addingTimeInterval(TimeInterval(second) + 2.5)
            world.health.readings.append(HeartRateReading(bpm: Effort.tempo, start: t, end: t))
        }
        world.clock.now = start.addingTimeInterval(40 * 60)
        await world.openApp()
        XCTAssertEqual(world.store.todayPoints, 60, accuracy: 1.0, "Two devices on one wrist still earn one workout.")
    }

    func testLiveFillsTheGapWhileHealthOnlyHasTheFirstHalf() async {
        let start = world.clock.now
        // Health synced the first 10 minutes; the live stream covers all 20.
        world.health.addWorkout(start: start, minutes: 10, bpm: Effort.tempo)
        await world.streamLive(minutes: 20, bpm: Effort.tempo)
        XCTAssertEqual(world.store.todayPoints, 40, accuracy: 0.5)
    }

    func testLiveStillCountsWhenHealthCannotBeReadAtAll() async {
        world.health.readError = FakeHealth.Boom()
        await world.streamLive(minutes: 10, bpm: Effort.tempo)
        XCTAssertEqual(world.store.todayPoints, 20, accuracy: 0.5, "A locked or denied Health store doesn't erase a live session.")
    }

    func testALiveStreamClearsTheWatchPausedWarning() async {
        world.health.latestStepsDate = world.clock.now
        await world.openApp()
        XCTAssertNotNil(world.store.healthProblem)

        await world.streamLive(minutes: 2, bpm: Effort.easy)
        await world.openApp()
        XCTAssertNil(world.store.healthProblem, "Heart rate is arriving, so nothing is wrong with the Watch.")
    }

    func testLivePointsSurviveAForceQuit() async {
        await world.streamLive(minutes: 15, bpm: Effort.tempo)
        world.live.persist()
        world.relaunch()
        await world.openApp()
        XCTAssertEqual(world.store.todayPoints, 30, accuracy: 0.5)
    }

    func testHittingTheGoalLiveRaisesTheLandmarkImmediately() async {
        await world.openApp()
        XCTAssertEqual(world.store.harbor.landmarks.count, 0)
        XCTAssertNil(world.store.pendingLandmarkReveal)
        await world.streamLive(minutes: 52, bpm: Effort.tempo, everySeconds: 10, tickSeconds: 60)
        XCTAssertGreaterThanOrEqual(world.store.weekPoints, Double(world.store.periodTarget))
        XCTAssertEqual(world.store.harbor.landmarks.map(\.name), ["Watchtower"])
        XCTAssertEqual(world.store.pendingLandmarkReveal?.name, "Watchtower", "Home opens the reveal.")

        world.store.markLandmarksRevealed()
        XCTAssertNil(world.store.pendingLandmarkReveal)
        world.relaunch()
        await world.openApp()
        XCTAssertEqual(world.store.harbor.landmarks.count, 1)
        XCTAssertNil(world.store.pendingLandmarkReveal, "A landmark is revealed once, not on every launch.")
    }

    func testAStairmasterSessionLaysAPlankEveryThirtySeconds() async {
        // Tempo is 2 points a minute, so with Health silent the harbor gains a plank about every 30 seconds.
        await world.openApp()
        var planks: [Int] = []
        let start = world.clock.now
        for minute in 1...6 {
            let from = start.addingTimeInterval(TimeInterval((minute - 1) * 60))
            for second in stride(from: 0, to: 60, by: 5) {
                world.moveClock(to: from.addingTimeInterval(TimeInterval(second)))
                world.live.ingest(bpm: Effort.tempo, at: world.clock.now, source: .watch)
            }
            world.moveClock(to: from.addingTimeInterval(60))
            await world.store.refreshLive(modelContext: world.context)
            planks.append(world.store.harbor.planksLaid)
        }
        XCTAssertEqual(planks.count, 6)
        for (earlier, later) in zip(planks, planks.dropFirst()) {
            XCTAssertGreaterThanOrEqual(later - earlier, 2, "Every minute of tempo lays two planks: \(planks)")
        }
        XCTAssertEqual(world.store.harbor.planksLaid, 12, "Six tempo minutes, counted right up to now.")
        XCTAssertEqual(world.store.harbor.completedProjects.map(\.name), ["Fishing pier"])
    }

    // MARK: - Hub

    func testImplausibleAndFutureReadingsAreIgnored() {
        let hub = LiveHeartRateHub(storeURL: nil, clock: { Cal.date(2026, 1, 7, hour: 9) })
        let now = Cal.date(2026, 1, 7, hour: 9)
        hub.ingest(bpm: 0, at: now, source: .watch)
        hub.ingest(bpm: 255, at: now, source: .watch)
        hub.ingest(bpm: 120, at: now.addingTimeInterval(3600), source: .watch)
        XCTAssertTrue(hub.samples.isEmpty)
        hub.ingest(bpm: 120, at: now, source: .watch)
        XCTAssertEqual(hub.currentBpm, 120)
        XCTAssertEqual(hub.activeSource, .watch)
    }

    func testLateReadingsSlotInWithoutChangingTheCurrentNumber() {
        let now = Cal.date(2026, 1, 7, hour: 9)
        let hub = LiveHeartRateHub(storeURL: nil, clock: { now })
        hub.ingest(bpm: 140, at: now, source: .watch)
        hub.ingest(bpm: 110, at: now.addingTimeInterval(-10), source: .watch)
        XCTAssertEqual(hub.samples.map(\.bpm), [110, 140])
        XCTAssertEqual(hub.currentBpm, 140)
    }

    func testTheLiveBadgeGoesAwayWhenTheStreamStops() {
        var now = Cal.date(2026, 1, 7, hour: 9)
        let hub = LiveHeartRateHub(storeURL: nil, clock: { now })
        hub.ingest(bpm: 130, at: now, source: .bluetooth(name: "Garmin"))
        XCTAssertTrue(hub.isLive)
        now = now.addingTimeInterval(LiveHeartRateHub.liveWindow + 1)
        XCTAssertFalse(hub.isLive)
        XCTAssertNil(hub.currentBpm)
    }

    func testWatchMessagesStartAndEndASession() {
        let now = Cal.date(2026, 1, 7, hour: 9)
        let hub = LiveHeartRateHub(storeURL: nil, clock: { now })
        hub.handle(.started(at: now))
        XCTAssertTrue(hub.sessionActive)
        hub.handle(.sample(128, at: now))
        XCTAssertEqual(hub.currentBpm, 128)
        hub.handle(.ended(at: now))
        XCTAssertFalse(hub.sessionActive)
    }

    func testWatchMessagesRoundTripThroughBothTransports() {
        let message = LiveHeartRateMessage.sample(131, at: Date(timeIntervalSince1970: 1_800_000_000))
        XCTAssertEqual(LiveHeartRateMessage.decode(message.encoded()!), message)
        XCTAssertEqual(LiveHeartRateMessage(dictionary: message.dictionary), message)
        XCTAssertNil(LiveHeartRateMessage(dictionary: ["bpm": 120]))
    }

    // MARK: - Bluetooth packets

    func testEightBitHeartRate() {
        XCTAssertEqual(HeartRateMeasurement.bpm(from: Data([0x00, 72])), 72)
    }

    func testSixteenBitHeartRate() {
        XCTAssertEqual(HeartRateMeasurement.bpm(from: Data([0x01, 0x2C, 0x01])), 300)
        XCTAssertEqual(HeartRateMeasurement.bpm(from: Data([0x01, 150, 0x00])), 150)
    }

    func testABandThatLostSkinContactReportsNothing() {
        // Contact supported (bit 2), not detected (bit 1 clear).
        XCTAssertNil(HeartRateMeasurement.bpm(from: Data([0b100, 90])))
        // Contact supported and detected.
        XCTAssertEqual(HeartRateMeasurement.bpm(from: Data([0b110, 90])), 90)
    }

    func testMalformedPacketsAreIgnored() {
        XCTAssertNil(HeartRateMeasurement.bpm(from: Data()))
        XCTAssertNil(HeartRateMeasurement.bpm(from: Data([0x00])))
        XCTAssertNil(HeartRateMeasurement.bpm(from: Data([0x01, 0x50])))
        XCTAssertNil(HeartRateMeasurement.bpm(from: Data([0x00, 0x00])))
    }

    func testPacketsWithEnergyAndRRIntervalsStillParse() {
        // Flags: 16-bit HR, contact ok, energy expended present, RR present.
        let packet = Data([0b0001_1111, 0x8C, 0x00, 0x10, 0x00, 0x20, 0x03])
        XCTAssertEqual(HeartRateMeasurement.bpm(from: packet), 140)
    }
}
