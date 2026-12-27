import XCTest
@testable import Stoke

/// Live heart rate from a Garmin, Whoop, Polar or chest strap, through everything Bluetooth does to a workout.
@MainActor
final class BandConnectionTests: XCTestCase {
    private let garmin = SimBand("Forerunner 265")
    private let whoop = SimBand("WHOOP 4C")

    private func world(_ bands: SimBand..., file: StaticString = #filePath, line: UInt = #line) -> BandWorld {
        let world = BandWorld()
        world.radio.bands = bands
        addTeardownBlock { @MainActor in
            XCTAssertEqual(world.radio.ignoredCalls, [], "Asked Bluetooth for something while it was off.", file: file, line: line)
            world.tearDown()
        }
        return world
    }

    // MARK: Pairing

    func testPickingABandStreamsItAndStartsAWorkoutWhateverYourHeartRate() {
        let w = world(garmin, whoop)
        garmin.bpm = 72
        w.monitor.startScanning()
        w.pass(3)
        XCTAssertEqual(Set(w.monitor.discovered.map(\.name)), ["Forerunner 265", "WHOOP 4C"])
        w.pair(garmin)
        XCTAssertEqual(w.monitor.state, .streaming("Forerunner 265"))
        XCTAssertEqual(w.hub.currentBpm, 72)
        XCTAssertTrue(w.hub.sessionActive, "You asked for it, so it starts at once.")
        XCTAssertEqual(w.radio.connected, [garmin.id])
        XCTAssertFalse(w.radio.isScanning, "Looking for bands drains the battery.")
    }

    func testSomeoneWithoutABandIsNeverAskedForBluetooth() {
        let w = world()
        w.monitor.resumeIfRemembered()
        w.pass(5)
        XCTAssertFalse(w.radio.started)
    }

    func testABandNamedLateIsStillShownByName() {
        let w = world()
        w.monitor.startScanning()
        w.pass(1)
        w.radio.onEvent?(.found(garmin.id, name: nil, rssi: -60))
        XCTAssertEqual(w.monitor.discovered.map(\.name), ["Heart-rate band"])
        w.radio.onEvent?(.found(garmin.id, name: garmin.name, rssi: -50))
        w.radio.onEvent?(.found(garmin.id, name: nil, rssi: -50))
        XCTAssertEqual(w.monitor.discovered.map(\.name), ["Forerunner 265"], "One band, one row.")
    }

    // MARK: Permission and power

    func testBluetoothDeniedThenAllowed() {
        let w = world(garmin)
        w.radio.setPower(.unauthorized)
        w.monitor.startScanning()
        w.pass(2)
        XCTAssertEqual(w.monitor.state, .unauthorized)
        w.radio.setPower(.on)
        w.pass(3)
        XCTAssertEqual(w.monitor.discovered.map(\.id), [garmin.id], "The open picker carries on by itself.")
    }

    func testBluetoothOffAndOnMidWorkoutKeepsTheWorkout() {
        let w = world(garmin)
        w.pair(garmin)
        w.pass(120)
        let began = w.hub.sessionStartedAt
        w.radio.setPower(.off)
        w.pass(60)
        XCTAssertEqual(w.monitor.state, .off)
        w.radio.setPower(.on)
        w.pass(5)
        XCTAssertEqual(w.monitor.state, .streaming("Forerunner 265"))
        XCTAssertEqual(w.hub.sessionStartedAt, began)
    }

    // MARK: Dropouts

    func testWalkingAwayAndBackKeepsTheWorkout() {
        let w = world(garmin)
        w.pair(garmin)
        w.pass(60)
        let began = w.hub.sessionStartedAt
        garmin.inRange = false
        w.pass(5 * 60)
        XCTAssertEqual(w.monitor.state, .waitingForBand("Forerunner 265"))
        XCTAssertTrue(w.hub.sessionActive)
        XCTAssertNil(w.hub.currentBpm, "An old number must not look live.")
        garmin.inRange = true
        w.pass(5)
        XCTAssertEqual(w.monitor.state, .streaming("Forerunner 265"))
        XCTAssertEqual(w.hub.sessionStartedAt, began)
    }

