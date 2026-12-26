import Foundation

/// A strength workout (weights, functional strength) as Apple Health records it.
struct StrengthSession: Equatable {
    let start: Date
    let end: Date
}

/// Where Stoke gets heart rate from. The real app uses `HealthKitService`; tests plug in a fake that plays
/// back weeks of workouts, so the same scoring, week-closing, and saving code runs without waiting weeks.
@MainActor
protocol HealthDataSource: AnyObject {
    func requestAuthorization() async throws
    /// Samples that overlap `from ..< to` (same rule HealthKit's default predicate uses).
    func heartRateReadings(from: Date, to: Date) async throws -> [HeartRateReading]
    /// Readings already in memory from a live stream. Never touches Health, so it's instant.
    func liveReadings(from: Date, to: Date) -> [HeartRateReading]
    func restingHeartRateReadings(from: Date, to: Date) async throws -> [Double]
    func enableBackgroundDeliveryForTrackedTypesIfPossible() async
    /// When the newest heart-rate sample in Health was recorded, however long ago. Nil if Health has none.
    func latestHeartRateSampleDate() async throws -> Date?
    /// When the newest resting-HR sample ended. Proves Watch→Phone sync even when continuous HR is sparse.
    func latestRestingHeartRateSampleDate() async throws -> Date?
    /// When the newest workout (any type) ended. Nil if Health has none Stoke can read.
    func latestWorkoutEndDate() async throws -> Date?
    /// Strength workouts that overlap `from ..< to`. Lifting keeps heart rate low between sets, so these
    /// get a minimum credit (see `StrengthCredit`).
    func strengthSessions(from: Date, to: Date) async throws -> [StrengthSession]
    /// Cardio / endurance workouts (run, cycle, swim, hike, …) for floor credit when live HR was thin.
    /// Watch, Garmin, Whoop, etc. all count once they land in Health.
    func cardioSessions(from: Date, to: Date) async throws -> [StrengthSession]
    /// Steps overlapping `from ..< to` (Watch + phone combined as Health sums them).
    func stepCount(from: Date, to: Date) async throws -> Double
    /// Apple Exercise ring minutes overlapping `from ..< to`.
    func exerciseMinutes(from: Date, to: Date) async throws -> Double
    /// Flights climbed overlapping `from ..< to` (stairs).
    func flightsClimbed(from: Date, to: Date) async throws -> Double
    /// When the newest step sample ended — proves the Watch is syncing even if HR is dead.
    func latestStepSampleDate() async throws -> Date?
}

/// Village extras from everyday movement. Feeds the shore (timber / stone) — never the week streak.
/// Week goal stays heart-rate + lifts only (see docs/STOKE_DESIGN.md §4).
enum MovementCredit {
    /// Steps → driftwood. Cap so a desk-to-fridge day doesn't bury a real workout week.
    static let woodPerThousandSteps = 2.5
    static let woodFromStepsCap = 14.0
    /// Stairs → cut stone for the dam / spillway.
    static let stonePerFlight = 1.2
    static let stoneFromStairsCap = 12.0
    /// Green-ring minutes → small mixed drip.
    static let woodPerExerciseMinute = 0.15
    static let stonePerExerciseMinute = 0.1
    static let exerciseWoodCap = 6.0
    static let exerciseStoneCap = 4.0

    /// Shore haul only. Does not return week points.
    static func haul(steps: Double, flights: Double, exerciseMinutes: Double) -> (wood: Double, stone: Double) {
        let stepWood = min(woodFromStepsCap, max(0, steps) / 1_000.0 * woodPerThousandSteps)
        let stairStone = min(stoneFromStairsCap, max(0, flights) * stonePerFlight)
        let exWood = min(exerciseWoodCap, max(0, exerciseMinutes) * woodPerExerciseMinute)
        let exStone = min(exerciseStoneCap, max(0, exerciseMinutes) * stonePerExerciseMinute)
        return (stepWood + exWood, stairStone + exStone)
    }
}

