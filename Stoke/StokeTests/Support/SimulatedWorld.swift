import Foundation
import SwiftData
import XCTest
@testable import Stoke

// MARK: - Fake Apple Health

/// Plays the part of Apple Health. Holds heart-rate samples you give it and answers queries the way
/// HealthKit does, and can also misbehave on demand: fail, come back empty, or refuse permission.
@MainActor
final class FakeHealth: HealthDataSource {
    var readings: [HeartRateReading] = []
    var resting: [Double] = []

    /// Every read throws (Health is locked, busy, or broken).
    var readError: Error?
    /// Reads succeed but find nothing (access revoked, or the Watch hasn't synced yet).
    var returnsNothing = false
    var authError: Error?
    /// Reads that start before this moment throw (an old week can't be read, recent days still can).
    var failReadsStartingBefore: Date?

    private(set) var queryCount = 0

    /// Health takes its time: the next heart-rate read waits until `release()`.
    var stall = false
    private var waiting: CheckedContinuation<Void, Never>?
    var isStalled: Bool { waiting != nil }
    func release() {
        waiting?.resume()
        waiting = nil
    }

    struct Boom: Error {}

    func requestAuthorization() async throws {
        if let authError { throw authError }
    }

    func heartRateReadings(from: Date, to: Date) async throws -> [HeartRateReading] {
        queryCount += 1
        if stall {
            stall = false
            await withCheckedContinuation { waiting = $0 }
        }
        if let readError { throw readError }
        if let cutoff = failReadsStartingBefore, from < cutoff { throw Boom() }
        if returnsNothing { return [] }
        return readings
            .filter { $0.end >= from && $0.start < to }
            .sorted { $0.start < $1.start }
    }

    func restingHeartRateReadings(from: Date, to: Date) async throws -> [Double] {
        if let readError { throw readError }
        if returnsNothing { return [] }
        return resting
    }

    func enableBackgroundDeliveryForTrackedTypesIfPossible() async {}

    /// Strength workouts Health knows about. Reading them can fail or be denied (then it's just empty).
    var strengthWorkouts: [StrengthSession] = []
    var strengthError: Error?

    func strengthSessions(from: Date, to: Date) async throws -> [StrengthSession] {
        if let strengthError { throw strengthError }
        if returnsNothing { return [] }
        return strengthWorkouts.filter { $0.end > from && $0.start < to }
    }

    /// Cardio workouts for Health backfill floors (runs / rides with thin or missing HR).
    var cardioWorkouts: [StrengthSession] = []

    func cardioSessions(from: Date, to: Date) async throws -> [StrengthSession] {
        if let strengthError { throw strengthError }
        if returnsNothing { return [] }
        return cardioWorkouts.filter { $0.end > from && $0.start < to }
    }

    /// A recorded lift: the workout itself, plus a heart-rate sample a minute at `bpm` (nil = Watch gave no heart rate).
    func addLift(start: Date, minutes: Int, bpm: Double?) {
        strengthWorkouts.append(StrengthSession(start: start, end: start.addingTimeInterval(Double(minutes) * 60)))
        if let bpm {
            for minute in 0...minutes {
                let t = start.addingTimeInterval(Double(minute) * 60)
                readings.append(HeartRateReading(bpm: bpm, start: t, end: t))
            }
        }
    }

    /// Health's newest heart-rate sample, whatever access Stoke has.
    var olderSampleDate: Date?
    func latestHeartRateSampleDate() async throws -> Date? {
        if let readError { throw readError }
        if let olderSampleDate { return olderSampleDate }
        return returnsNothing ? nil : readings.map(\.end).max()
    }

    func latestWorkoutEndDate() async throws -> Date? {
        if let readError { throw readError }
        if let strengthError { throw strengthError }
        if returnsNothing { return nil }
        let ends = strengthWorkouts.map(\.end) + cardioWorkouts.map(\.end)
        return ends.max()
    }

    var restingSampleDate: Date?
    func latestRestingHeartRateSampleDate() async throws -> Date? {
        if let readError { throw readError }
        if returnsNothing { return nil }
        if let restingSampleDate { return restingSampleDate }
        return nil
    }

    /// Steps / stairs credited for a calendar day start → village haul via MovementCredit.
    var stepsByDay: [Date: Double] = [:]
    var flightsByDay: [Date: Double] = [:]
    var exerciseByDay: [Date: Double] = [:]
    var latestStepsDate: Date?
    var device: HealthDevice?
    func latestHeartRateDevice() async -> HealthDevice? { device }

