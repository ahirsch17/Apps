import HealthKit
import XCTest
@testable import Stoke

/// What Garmin, Whoop and Hume leave in Apple Health, scored. Each sends something different, and none of it looks like
/// an Apple Watch.
@MainActor
final class BandHealthDataTests: XCTestCase {
    private let zones = HeartRateZones.compute(age: 30, gender: .woman)
    private let start = Cal.date(2026, 1, 7, hour: 9)
    private var day: Range<Date> { Cal.cal.startOfDay(for: start)..<Cal.addDays(1, to: Cal.cal.startOfDay(for: start)) }

    private func at(_ minutes: Double) -> Date { start.addingTimeInterval(minutes * 60) }
    private func reading(_ bpm: Double, _ minutes: Double) -> HeartRateReading { HeartRateReading(bpm: bpm, start: at(minutes), end: at(minutes)) }
    private func workout(_ from: Double = 0, _ to: Double) -> StrengthSession { StrengthSession(start: at(from), end: at(to)) }
    private func points(_ readings: [HeartRateReading], cardio: [StrengthSession] = [], lifts: [StrengthSession] = []) -> Double {
        DayScore.make(DayInputs(readings: readings, strength: lifts, cardio: cardio), from: day.lowerBound, to: day.upperBound, zones: zones).points
    }

    // MARK: Garmin: a workout with only its highest and lowest heart rate

    func testAGarminRunCountsLikeTheRunItWasWhereverItsTwoNumbersLand() {
        // An hour averaging tempo is worth 120.
        let placements: [String: [HeartRateReading]] = [
            "both at the start": [reading(95, 0), reading(155, 0)],
            "both at the end": [reading(95, 60), reading(155, 60)],
            "low then high": [reading(95, 0), reading(155, 60)],
            "high then low": [reading(155, 0), reading(95, 60)],
            "in the middle": [reading(155, 20), reading(95, 40)],
        ]
        for (name, pair) in placements {
            let quiet = [reading(62, -30), reading(65, 90)]
            XCTAssertEqual(points(pair + quiet, cardio: [workout(0, 60)]), 120, accuracy: 16, name)
        }
    }

    func testAnEasyGarminWalkIsNotScoredLikeARun() {
        let walk = points([reading(80, 0), reading(112, 45)], cardio: [workout(0, 45)])
        let run = points([reading(95, 0), reading(160, 45)], cardio: [workout(0, 45)])
        XCTAssertEqual(walk, 45, accuracy: 2, "An easy walk earns about a point a minute.")
        XCTAssertGreaterThan(run, walk * 1.8)
    }

    func testAGarminWorkoutWithNoHeartRateStillCounts() {
        XCTAssertEqual(points([], cardio: [workout(0, 40)]), 40, accuracy: 0.01)
    }

    func testAnEstimateNeverBeatsRealHeartRate() {
        // Followed live, then Garmin's two numbers arrive as well.
        let live = (0...60).map { reading(Effort.easy, Double($0)) }
        let before = points(live, cardio: [workout(0, 60)])
        let after = points(live + [reading(95, 0), reading(160, 60)], cardio: [workout(0, 60)])
        XCTAssertEqual(before, 60, accuracy: 1)
        XCTAssertEqual(after, before, accuracy: 16, "Only the odd high reading adds anything.")
    }

    func testAFourHourGarminRideStopsGrowing() {
        XCTAssertLessThanOrEqual(points([reading(95, 0), reading(170, 240)], cardio: [workout(0, 240)]), 256)
    }

    // MARK: Whoop: full heart rate during workouts, and doubles

    func testAWhoopWorkoutScoresItsHeartRateOnce() {
        let heart = stride(from: 0.0, through: 45, by: 0.25).map { reading(Effort.tempo, $0) }
        let alone = points(heart)
        XCTAssertEqual(alone, 90, accuracy: 0.5)
        XCTAssertEqual(points(heart, cardio: [workout(0, 45)]), alone, accuracy: 0.01)
        XCTAssertEqual(points(heart, lifts: [workout(0, 45)]), alone, accuracy: 0.01)
        XCTAssertEqual(points(heart, cardio: [workout(0, 45), workout(1, 46)], lifts: [workout(0, 45)]), alone, accuracy: 0.5)
        XCTAssertEqual(points(heart + heart, cardio: [workout(0, 45)]), alone, accuracy: 0.5, "The same heart rate from two apps.")
    }