/// A real lifting session can leave heart rate in the easy zone or below even when it was hard work.
/// A recorded strength workout therefore counts for at least what the same time at an easy pace would,
/// and heart rate during it still counts if it earned more. Credit tops up the difference, so nothing counts twice.
enum StrengthCredit {
    /// Shorter sessions get nothing extra: this is for real workouts, not a quick set.
    /// 10 minutes matches Lift Day challenge floor so a short gym stop still moves the week ring.
    static let minimumMinutes = 10.0
    /// Credit stops growing here, so a very long session doesn't dwarf the rest of the week.
    static let creditedMinutesCap = 45.0
    /// The easy-pace rate.
    static let pointsPerMinute = 1.0

    /// Overlapping sessions merged into one (two apps can log the same lift) and clipped to `window`.
    static func merged(_ sessions: [StrengthSession], within window: Range<Date>) -> [StrengthSession] {
        let clipped = sessions
            .map { StrengthSession(start: max($0.start, window.lowerBound), end: min($0.end, window.upperBound)) }
            .filter { $0.end > $0.start }
            .sorted { $0.start < $1.start }
        var result: [StrengthSession] = []
        for session in clipped {
            if let last = result.last, session.start <= last.end {
                result[result.count - 1] = StrengthSession(start: last.start, end: max(last.end, session.end))
            } else {
                result.append(session)
            }
        }
        return result
    }

    /// Extra points for lifting sessions, and the session minutes they covered.
    static func credit(
        sessions: [StrengthSession],
        readings: [HeartRateReading],
        zones: HeartRateZones,
        window: Range<Date>
    ) -> (credit: Double, sessionMinutes: Double) {
        var credit = 0.0
        var sessionMinutes = 0.0
        let sorted = HeartRateScoring.dedupe(readings)
        for session in merged(sessions, within: window) {
            let minutes = session.end.timeIntervalSince(session.start) / 60
            guard minutes >= minimumMinutes else { continue }
            sessionMinutes += minutes
            let floor = min(minutes, creditedMinutesCap) * pointsPerMinute
            // Heart rate earned inside the session, timed against the full list so the last sample isn't cut short.
            var earned = 0.0
            for index in sorted.indices where sorted[index].start >= session.start && sorted[index].start < session.end {
                earned += zones.pointsPerMinute(for: sorted[index].bpm)
                    * HeartRateScoring.minutes(forSampleAt: index, in: sorted)
            }
            credit += max(0, floor - earned)
        }
        return (credit, sessionMinutes)
    }
}

/// When live HR never arrived (Low Power, missed sync, band wrote a workout without samples) but Health
/// still has a run/ride/swim from Watch, Garmin, Whoop, etc., floor the session so it isn't erased.
/// Same top-up rule as StrengthCredit: HR during the window still wins if it earned more.
enum CardioEffortCredit {
    static let minimumMinutes = 8.0
    static let creditedMinutesCap = 60.0
    /// Slightly under easy-zone continuous HR so floors never outpace a real HR stream of the same length.
    static let pointsPerMinute = 0.75

    static func credit(
        sessions: [StrengthSession],
        readings: [HeartRateReading],
        zones: HeartRateZones,
        window: Range<Date>
    ) -> (credit: Double, sessionMinutes: Double) {
        var credit = 0.0
        var sessionMinutes = 0.0
        let sorted = HeartRateScoring.dedupe(readings)
        for session in StrengthCredit.merged(sessions, within: window) {
            let minutes = session.end.timeIntervalSince(session.start) / 60
            guard minutes >= minimumMinutes else { continue }
            sessionMinutes += minutes
            let floor = min(minutes, creditedMinutesCap) * pointsPerMinute
            var earned = 0.0
            for index in sorted.indices where sorted[index].start >= session.start && sorted[index].start < session.end {
                earned += zones.pointsPerMinute(for: sorted[index].bpm)
                    * HeartRateScoring.minutes(forSampleAt: index, in: sorted)
            }
            credit += max(0, floor - earned)
        }
        return (credit, sessionMinutes)
    }
}