    func stepCount(from: Date, to: Date) async throws -> Double {
        if let readError { throw readError }
        if returnsNothing { return 0 }
        let day = Calendar.current.startOfDay(for: from)
        return stepsByDay[day] ?? 0
    }

    func flightsClimbed(from: Date, to: Date) async throws -> Double {
        if let readError { throw readError }
        if returnsNothing { return 0 }
        let day = Calendar.current.startOfDay(for: from)
        return flightsByDay[day] ?? 0
    }

    func exerciseMinutes(from: Date, to: Date) async throws -> Double {
        if let readError { throw readError }
        if returnsNothing { return 0 }
        let day = Calendar.current.startOfDay(for: from)
        return exerciseByDay[day] ?? 0
    }

    func latestStepSampleDate() async throws -> Date? {
        if let readError { throw readError }
        if returnsNothing { return nil }
        return latestStepsDate
    }

    /// An interval session: `reps` hard bursts of 2 minutes, each followed by 2 easy minutes, one sample every 30 s.
    func addIntervals(start: Date, reps: Int, hard: Double = Effort.brisk, easy: Double = Effort.easy) {
        for rep in 0..<reps {
            for half in 0..<8 {
                let t = start.addingTimeInterval(Double(rep * 240 + half * 30))
                readings.append(HeartRateReading(bpm: half < 4 ? hard : easy, start: t, end: t))
            }
        }
        let end = start.addingTimeInterval(Double(reps * 240))
        readings.append(HeartRateReading(bpm: easy, start: end, end: end))
    }

    /// A workout: one sample a minute at a steady heart rate, so it scores exactly `minutes` minutes.
    func addWorkout(start: Date, minutes: Int, bpm: Double) {
        for minute in 0...minutes {
            let t = start.addingTimeInterval(Double(minute) * 60)
            readings.append(HeartRateReading(bpm: bpm, start: t, end: t))
        }
    }
}

/// Heart rates that sit on the middle of each zone's plateau for a 30-year-old woman with no resting
/// heart rate on file (the profile every simulation uses): easy = 1 pt/min, tempo = 2, brisk = 3, very hard = 3.
enum Effort {
    static let easy = 117.0
    static let tempo = 135.0
    static let brisk = 152.0
    static let veryHard = 175.0
    /// Past the sensor ceiling (about 198 bpm for this profile): a glitch, worth nothing.
    static let glitch = 205.0
    /// Resting-ish: below the walk band, worth nothing.
    static let resting = 80.0
    /// What a lifting set between rests looks like: heart rate up, still under the easy zone.
    static let lifting = 100.0
}

// MARK: - Clock

@MainActor
final class SimClock {
    var now: Date
    init(_ start: Date) { now = start }
}

enum Cal {
    static var cal: Calendar { .current }

    static func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 7, minute: Int = 0) -> Date {
        cal.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    static func addDays(_ n: Int, to date: Date) -> Date {
        cal.date(byAdding: .day, value: n, to: date)!
    }

    static func at(hour: Int, on date: Date) -> Date {
        cal.date(bySettingHour: hour, minute: 0, second: 0, of: date)!
    }
}

// MARK: - The world

struct Session {
    let minutes: Int
    let bpm: Double
    static func tempo(_ minutes: Int) -> Session { Session(minutes: minutes, bpm: Effort.tempo) }
    static func easy(_ minutes: Int) -> Session { Session(minutes: minutes, bpm: Effort.easy) }
    static func brisk(_ minutes: Int) -> Session { Session(minutes: minutes, bpm: Effort.brisk) }
}

/// A phone, a watch, and a calendar, all under the test's control. The real `ProgramStore`, harbor,
/// and SwiftData code run against it unchanged. Nothing here reimplements app logic.
@MainActor
final class World {
    let health = FakeHealth()
    let clock: SimClock
    /// Live samples from the Watch app or a Bluetooth band, on the same simulated clock.
    private(set) var live: LiveHeartRateHub!
    let defaults: UserDefaults
    private let suiteName: String
    let directory: URL
    let storeURL: URL

    /// Flip to false to model a locked phone (Health data is encrypted, so the app can't read it).
    var phoneUnlocked = true

    private(set) var container: ModelContainer
    private(set) var store: ProgramStore!
    var context: ModelContext { container.mainContext }