    func testABandGoneForGoodEndsTheWorkoutAtItsLastReading() {
        let w = world(garmin)
        w.pair(garmin)
        w.pass(10 * 60)
        let last = w.hub.latest!.at
        garmin.inRange = false
        w.pass(12 * 60)
        XCTAssertFalse(w.hub.sessionActive)
        XCTAssertEqual(w.hub.finished!.end.timeIntervalSince(last), 0, accuracy: 2)
    }

    func testABandThatKeepsHangingUpIsAskedLessAndLess() {
        let w = world(garmin)
        w.pair(garmin)
        garmin.hangsUp = true
        garmin.inRange = false
        w.pass(3)
        garmin.inRange = true
        let before = w.radio.connectCalls
        w.pass(10 * 60)
        XCTAssertLessThan(w.radio.connectCalls - before, 30)
        XCTAssertGreaterThan(w.radio.connectCalls - before, 10, "But never given up on.")
        garmin.hangsUp = false
        w.pass(35)
        XCTAssertEqual(w.monitor.state, .streaming("Forerunner 265"))
    }

    // MARK: Connected but silent

    func testBroadcastTurnedOffSaysSoAndPicksUpAgainByItself() {
        let w = world(whoop)
        w.pair(whoop)
        whoop.broadcasting = false
        w.pass(35)
        XCTAssertEqual(w.monitor.state, .notBroadcasting("WHOOP 4C"))
        XCTAssertFalse(w.monitor.isStreaming)
        whoop.broadcasting = true
        w.pass(20)
        XCTAssertEqual(w.monitor.state, .streaming("WHOOP 4C"))
    }

    func testTryAgainOnASilentBandAsksItRatherThanStartingOver() {
        let w = world(whoop)
        w.pair(whoop)
        whoop.broadcasting = false
        w.pass(35)
        let calls = w.radio.connectCalls
        whoop.broadcasting = true
        w.monitor.reconnect()
        w.pass(3)
        XCTAssertEqual(w.monitor.state, .streaming("WHOOP 4C"))
        XCTAssertEqual(w.radio.connectCalls, calls)
    }

    func testALooseBandSaysSoAndItsReadingsDontCount() {
        let w = world(garmin)
        w.pair(garmin)
        garmin.skin = false
        let count = w.hub.samples.count
        w.pass(40)
        XCTAssertEqual(w.monitor.state, .noContact("Forerunner 265"))
        XCTAssertEqual(w.hub.samples.count, count)
        garmin.skin = true
        w.pass(1)
        XCTAssertEqual(w.monitor.state, .streaming("Forerunner 265"))
    }

    // MARK: More than one band

    func testSwitchingBandsLetsGoOfTheOldOne() {
        let w = world(garmin, whoop)
        w.pair(garmin)
        whoop.bpm = 150
        w.pair(whoop)
        w.pass(15)
        XCTAssertEqual(w.radio.connected, [whoop.id])
        XCTAssertEqual(w.monitor.state, .streaming("WHOOP 4C"))
        XCTAssertEqual(w.hub.currentBpm, 150)
        let count = w.hub.samples.count
        w.radio.onEvent?(.measurement(garmin.id, garmin.packet))
        w.radio.onEvent?(.disconnected(garmin.id))
        XCTAssertEqual(w.hub.samples.count, count, "A last word from the old band changes nothing.")
        XCTAssertEqual(w.monitor.state, .streaming("WHOOP 4C"))
    }

    func testClosingThePickerKeepsLookingForTheSavedBand() {
        let w = world(garmin)
        w.pair(garmin)
        garmin.inRange = false
        w.radio.remembered = []
        w.relaunch()
        w.radio.remembered = []
        w.pass(3)
        XCTAssertEqual(w.monitor.state, .waitingForBand("Forerunner 265"))
        w.monitor.startScanning()
        w.pass(3)
        w.monitor.stopScanning()
        XCTAssertTrue(w.radio.isScanning)
        garmin.inRange = true
        w.pass(5)
        XCTAssertEqual(w.monitor.state, .streaming("Forerunner 265"))
        XCTAssertFalse(w.radio.isScanning)
    }

    // MARK: Ending, forgetting, reopening

