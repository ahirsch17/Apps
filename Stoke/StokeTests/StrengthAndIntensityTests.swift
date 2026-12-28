import XCTest
@testable import Stoke

/// Harder minutes pay more, and a recorded lifting session is never worth nothing just because heart rate
/// stayed low between sets. Expected values are worked out by hand for the 30-year-old simulation profile.
@MainActor
final class StrengthAndIntensityTests: XCTestCase {
    var world: World!
    let zones = HeartRateZones.compute(age: 30, gender: .woman)

    override func setUp() async throws {
        world = World(start: Cal.date(2026, 1, 7))
    }

    override func tearDown() async throws {
        world.tearDown()
        world = nil
    }

    private let lunch = Cal.date(2026, 1, 7, hour: 12)

    private func openInTheEvening() async {
        world.moveClock(to: Cal.date(2026, 1, 7, hour: 20))
        await world.openApp()
    }

    // MARK: Intensity

    func testHarderMinutesNeverPayLessThanEasierOnes() {
        var previous = 0.0
        // From the warm-up band up to the sensor ceiling the rate may only go up or stay flat.
        for bpm in stride(from: 100.0, through: zones.ceilingBpm - 8, by: 0.5) {
            let rate = zones.pointsPerMinute(for: bpm)
            XCTAssertGreaterThanOrEqual(rate + 1e-9, previous, "Rate fell at \(bpm) bpm.")
            previous = rate
        }
    }

    func testTheTopRateIsThreeSoTheHardestIsNotAlwaysBest() {
        let top = stride(from: 40.0, through: 230.0, by: 0.5).map { zones.pointsPerMinute(for: $0) }.max() ?? 0
        XCTAssertEqual(top, 3, accuracy: 0.001)
    }

    func testTenMinutesOfSprintingNowBeatsTenMinutesOfEasy() {
        let sprint = HeartRateScoring.score(samples(Effort.veryHard, minutes: 10), zones: zones).points
        let easy = HeartRateScoring.score(samples(Effort.easy, minutes: 10), zones: zones).points
        XCTAssertEqual(sprint, 30, accuracy: 0.01)
        XCTAssertEqual(easy, 10, accuracy: 0.01)
    }

    func testVeryHardMinutesAreCounted() {
        let result = HeartRateScoring.score(samples(Effort.veryHard, minutes: 6), zones: zones)
        XCTAssertEqual(result.zoneMinutes["zone5"] ?? 0, 6, accuracy: 0.001)
    }

    func testTheRateFadesToZeroAtTheCeilingWithoutACliff() {
        let justUnder = zones.pointsPerMinute(for: zones.ceilingBpm - 0.5)
        XCTAssertLessThan(justUnder, 0.3)
        XCTAssertEqual(zones.pointsPerMinute(for: zones.ceilingBpm), 0, accuracy: 0.001)
        XCTAssertEqual(zones.pointsPerMinute(for: zones.ceilingBpm - 8), 3, accuracy: 0.001)
    }

    func testSensorGlitchesAboveTheCeilingEarnNothingAndCountAsNoZone() {
        let result = HeartRateScoring.score(samples(Effort.glitch, minutes: 10), zones: zones)
        XCTAssertEqual(result.points, 0, accuracy: 0.001)
        XCTAssertEqual(result.zoneMinutes["zone5"] ?? 0, 0, accuracy: 0.001)
    }

    private func samples(_ bpm: Double, minutes: Int) -> [HeartRateReading] {
        let t0 = Date(timeIntervalSince1970: 1_800_000_000)
        return (0...minutes).map {
            let t = t0.addingTimeInterval(Double($0) * 60)
            return HeartRateReading(bpm: bpm, start: t, end: t)
        }
    }

    // MARK: Strength credit

    func testALiftThatStayedUnderTheEasyZoneStillEarnsEasyCredit() async {
        world.health.addLift(start: lunch, minutes: 40, bpm: Effort.lifting)
        await openInTheEvening()
        XCTAssertEqual(world.store.todayPoints, 40, accuracy: 0.01, "40 min lifting = 40 pts, even with low heart rate.")
        XCTAssertEqual(world.store.todayZoneMinutes["lift"] ?? 0, 40, accuracy: 0.01)
    }