    /// Starts on `start` (07:00 by default) with the app freshly installed and onboarded.
    /// `playerID` seeds chests. Worlds compared against each other share one, like the same person on two timelines.
    init(start: Date, weeklyTarget: Int = 100, onboard: Bool = true, playerID: String = "test-player",
         makeDefaults: (String) -> UserDefaults = { UserDefaults(suiteName: $0)! }) {
        suiteName = "stoke.tests.\(UUID().uuidString)"
        defaults = makeDefaults(suiteName)
        defaults.set(playerID, forKey: "family.myId")
        directory = FileManager.default.temporaryDirectory.appendingPathComponent(suiteName, isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        storeURL = directory.appendingPathComponent("Stoke.store")
        let simClock = SimClock(start)
        clock = simClock
        live = LiveHeartRateHub(storeURL: directory.appendingPathComponent("Live.json"), clock: { simClock.now })
        container = StokePersistence.makeContainer(storeURL: storeURL, backupsRoot: directory)
        store = makeStore()
        if onboard {
            store.completeOnboarding(age: 30, gender: .woman, activity: .sedentary, weeklyTarget: weeklyTarget)
        }
    }

    /// A copy of everything on disk right now, as if the app had just been killed. Open it with `init(killedAt:)`.
    struct DiskCopy {
        let directory: URL
        let settings: [String: Any]
        let now: Date
        let health: FakeHealth
    }

    func copyDisk() -> DiskCopy {
        let copy = FileManager.default.temporaryDirectory.appendingPathComponent("stoke.tests.copy.\(UUID().uuidString)", isDirectory: true)
        try? FileManager.default.copyItem(at: directory, to: copy)
        return DiskCopy(directory: copy, settings: defaults.persistentDomain(forName: suiteName) ?? [:], now: clock.now, health: health)
    }

    /// They all share one settings file, one at a time: a test opens hundreds of these, and the system only allows so many.
    init(killedAt copy: DiskCopy) {
        suiteName = "stoke.tests.killed"
        defaults = UserDefaults(suiteName: suiteName)!
        defaults.setPersistentDomain(copy.settings, forName: suiteName)
        directory = copy.directory
        storeURL = directory.appendingPathComponent("Stoke.store")
        let simClock = SimClock(copy.now)
        clock = simClock
        live = LiveHeartRateHub(storeURL: directory.appendingPathComponent("Live.json"), clock: { simClock.now })
        container = StokePersistence.makeContainer(storeURL: storeURL, backupsRoot: directory)
        health.readings = copy.health.readings
        health.strengthWorkouts = copy.health.strengthWorkouts
        health.cardioWorkouts = copy.health.cardioWorkouts
        store = makeStore()
    }

    /// Which build of the app the next launch runs.
    var appBuild = "1.0-1"

    private func makeStore() -> ProgramStore {
        ProgramStore(
            defaults: defaults,
            health: LiveMergedHealthSource(health: health, live: live),
            clock: { [clock] in clock.now },
            isProtectedDataAvailable: { [weak self] in self?.phoneUnlocked ?? true },
            sendsPaceNudges: false,
            vault: SaveVault(directory: directory.appendingPathComponent("Saves", isDirectory: true)),
            appBuild: appBuild
        )
    }

    /// Force-quit and reopen: new in-memory objects, same files on disk, same saved settings.
    func relaunch() {
        live = LiveHeartRateHub(storeURL: directory.appendingPathComponent("Live.json"), clock: { [clock] in clock.now })
        container = StokePersistence.makeContainer(storeURL: storeURL, backupsRoot: directory)
        store = makeStore()
    }

    func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        try? FileManager.default.removeItem(at: directory)
    }

    /// The app comes to the foreground (or Health wakes it in the background) and refreshes.
    func openApp() async {
        await store.refresh(modelContext: context)
    }

    /// A live session: one reading every `everySeconds` from the Watch app or a band, with the clock moving along.
    /// Health gets nothing, like a Watch that hasn't synced yet. Rescores live every `tickSeconds`.
    func streamLive(
        minutes: Int,
        bpm: Double,
        everySeconds: Int = 5,
        tickSeconds: Int = 3,
        source: LiveHeartRateSource = .watch
    ) async {
        let start = clock.now
        var lastTick = start
        for second in stride(from: 0, through: minutes * 60, by: everySeconds) {
            clock.now = start.addingTimeInterval(TimeInterval(second))
            live.ingest(bpm: bpm, at: clock.now, source: source)
            if clock.now.timeIntervalSince(lastTick) >= TimeInterval(tickSeconds) {
                await store.refreshLive(modelContext: context)
                lastTick = clock.now
            }
        }
        await store.refreshLive(modelContext: context)
    }

