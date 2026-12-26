import XCTest
@testable import Stoke

/// Heart-rate samples in, points out. Uses the same scoring function the app uses.
final class ScoringTests: XCTestCase {
    // 30-year-old woman, no resting heart rate: max HR 179.6, zones 107.8-125.7 / 125.7-143.7 / 143.7-161.6.
    let zones = HeartRateZones.compute(age: 30, gender: .woman)
    let t0 = Date(timeIntervalSince1970: 1_800_000_000)

    private func samples(_ bpm: Double, minutes: Int, startingAt start: Date? = nil) -> [HeartRateReading] {
        let begin = start ?? t0
        return (0...minutes).map {
            let t = begin.addingTimeInterval(Double($0) * 60)
            return HeartRateReading(bpm: bpm, start: t, end: t)
        }
    }

    func testEachEffortLevelEarnsItsRate() {
        XCTAssertEqual(zones.pointsPerMinute(for: Effort.easy), 1, accuracy: 0.001)
        XCTAssertEqual(zones.pointsPerMinute(for: Effort.tempo), 2, accuracy: 0.001)
        XCTAssertEqual(zones.pointsPerMinute(for: Effort.brisk), 3, accuracy: 0.001)
        XCTAssertEqual(zones.pointsPerMinute(for: Effort.veryHard), 3, accuracy: 0.001)
        XCTAssertEqual(zones.pointsPerMinute(for: Effort.glitch), 0, accuracy: 0.001)
        XCTAssertEqual(zones.pointsPerMinute(for: Effort.resting), 0, accuracy: 0.001)
    }

    func testRestingAndAbsurdHeartRatesEarnNothing() {
        XCTAssertEqual(zones.pointsPerMinute(for: 60), 0)
        XCTAssertEqual(zones.pointsPerMinute(for: 85), 0)
        XCTAssertEqual(zones.pointsPerMinute(for: 230), 0, "A bogus spike above any real max earns nothing.")
    }

    func testPointsNeverGoNegativeAndRatesNeverJumpAroundAZoneEdge() {
        var previous = zones.pointsPerMinute(for: 40)
        for bpm in stride(from: 40.0, through: 220.0, by: 0.5) {
            let rate = zones.pointsPerMinute(for: bpm)
            XCTAssertGreaterThanOrEqual(rate, 0)
            XCTAssertLessThanOrEqual(abs(rate - previous), 0.5, "Rate jumped at \(bpm) bpm; zone edges should blend smoothly.")
            previous = rate
        }
    }

    func testThirtyMinutesOfTempoIsSixtyPoints() {
        let result = HeartRateScoring.score(samples(Effort.tempo, minutes: 30), zones: zones)
        XCTAssertEqual(result.points, 60, accuracy: 0.001)
        XCTAssertEqual(result.zoneMinutes["zone3"] ?? 0, 30, accuracy: 0.001)
        XCTAssertEqual(result.sampleCount, 31)
    }

    func testAMixedWorkoutAddsEachSegment() {
        let easy = samples(Effort.easy, minutes: 9)                       // minutes 0...9 at easy
        let tempo = samples(Effort.tempo, minutes: 10, startingAt: t0.addingTimeInterval(10 * 60))
        let result = HeartRateScoring.score(easy + tempo, zones: zones)
        XCTAssertEqual(result.zoneMinutes["zone2"] ?? 0, 10, accuracy: 0.001)
        XCTAssertEqual(result.zoneMinutes["zone3"] ?? 0, 10, accuracy: 0.001)
        XCTAssertEqual(result.points, 10 * 1 + 10 * 2, accuracy: 0.001)
    }

    func testALoneSampleCannotClaimAnHourOfEffort() {
        // Two readings an hour apart: the first counts for at most 5 minutes, not 60.
        let a = HeartRateReading(bpm: Effort.tempo, start: t0, end: t0)
        let b = HeartRateReading(bpm: Effort.tempo, start: t0.addingTimeInterval(3600), end: t0.addingTimeInterval(3600))
        XCTAssertEqual(HeartRateScoring.score([a, b], zones: zones).points, 5 * 2, accuracy: 0.001)
    }

    func testNoSamplesIsZeroNotAnError() {
        let result = HeartRateScoring.score([], zones: zones)
        XCTAssertEqual(result.points, 0)
        XCTAssertEqual(result.sampleCount, 0)
    }