    func testOneWorkoutLoggedAsTwoThingsPaysOnlyTheLarger() {
        let lift = points([], lifts: [workout(0, 40)])
        let cardio = points([], cardio: [workout(0, 40)])
        XCTAssertEqual(points([], cardio: [workout(0, 40)], lifts: [workout(0, 40)]), max(lift, cardio), accuracy: 0.01)
        // Back to back, both count.
        XCTAssertEqual(points([], cardio: [workout(40, 80)], lifts: [workout(0, 40)]), lift + cardio, accuracy: 0.01)
    }

    func testLiveBroadcastThenTheSameWorkoutInHealthCountsOnce() async {
        let world = World(start: Cal.date(2026, 1, 7, hour: 9))
        defer { world.tearDown() }
        let began = world.clock.now
        await world.openApp()
        await world.streamLive(minutes: 30, bpm: Effort.tempo, everySeconds: 2, tickSeconds: 30, source: .bluetooth(name: "WHOOP 4C"))
        let shown = world.store.todayPoints
        XCTAssertEqual(shown, 60, accuracy: 1.5)
        for second in stride(from: 0, through: 1800, by: 6) {
            let t = began.addingTimeInterval(Double(second) + 0.7)
            world.health.readings.append(HeartRateReading(bpm: Effort.tempo, start: t, end: t))
        }
        world.health.cardioWorkouts = [StrengthSession(start: began, end: world.clock.now)]
        world.clock.now = world.clock.now.addingTimeInterval(3600)
        await world.openApp()
        XCTAssertEqual(world.store.todayPoints, shown, accuracy: 1.5)
    }

    // MARK: Hume: heart rate now and then, no workouts

    func testAHumeRunCountsHoweverOftenItSavesHeartRate() {
        // 45 minutes at tempo is worth 90 when the readings are a continuous stream.
        for every in [1.0, 2] {
            let heart = stride(from: 0.0, through: 45, by: every).map { reading(Effort.tempo, $0) } + [reading(65, 45 + every)]
            let earned = points([reading(65, -every)] + heart)
            XCTAssertGreaterThan(earned, 60, "Every \(every) min")
            XCTAssertLessThanOrEqual(earned, 101, "Every \(every) min")
        }
        // Checks several minutes apart count for a minute each. The recorded workout supplies the rest.
        for every in [5.0, 8, 10, 15] {
            let heart = stride(from: 0.0, through: 45, by: every).map { reading(Effort.tempo, $0) } + [reading(65, 45 + every)]
            let earned = points([reading(65, -every)] + heart, cardio: [workout(0, 45)])
            XCTAssertEqual(earned, 90, accuracy: 8, "Every \(every) min, with the workout")
        }
    }

    /// Whatever the spacing, a band never pays more than the effort plus one reading's worth either side.
    func testSparseReadingsNeverInventEffort() {
        for seed in 1...300 {
            var rng = SeededRNG(seed: UInt64(seed))
            let length = Double.random(in: 5...90, using: &rng), every = Double.random(in: 0.5...30, using: &rng)
            let phase = Double.random(in: 0..<every, using: &rng)
            let heart = stride(from: phase - 60, through: 200, by: every).map { reading($0 >= 0 && $0 <= length ? Effort.brisk : 64, $0) }
            let earned = points(heart)
            XCTAssertLessThanOrEqual(earned, (length + HeartRateScoring.maxSampleMinutes) * 3 + 0.01, "Seed \(seed): \(length) min, every \(every)")
            if every <= 2 { XCTAssertGreaterThanOrEqual(earned, (length - 2 * every) * 3 - 0.01, "Seed \(seed): \(length) min, every \(every)") }
        }
    }

    func testADayAtRestEarnsNothing() {
        for every in [1.0, 5, 10, 15, 30] {
            XCTAssertEqual(points(stride(from: -400.0, through: 700, by: every).map { reading(66, $0) }), 0, "Every \(every) min")
        }
    }

    // MARK: Which workouts count as what