    func testEndMeansEndEvenIfTheAppIsReopenedOnTheWalkHome() {
        let w = world(garmin)
        w.pair(garmin)
        w.pass(10 * 60)
        w.hub.endSession()
        w.monitor.disconnect()
        w.pass(5)
        XCTAssertEqual(w.radio.connected, [])
        XCTAssertEqual(w.monitor.state, .idle)
        w.skip(20 * 60)
        w.relaunch()
        w.pass(5 * 60)
        XCTAssertFalse(w.hub.sessionActive)
        XCTAssertFalse(w.radio.started)
        // Asking for it again always works.
        w.monitor.reconnect()
        w.pass(5)
        XCTAssertEqual(w.monitor.state, .streaming("Forerunner 265"))
        XCTAssertTrue(w.hub.sessionActive)
    }

    func testTheNextDayItConnectsByItself() {
        let w = world(garmin)
        w.pair(garmin)
        w.monitor.disconnect()
        w.pass(2)
        w.skip(20 * 3600)
        w.relaunch()
        w.pass(5)
        XCTAssertEqual(w.monitor.state, .streaming("Forerunner 265"))
    }

    func testForgettingABandLeavesAWatchWorkoutAlone() {
        let w = world(garmin)
        w.pair(garmin)
        w.monitor.disconnect()
        w.hub.endSession()
        w.pass(30)
        w.hub.ingest(bpm: 140, at: w.now, source: .watch)
        XCTAssertTrue(w.hub.sessionActive)
        w.monitor.forget()
        w.pass(2)
        XCTAssertTrue(w.hub.sessionActive)
        XCTAssertFalse(w.monitor.hasSavedDevice)
    }

    func testForgettingAStreamingBandEndsItsWorkoutAndStaysForgotten() {
        let w = world(garmin)
        w.pair(garmin)
        w.monitor.forget()
        w.pass(3)
        XCTAssertFalse(w.hub.sessionActive)
        XCTAssertEqual(w.radio.connected, [])
        w.relaunch()
        w.pass(5)
        XCTAssertFalse(w.radio.started)
    }

    func testKilledMidWorkoutThenRestoredCarriesOn() {
        let w = world(garmin)
        w.pair(garmin)
        w.pass(5 * 60)
        let began = w.hub.sessionStartedAt
        for connected in [true, false] {
            w.skip(60)
            w.relaunch(restoring: [(garmin.id, connected)])
            w.pass(6)
            XCTAssertEqual(w.monitor.state, .streaming("Forerunner 265"), "Restored connected: \(connected)")
            XCTAssertEqual(w.hub.sessionStartedAt, began)
        }
    }

    func testABandNobodyWantsAnyMoreIsLetGoWhenIOSBringsItBack() {
        let w = world(garmin, whoop)
        w.pair(garmin)
        w.relaunch(restoring: [(whoop.id, true)])
        w.pass(6)
        XCTAssertEqual(w.radio.connected, [garmin.id])
        XCTAssertEqual(w.monitor.state, .streaming("Forerunner 265"))
    }

    // MARK: A band that broadcasts all day (Whoop)

    func testWearingAnAlwaysOnBandIsNotAWorkout() {
        let w = world(whoop)
        w.pair(whoop)
        w.monitor.disconnect()
        w.hub.endSession()
        w.skip(5 * 3600)
        whoop.bpm = 64
        w.relaunch()
        w.pass(10 * 60)
        XCTAssertEqual(w.monitor.state, .streaming("WHOOP 4C"))
        XCTAssertFalse(w.hub.sessionActive)
        whoop.bpm = 140
        w.pass(60)
        XCTAssertFalse(w.hub.sessionActive, "One flight of stairs isn't a workout either.")
        w.pass(90)
        XCTAssertTrue(w.hub.sessionActive)
        XCTAssertEqual(w.now.timeIntervalSince(w.hub.sessionStartedAt!), 150, accuracy: 5, "Counted from when the effort began.")
    }

    func testForgettingToPressEndStopsAfterHalfAnHourAtRest() {
        let w = world(whoop)
        w.pair(whoop)
        whoop.bpm = 145
        w.pass(20 * 60)
        whoop.bpm = 65
        w.pass(31 * 60)
        XCTAssertFalse(w.hub.sessionActive)
        XCTAssertEqual(w.hub.finished!.minutes, 20, accuracy: 1)
        w.pass(10 * 60)
        XCTAssertFalse(w.hub.sessionActive, "Still streaming, still resting.")
    }