    func testSampleOrderDoesNotMatter() {
        let ordered = samples(Effort.tempo, minutes: 20)
        XCTAssertEqual(
            HeartRateScoring.score(ordered.reversed(), zones: zones).points,
            HeartRateScoring.score(ordered, zones: zones).points,
            accuracy: 0.001
        )
    }

    @MainActor
    func testAWorkoutAcrossMidnightIsSplitBetweenTheTwoDaysWithoutLosingOrDoublingMore_thanOneSampleGap() async {
        let health = FakeHealth()
        let midnight = Cal.cal.startOfDay(for: Cal.date(2026, 1, 8))
        health.addWorkout(start: midnight.addingTimeInterval(-10 * 60), minutes: 20, bpm: Effort.tempo)

        let before = try! await health.points(from: midnight.addingTimeInterval(-86400), to: midnight, zones: zones)
        let after = try! await health.points(from: midnight, to: midnight.addingTimeInterval(86400), zones: zones)
        // 20 real minutes at 2 pts/min = 40. We tolerate one sample gap (2 pts) lost at the cut, never a double count.
        XCTAssertLessThanOrEqual(before.points + after.points, 40.001)
        XCTAssertGreaterThanOrEqual(before.points + after.points, 38)
    }

    func testResilientToHighResolutionWatchSamples() {
        // Real watches report every few seconds. 30 minutes at 5-second spacing is still 60 points.
        let dense = (0...(30 * 12)).map { i -> HeartRateReading in
            let t = t0.addingTimeInterval(Double(i) * 5)
            return HeartRateReading(bpm: Effort.tempo, start: t, end: t)
        }
        XCTAssertEqual(HeartRateScoring.score(dense, zones: zones).points, 60, accuracy: 0.01)
    }

    func testMedianRestingHeartRate() {
        XCTAssertNil(HeartRateScoring.median([]))
        XCTAssertEqual(HeartRateScoring.median([60]), 60)
        XCTAssertEqual(HeartRateScoring.median([70, 60, 80]), 70)
        XCTAssertEqual(HeartRateScoring.median([60, 62, 64, 100]), 63)
    }

    func testResetingHeartRateReshapesTheZones() {
        let plain = HeartRateZones.compute(age: 30, gender: .woman)
        let reserve = HeartRateZones.compute(age: 30, gender: .woman, restingHeartRate: 60)
        XCTAssertEqual(plain.model, .maxHeartRatePercentEstimate)
        XCTAssertEqual(reserve.model, .heartRateReserve)
        XCTAssertNotEqual(plain.zone2.lowerBound, reserve.zone2.lowerBound)
        // An implausible resting rate (a sensor glitch) is ignored rather than distorting zones.
        XCTAssertEqual(HeartRateZones.compute(age: 30, gender: .woman, restingHeartRate: 20).model, .maxHeartRatePercentEstimate)
        XCTAssertEqual(HeartRateZones.compute(age: 30, gender: .woman, restingHeartRate: 150).model, .maxHeartRatePercentEstimate)
    }

    func testMultiDeviceHeartRateDoesNotDoubleCount() {
        let t0 = Date(timeIntervalSince1970: 1_700_000_000)
        let apple = HeartRateReading(bpm: 140, start: t0, end: t0.addingTimeInterval(5))
        let garmin = HeartRateReading(bpm: 140, start: t0.addingTimeInterval(0.5), end: t0.addingTimeInterval(5))
        let later = HeartRateReading(bpm: 138, start: t0.addingTimeInterval(60), end: t0.addingTimeInterval(65))
        let one = HeartRateScoring.score([apple, later], zones: zones)
        let both = HeartRateScoring.score([apple, garmin, later], zones: zones)
        // Near-duplicate Garmin sample collapses; wall-clock minutes stay the same.
        XCTAssertEqual(HeartRateScoring.dedupe([apple, garmin, later]).count, 2)
        XCTAssertEqual(both.points, one.points, accuracy: 0.01)
        let minutes: ([String: Double]) -> Double = { $0.values.reduce(0, +) }
        XCTAssertEqual(minutes(both.zoneMinutes), minutes(one.zoneMinutes), accuracy: 0.01)
    }
}