    /// Lives one day: an optional workout at 7:00, the app opened at 20:00, then on to 7:00 the next morning.
    func playDay(_ session: Session? = nil, openApp shouldOpen: Bool = true) async {
        let day = Cal.cal.startOfDay(for: clock.now)
        // A worn Watch records a background heart rate all day, even with no workout. This early-morning
        // reading scores 0 points but means Health has data for the day, like a real week does.
        let background = Cal.at(hour: 6, on: day)
        health.readings.append(HeartRateReading(bpm: 62, start: background, end: background))
        if let session {
            health.addWorkout(start: Cal.at(hour: 7, on: day), minutes: session.minutes, bpm: session.bpm)
        }
        if shouldOpen {
            clock.now = Cal.at(hour: 20, on: day)
            await openApp()
        }
        clock.now = Cal.at(hour: 7, on: Cal.addDays(1, to: day))
    }

    /// Plays seven consecutive days (Sunday first when you start on a Sunday), opening the app each day.
    func playWeek(_ sessions: [Session?], openApp shouldOpen: Bool = true) async {
        for session in sessions { await playDay(session, openApp: shouldOpen) }
    }

    func moveClock(to date: Date) { clock.now = date }

    // MARK: Reading state back

    func history() -> [WeekHistoryRecord] {
        let all = (try? context.fetch(FetchDescriptor<WeekHistoryRecord>())) ?? []
        return all.sorted { $0.endDate < $1.endDate }
    }

    func recaps() -> [WeekRecapRecord] {
        ((try? context.fetch(FetchDescriptor<WeekRecapRecord>())) ?? []).sorted { $0.endDate < $1.endDate }
    }

    func dayRecords() -> [DayPointsRecord] {
        ((try? context.fetch(FetchDescriptor<DayPointsRecord>())) ?? []).sorted { $0.dayStart < $1.dayStart }
    }

    /// Everything a user would be upset to lose, as plain values for comparing before/after.
    struct Snapshot: Equatable {
        struct Week: Equatable {
            let weekNumber: Int
            let periodTarget: Int
            let points: Int
            let met: Bool
            let dayCount: Int
            let greenDays: Int
            let endDay: TimeInterval
        }
        var weekNumber: Int
        var weeklyTarget: Int
        var streak: Int
        var bestStreak: Int
        var badgesEarned: Int
        var badgeTiles: Int
        var unlockedTiles: Int
        var weeks: [Week]
        /// Harbor: one landmark per goal week, planks from lifetime points, and what those planks built.
        var landmarks: Int
        var planks: Int
        var projects: Int
        var sharks: Int
        var fish: Int
        /// Chest ids earned and the collection they built, which must match however the app was opened.
        var chests: [String]
        var collection: [String: Int]
        var branchBuilds: [String]
    }

    func snapshot() -> Snapshot {
        Snapshot(
            weekNumber: store.weekNumber,
            weeklyTarget: store.weeklyTarget,
            streak: store.consecutiveWeeksMet,
            bestStreak: store.bestWeekStreak,
            badgesEarned: store.badgesEarned,
            badgeTiles: store.badgeTilesCompleted,
            unlockedTiles: store.unlockedTileActivities,
            weeks: history().map {
                .init(
                    weekNumber: $0.weekNumber, periodTarget: $0.periodTarget, points: Int($0.pointsEarned.rounded()),
                    met: $0.metTarget, dayCount: $0.dayCount, greenDays: $0.greenDayCount,
                    endDay: Cal.cal.startOfDay(for: $0.endDate).timeIntervalSince1970
                )
            },
            landmarks: store.harbor.landmarks.count,
            planks: store.harbor.planksLaid,
            projects: store.harbor.completedProjects.count,
            sharks: store.harbor.sharks,
            fish: store.harbor.fish,
            chests: store.harbor.chests.map(\.id),
            collection: store.harbor.collection.counts,
            branchBuilds: store.harbor.branchBuilds.map(\.id)
        )
    }
}

/// Small deterministic generator so a failing random simulation can be replayed from its seed.
struct SeededRNG: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed &+ 0x9E3779B97F4A7C15 }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}