    func testTwoDevicesAtOnceShowOneSteadyNumber() {
        let w = world(garmin)
        w.pair(garmin)
        var shown: Set<Int> = []
        for _ in 0..<60 {
            w.pass(1)
            w.hub.ingest(bpm: 90, at: w.now, source: .watch)
            shown.insert(w.hub.currentBpm!)
        }
        XCTAssertEqual(shown, [135], "It doesn't flick between the two.")
        garmin.inRange = false
        w.pass(12)
        w.hub.ingest(bpm: 90, at: w.now, source: .watch)
        XCTAssertEqual(w.hub.currentBpm, 90, "The other takes over once the first goes quiet.")
    }

    // MARK: Anything, in any order

    /// Hundreds of random hours: bands wander off, go quiet, hang up; Bluetooth goes off; the app is killed; people tap
    /// everything. Never two bands at once, and whenever the trouble stops the band you chose is streaming again.
    func testWhateverHappensItRecovers() {
        for seed in 1...150 {
            var rng = SeededRNG(seed: UInt64(seed))
            let bands = [SimBand("A"), SimBand("B")]
            let w = BandWorld()
            w.radio.bands = bands
            defer { w.tearDown() }
            w.pair(bands[0])
            var log: [String] = []
            for _ in 0..<40 {
                let band = bands.randomElement(using: &rng)!
                switch Int.random(in: 0..<13, using: &rng) {
                case 0: band.inRange.toggle(); log.append("range \(band.name) \(band.inRange)")
                case 1: band.broadcasting.toggle(); log.append("broadcast \(band.name) \(band.broadcasting)")
                case 2: band.hangsUp.toggle(); log.append("hangsUp \(band.name) \(band.hangsUp)")
                case 3: band.skin.toggle(); log.append("skin \(band.name) \(band.skin)")
                case 4: w.radio.setPower(.off); log.append("power off")
                case 5: w.radio.setPower(.on); log.append("power on")
                case 6: w.monitor.startScanning(); log.append("open picker")
                case 7: w.monitor.stopScanning(); log.append("close picker")
                case 8: w.monitor.disconnect(); w.hub.endSession(); log.append("end")
                case 9: w.monitor.reconnect(); log.append("reconnect")
                case 10: if let found = w.monitor.discovered.randomElement(using: &rng) { w.monitor.connect(found); log.append("pick \(found.name)") }
                case 11: w.radio.remembered = []; log.append("iOS forgets")
                default:
                    let held = w.radio.connected.map { ($0, true) } + w.radio.pending.map { ($0, false) }
                    w.relaunch(restoring: Bool.random(using: &rng) ? held : []); log.append("relaunch")
                }
                w.pass(Int.random(in: 0...40, using: &rng))
                XCTAssertLessThanOrEqual(w.radio.connected.count, 2, "Seed \(seed)")
            }
            for band in bands { band.inRange = true; band.broadcasting = true; band.hangsUp = false; band.skin = true }
            w.monitor.stopScanning()
            w.radio.setPower(.on)
            w.monitor.reconnect()
            w.pass(90)
            let trail = "Seed \(seed): \(log.suffix(12).joined(separator: ", "))"
            guard w.monitor.isStreaming, let name = w.monitor.savedDeviceName else {
                XCTFail("Not streaming but \(w.monitor.state). \(trail)"); continue
            }
            XCTAssertEqual(w.monitor.state, .streaming(name), trail)
            XCTAssertEqual(w.radio.connected.compactMap { id in bands.first { $0.id == id }?.name }, [name], "One band only. \(trail)")
            XCTAssertFalse(w.radio.isScanning, trail)
            XCTAssertTrue(w.hub.sessionActive, trail)
            XCTAssertEqual(w.radio.ignoredCalls, [], trail)
            XCTAssertTrue(zip(w.hub.samples, w.hub.samples.dropFirst()).allSatisfy { $0.at <= $1.at }, trail)
        }
    }
}