    func testEverySportEarnsSomething() {
        let sports: [HKWorkoutActivityType] = [
            .running, .walking, .cycling, .swimming, .rowing, .hiking, .elliptical, .volleyball, .pickleball, .tennis,
            .basketball, .soccer, .downhillSkiing, .snowboarding, .crossCountrySkiing, .surfingSports, .climbing, .yoga, .cardioDance,
        ]
        for sport in sports { XCTAssertEqual(HealthKitService.kind(of: sport), .cardio, "Type \(sport.rawValue)") }
        for lift in [HKWorkoutActivityType.traditionalStrengthTraining, .functionalStrengthTraining, .coreTraining, .other] {
            XCTAssertEqual(HealthKitService.kind(of: lift), .lift)
        }
        for rest in [HKWorkoutActivityType.mindAndBody, .golf, .bowling, .preparationAndRecovery] {
            XCTAssertEqual(HealthKitService.kind(of: rest), .restful)
        }
    }

    // MARK: Who wrote it, and what help they get

    func testDevicesAreToldApart() {
        func who(_ source: String, _ bundle: String, _ product: String? = nil) -> HealthDevice? {
            HealthDevice.identify(source: source, bundleID: bundle, productType: product)
        }
        XCTAssertEqual(who("Connect", "com.garmin.connect.mobile", "iPhone17,1"), .garmin)
        XCTAssertEqual(who("WHOOP", "com.whoop.iphone"), .whoop)
        XCTAssertEqual(who("Hume Health", "com.humehealth.app"), .hume)
        XCTAssertEqual(who("Alex’s Apple Watch", "com.apple.health.1A2B", "Watch7,5"), .appleWatch)
        XCTAssertEqual(who("Stoke", "com.hirschengineering.stoke.watchkitapp", "Watch7,5"), .appleWatch)
        XCTAssertEqual(who("Oura", "com.ouraring.oura"), .other("Oura"))
        XCTAssertEqual(who("Humet", "com.example.humet"), .other("Humet"))
        XCTAssertNil(who("Health", "com.apple.Health", "iPhone17,1"), "Typed in by hand.")
        XCTAssertNil(who("", ""))
    }

    func testBandWearersAreNeverSentToFixAWatchTheyDontOwn() async {
        let now = Cal.date(2026, 1, 7, hour: 18)
        for device in [HealthDevice.garmin, .whoop, .hume, .other("Oura")] {
            for problem in [HealthProblem.stale(lastSample: now.addingTimeInterval(-3 * 86_400)), .heartRateQuiet(lastSample: nil, lastWorkout: now)] {
                let card = HealthAccessHelpCard(problem: problem, device: device)
                let help = ([card.message] + card.steps + [HealthHelpSheet.title(problem, device: device), HealthHelpSheet.explanation(problem, device: device),
                                                           HealthWarningBanner.headline(problem, device: device)]).joined(separator: " ")
                XCTAssertTrue(help.contains(device.name), "\(device.name): \(help)")
                XCTAssertFalse(help.contains("Watch"), "\(device.name): \(help)")
                XCTAssertFalse(help.contains("Low Power"), "\(device.name): \(help)")
            }

            let health = FakeHealth()
            health.device = device
            health.olderSampleDate = now.addingTimeInterval(-6 * 3600)
            let fine = await SetupCheck.run(health: health, now: now)
            XCTAssertEqual(fine.items.first { $0.id == "fresh" }?.status, .good, "\(device.name): six hours between syncs is normal.")
            health.olderSampleDate = now.addingTimeInterval(-3 * 86_400)
            let stale = await SetupCheck.run(health: health, now: now).items.first { $0.id == "fresh" }
            XCTAssertEqual(stale?.status, .problem)
            XCTAssertEqual(stale?.steps, device.syncSteps)
            XCTAssertEqual(fine.device, device)
        }
    }

    func testHomeKnowsWhatYouWear() async {
        let world = World(start: Cal.date(2026, 1, 7))
        defer { world.tearDown() }
        world.health.device = .garmin
        await world.playDay(.tempo(30))
        XCTAssertEqual(world.store.healthDevice, .garmin)
        XCTAssertNil(world.store.healthProblem)
        world.clock.now = Cal.addDays(3, to: world.clock.now)
        await world.openApp()
        XCTAssertNotNil(world.store.healthProblem)
    }
}