/// Everything a day is scored from, read once. Kept in memory for today so a live reading can be scored on the spot
/// without asking Health again.
struct DayInputs {
    var readings: [HeartRateReading] = []
    var strength: [StrengthSession] = []
    var cardio: [StrengthSession] = []
    var steps = 0.0
    var flights = 0.0
    var exercise = 0.0
}

struct DayScore {
    var points: Double
    var sampleCount: Int
    var zoneMinutes: [String: Double]
    var activity = HarborActivity()

    /// The one place a day becomes points. Full refreshes and live ticks both go through here, so they can't disagree.
    static func make(_ inputs: DayInputs, from start: Date, to end: Date, zones: HeartRateZones) -> DayScore {
        // Folded once here; folding again inside each step changes nothing and is quick on an already folded list.
        let readings = HeartRateScoring.dedupe(inputs.readings)
        let scored = HeartRateScoring.score(readings, zones: zones)
        var result = DayScore(points: scored.points, sampleCount: scored.sampleCount, zoneMinutes: scored.zoneMinutes)
        guard start < end else { return result }

        if !inputs.strength.isEmpty {
            let lift = StrengthCredit.credit(sessions: inputs.strength, readings: readings, zones: zones, window: start..<end)
            if lift.sessionMinutes > 0 {
                result.points += lift.credit
                result.zoneMinutes["lift"] = lift.sessionMinutes
                result.zoneMinutes["liftCredit"] = lift.credit
            }
        }
        // Cardio floors: a live HR gap must not discard a recorded run/ride sitting in Health.
        if !inputs.cardio.isEmpty {
            let floor = CardioEffortCredit.credit(sessions: inputs.cardio, readings: readings, zones: zones, window: start..<end)
            if floor.sessionMinutes > 0 {
                result.points += floor.credit
                result.zoneMinutes["cardio"] = floor.sessionMinutes
                result.zoneMinutes["cardioCredit"] = floor.credit
            }
        }
        // Steps / stairs / exercise feed the village haul only. Never week points.
        if inputs.steps > 0 || inputs.flights > 0 || inputs.exercise > 0 {
            result.zoneMinutes["steps"] = inputs.steps
            result.zoneMinutes["flights"] = inputs.flights
            result.zoneMinutes["exercise"] = inputs.exercise
            let haul = MovementCredit.haul(steps: inputs.steps, flights: inputs.flights, exerciseMinutes: inputs.exercise)
            result.zoneMinutes["stepWood"] = haul.wood
            result.zoneMinutes["stepStone"] = haul.stone
        }
        result.activity = HarborActivity.detect(readings: readings, strength: inputs.strength, zones: zones, window: start..<end)
        return result
    }
}

extension HealthDataSource {
    /// Nothing live unless the source has a stream (see `LiveMergedHealthSource`).
    func liveReadings(from start: Date, to end: Date) -> [HeartRateReading] { [] }

    /// Heart rate is required; everything else is a bonus on top, so if workouts or steps can't be read,
    /// heart rate still counts and the rest waits for the next successful read.
    func dayInputs(from start: Date, to end: Date) async throws -> DayInputs {
        var inputs = DayInputs(readings: try await heartRateReadings(from: start, to: end))
        guard start < end else { return inputs }
        inputs.strength = (try? await strengthSessions(from: start, to: end)) ?? []
        inputs.cardio = (try? await cardioSessions(from: start, to: end)) ?? []
        inputs.steps = (try? await stepCount(from: start, to: end)) ?? 0
        inputs.flights = (try? await flightsClimbed(from: start, to: end)) ?? 0
        inputs.exercise = (try? await exerciseMinutes(from: start, to: end)) ?? 0
        return inputs
    }

    func points(from start: Date, to end: Date, zones: HeartRateZones) async throws -> DayScore {
        DayScore.make(try await dayInputs(from: start, to: end), from: start, to: end, zones: zones)
    }