    func testCreditStopsAtFortyFiveMinutes() async {
        // Heart rate stayed at rest, so only the lift floor counts, and that floor stops at 45 minutes.
        world.health.addLift(start: lunch, minutes: 90, bpm: Effort.resting)
        await openInTheEvening()
        XCTAssertEqual(world.store.todayPoints, 45, accuracy: 0.01)
    }

    func testASessionUnderTenMinutesGetsNoCredit() async {
        world.health.addLift(start: lunch, minutes: 8, bpm: Effort.lifting)
        await openInTheEvening()
        // No lift floor under ten minutes. Heart rate that rose during the sets still counts.
        XCTAssertEqual(world.store.todayPoints, 8, accuracy: 0.2)
        XCTAssertNil(world.store.todayZoneMinutes["liftCredit"])
    }

    func testATenMinuteLiftStillCreditsTheWeek() async {
        world.health.addLift(start: lunch, minutes: 10, bpm: Effort.lifting)
        await openInTheEvening()
        XCTAssertEqual(world.store.todayPoints, 10, accuracy: 0.01)
    }

    func testHeartRateThatEarnedMoreIsNeverCountedTwice() async {
        // 40 minutes at tempo is worth 80 on its own; the workout record adds nothing on top.
        world.health.addLift(start: lunch, minutes: 40, bpm: Effort.tempo)
        await openInTheEvening()
        XCTAssertEqual(world.store.todayPoints, 80, accuracy: 0.01)
    }

    func testAnEasyPaceLiftIsNotDoubled() async {
        world.health.addLift(start: lunch, minutes: 30, bpm: Effort.easy)
        await openInTheEvening()
        XCTAssertEqual(world.store.todayPoints, 30, accuracy: 0.01)
    }

    func testHalfEasyHalfRestingTopsUpToTheFloor() async {
        // 20 min easy (20 pts) then 20 min resting (0): 40-minute session floor is 40, so credit is 20.
        world.health.addLift(start: lunch, minutes: 40, bpm: nil)
        for minute in 0..<20 {
            let t = lunch.addingTimeInterval(Double(minute) * 60)
            world.health.readings.append(HeartRateReading(bpm: Effort.easy, start: t, end: t))
        }
        for minute in 20...40 {
            let t = lunch.addingTimeInterval(Double(minute) * 60)
            world.health.readings.append(HeartRateReading(bpm: Effort.resting, start: t, end: t))
        }
        await openInTheEvening()
        XCTAssertEqual(world.store.todayPoints, 40, accuracy: 0.01)
    }

    func testTheSameLiftLoggedByTwoAppsCountsOnce() async {
        world.health.addLift(start: lunch, minutes: 40, bpm: Effort.lifting)
        world.health.strengthWorkouts.append(StrengthSession(start: lunch.addingTimeInterval(60), end: lunch.addingTimeInterval(41 * 60)))
        await openInTheEvening()
        XCTAssertEqual(world.store.todayPoints, 41, accuracy: 0.01, "One merged 41-minute session, not two.")
    }

    func testALiftWithNoHeartRateAtAllStillCounts() async {
        world.health.addLift(start: lunch, minutes: 30, bpm: nil)
        await openInTheEvening()
        XCTAssertEqual(world.store.todayPoints, 30, accuracy: 0.01)
    }

    func testAnUnreadableWorkoutListNeverBreaksHeartRateScoring() async {
        world.health.addWorkout(start: lunch, minutes: 30, bpm: Effort.tempo)
        world.health.strengthError = FakeHealth.Boom()
        await openInTheEvening()
        XCTAssertEqual(world.store.todayPoints, 60, accuracy: 0.01)
    }

    func testDeniedWorkoutAccessJustMeansNoCredit() async {
        // Health shows a denied type as "no workouts": heart rate alone still scores.
        world.health.addWorkout(start: lunch, minutes: 30, bpm: Effort.tempo)
        await openInTheEvening()
        XCTAssertEqual(world.store.todayPoints, 60, accuracy: 0.01)
        XCTAssertNil(world.store.todayZoneMinutes["lift"])
    }