    /// Median resting heart rate across recent samples (usually from Apple Watch). Nil if none.
    func medianRestingHeartRateBpm(lookbackDays: Int = 28, now: Date = Date()) async throws -> Double? {
        guard let start = Calendar.current.date(byAdding: .day, value: -lookbackDays, to: now) else { return nil }
        return HeartRateScoring.median(try await restingHeartRateReadings(from: start, to: now))
    }

    /// Why workouts might not be showing up. Nil when heart rate is arriving normally, and also when Health
    /// can't be read at all: an error proves nothing, so it never raises a false alarm.
    func heartRateProblem(now: Date = Date()) async -> HealthProblem? {
        do {
            let latestHR = try await latestHeartRateSampleDate()
            let latestWorkout = try? await latestWorkoutEndDate()
            let latestResting = try? await latestRestingHeartRateSampleDate()
            let latestSteps = try? await latestStepSampleDate()
            return HealthProblem.judge(
                latestSample: latestHR,
                latestWorkout: latestWorkout,
                latestResting: latestResting,
                latestSteps: latestSteps,
                now: now
            )
        } catch {
            return nil
        }
    }
}

/// Stoke can see Health, or it can't, and the fix is different.
enum HealthProblem: Equatable {
    /// Health has heart rate, but the newest is old: the Watch isn't syncing to this iPhone.
    case stale(lastSample: Date)
    /// Stoke sees no heart rate at all: access is off, or Health has none.
    case nothingAtAll
    /// Continuous HR looks quiet, but Watch clearly synced (workout and/or resting HR) — lifts still count.
    case heartRateQuiet(lastSample: Date?, lastWorkout: Date?)
    /// Steps (and usually more) are arriving from the Watch, but background heart rate stopped.
    /// Opening the Heart Rate app forces one reading — Low Power Mode / Wrist Detection usually caused this.
    case watchHeartRatePaused(lastSample: Date?, latestSteps: Date)

    /// How long Health can go without any heart rate before it's worth mentioning. A worn, connected Watch records
    /// heart rate through the day, so a day and a half of silence means it isn't being worn or isn't syncing.
    static let quietLimit: TimeInterval = 36 * 3600
    /// Steps within this window prove the Watch→Phone pipe works.
    static let stepsFreshLimit: TimeInterval = 24 * 3600

    static func judge(latestSample: Date?, now: Date) -> HealthProblem? {
        judge(latestSample: latestSample, latestWorkout: nil, latestResting: nil, latestSteps: nil, now: now)
    }

    static func judge(
        latestSample: Date?,
        latestWorkout: Date?,
        latestResting: Date? = nil,
        latestSteps: Date? = nil,
        now: Date
    ) -> HealthProblem? {
        let hrStale: Bool = {
            guard let latestSample else { return true }
            return now.timeIntervalSince(latestSample) > quietLimit
        }()
        let workoutFresh = latestWorkout.map { now.timeIntervalSince($0) <= quietLimit } ?? false
        let restingFresh = latestResting.map { now.timeIntervalSince($0) <= quietLimit } ?? false
        let stepsFresh = latestSteps.map { now.timeIntervalSince($0) <= stepsFreshLimit } ?? false

        // The smoking gun: Watch is clearly talking (steps), but HR samples stopped. Not a Stoke bug —
        // background heart rate on the Watch is paused (Low Power Mode is the usual culprit).
        if (latestSample == nil || hrStale), let latestSteps, stepsFresh {
            return .watchHeartRatePaused(lastSample: latestSample, latestSteps: latestSteps)
        }

        // Watch→Phone pipe is alive via resting HR / workouts.
        if workoutFresh || restingFresh {
            if latestSample == nil || hrStale {
                return .heartRateQuiet(lastSample: latestSample, lastWorkout: latestWorkout)
            }
            return nil
        }
        guard let latestSample else { return .nothingAtAll }
        return hrStale ? .stale(lastSample: latestSample) : nil
    }
}