    func testALiftPastMidnightIsSplitBetweenTheTwoDays() async {
        // 23:40 to 00:20: 20 minutes each side, both over the 15-minute minimum.
        world.health.addLift(start: Cal.date(2026, 1, 7, hour: 23, minute: 40), minutes: 40, bpm: nil)
        world.moveClock(to: Cal.date(2026, 1, 8, hour: 9))
        await world.openApp()
        let days = Dictionary(uniqueKeysWithValues: world.dayRecords().map { ($0.dayStart, $0.points) })
        XCTAssertEqual(days[Cal.cal.startOfDay(for: Cal.date(2026, 1, 7))] ?? -1, 20, accuracy: 0.01)
        XCTAssertEqual(days[Cal.cal.startOfDay(for: Cal.date(2026, 1, 8))] ?? -1, 20, accuracy: 0.01)
    }

    func testLiftingBuildsTheHarborLikeOtherHardWork() async {
        world.health.addLift(start: lunch, minutes: 30, bpm: Effort.lifting)
        await openInTheEvening()
        XCTAssertEqual(world.store.harbor.planksLaid, Int(world.store.weekPoints.rounded(.down)))
        XCTAssertGreaterThanOrEqual(world.store.harbor.planksLaid, 30)
    }

    func testAWeekOfLiftingAloneCanMeetAGoal() async {
        // Wed, Thu, Fri (all inside the first, prorated week): three 40-minute lifts at low heart rate = 120 pts.
        for day in [7, 8, 9] {
            world.health.addLift(start: Cal.date(2026, 1, day, hour: 12), minutes: 40, bpm: Effort.lifting)
        }
        world.moveClock(to: Cal.date(2026, 1, 9, hour: 20))
        await world.openApp()
        XCTAssertEqual(world.store.weekPoints, 120, accuracy: 0.01)
    }

    // MARK: Rules

    func testMergingClipsToTheWindowAndJoinsOverlaps() {
        let a = StrengthSession(start: lunch, end: lunch.addingTimeInterval(1800))
        let b = StrengthSession(start: lunch.addingTimeInterval(1200), end: lunch.addingTimeInterval(3600))
        let c = StrengthSession(start: lunch.addingTimeInterval(7200), end: lunch.addingTimeInterval(9000))
        let window = lunch.addingTimeInterval(300)..<lunch.addingTimeInterval(8000)
        let merged = StrengthCredit.merged([c, b, a], within: window)
        XCTAssertEqual(merged, [
            StrengthSession(start: lunch.addingTimeInterval(300), end: lunch.addingTimeInterval(3600)),
            StrengthSession(start: lunch.addingTimeInterval(7200), end: lunch.addingTimeInterval(8000)),
        ])
    }

    // MARK: Cardio Health backfill

    func testCardioWorkoutWithoutHRStillEarnsFloorCredit() async {
        // Live HR failed; Garmin/Whoop/Watch still wrote a 30-minute run into Health.
        let start = lunch
        world.health.cardioWorkouts = [
            StrengthSession(start: start, end: start.addingTimeInterval(30 * 60))
        ]
        await openInTheEvening()
        // 30 min × 1 point floor = 30
        XCTAssertEqual(world.store.todayPoints, 30, accuracy: 0.05)
    }

    func testCardioFloorDoesNotDoubleCountWhenHRAlreadyScored() {
        let start = lunch
        let end = start.addingTimeInterval(20 * 60)
        var readings: [HeartRateReading] = []
        for minute in 0..<20 {
            let t = start.addingTimeInterval(Double(minute) * 60)
            readings.append(HeartRateReading(bpm: 140, start: t, end: t.addingTimeInterval(60)))
        }
        let zones = HeartRateZones.compute(age: 30, gender: .woman, restingHeartRate: 60)
        let hr = HeartRateScoring.score(readings, zones: zones)
        let floor = CardioEffortCredit.credit(
            sessions: [StrengthSession(start: start, end: end)],
            readings: readings,
            zones: zones,
            window: start..<end
        )
        XCTAssertEqual(floor.credit, 0, accuracy: 0.01, "HR already above floor — no double count")
        XCTAssertGreaterThan(hr.points, 0)
    }
}
