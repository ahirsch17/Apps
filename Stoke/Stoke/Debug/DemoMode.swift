#if DEBUG
import Foundation
import SwiftData

/// Debug-only launch arguments for looking at the app in the simulator without a Watch or Apple Health:
///
///     -stokeDemo                    use a fake Health with weeks of varied workouts, a throwaway store, and fresh settings
///     -demoWeeks 6                  how many weeks of history (default 5)
///     -demoFounder ranger           fisher | builder | ranger (omit to get the founder pick)
///     -demoLive                     stream fake live heart rate into LiveHeartRateHub every 2 s
///     -demoWarmUp                   with -demoLive: start near resting and climb, like the first minutes of a workout
///     -demoEndAfter 70              with -demoLive: end the session after this many seconds
///     -demoFastJog 60               with -demoLive: play an hour's jog at 20 times the speed
///     -demoHealthProblem            Watch heart rate looks paused (steps fresh, heart rate 40 h old)
///     -demoOnboarding               start at onboarding instead of an onboarded profile
///     -demoScreen harbor            harbor | chest | reveal | collection | healthHelp
///                                   | fortress (watch its newest level land)
///                                   | move (watch an older village move onto the street plan)
///     -demoLean 4                   the last this many weeks were thin ones, so the stores have run dry
///     -demoFortress 6               a fortress of at least this level, or with `-demoScreen fortress` the one that comes down
///     -demoThisWeek 30              adds this many tempo minutes earlier this week, for screenshots early in a week
///     -demoSeason spring            spring | summer | autumn | winter (default: today's)
///     -demoPick 2                   with -demoScreen choose: picks that build after a few seconds
///     -demoGallery animals          just the models: animals | features | features2 | wonders | wonders2
///     -demoShipwreck mid            a fresh start's first week: day1 | fire | mid | reveal | repair | week3 (founder defaults to fisher)
///
/// `-demoLive` also works without `-stokeDemo`, on top of real data.
enum DemoMode {
    static let arguments = CommandLine.arguments

    static var isActive: Bool { arguments.contains("-stokeDemo") }
    static var streamsLive: Bool { arguments.contains("-demoLive") }
    static var healthProblem: Bool { arguments.contains("-demoHealthProblem") }
    static var startsAtOnboarding: Bool { arguments.contains("-demoOnboarding") }
    static var screen: String? { value(after: "-demoScreen") }
    static var yaw: Float? { value(after: "-demoYaw").flatMap(Float.init) }
    static var distance: Float? { value(after: "-demoDistance").flatMap(Float.init) }
    /// Taps the island here, as fractions of the screen: "0.5,0.4".
    static var tapsVillager: Bool { value(after: "-demoTap") == "villager" }
    static var tap: CGPoint? {
        let parts = value(after: "-demoTap")?.split(separator: ",").compactMap { Double($0) } ?? []
        return parts.count == 2 ? CGPoint(x: parts[0], y: parts[1]) : nil
    }
    static var founder: HarborFounder? { value(after: "-demoFounder").flatMap(HarborFounder.init(rawValue:)) }
    static var weeks: Int { value(after: "-demoWeeks").flatMap(Int.init) ?? 5 }
    static var shipwreck: Shipwreck? { value(after: "-demoShipwreck").flatMap(Shipwreck.init(rawValue:)) }

    enum Shipwreck: String {
        /// Washed up this morning, nothing done yet.
        case day1
        /// Eight easy minutes today: the fire's lit.
        case fire
        /// Started Sunday, about 32 points in: lean-to up, raft frame on the sand.
        case mid
        /// Started Sunday, goal met: the raft sails.
        case reveal
        /// Two weeks on: the raft came home, week two was missed, a shark is circling and the lookout is up.
        case week3
        /// One week on: the raft's home, two repairs are done and the first hut is going up.
        case repair
    }

    private static func value(after flag: String) -> String? {
        guard let index = arguments.firstIndex(of: flag), index + 1 < arguments.count else { return nil }
        return arguments[index + 1]
    }

    /// Picks this one of the builds on offer, a few seconds in.
    static var pick: Int? { value(after: "-demoPick").flatMap(Int.init) }
    static var gallery: String? { value(after: "-demoGallery") }

    static let defaultsSuite = "stoke.demo"

    /// Fresh settings every launch, with an onboarded profile whose history starts `weeks` weeks ago.
    @MainActor
    static func makeStore() -> (ProgramStore, ModelContainer) {
        UserDefaults().removePersistentDomain(forName: defaultsSuite)
        UserDefaults.standard.set(value(after: "-demoSeason"), forKey: "demoSeason")
        LiveHeartRateHub.shared.removeAll()
        let defaults = UserDefaults(suiteName: defaultsSuite)!
        let calendar = Calendar.current
        let now = Date()
        let today = calendar.startOfDay(for: now)
        let sunday = calendar.date(byAdding: .day, value: -(calendar.component(.weekday, from: today) - 1), to: today)!
        let start: Date = switch shipwreck {
        case .day1, .fire: today
        case .mid, .reveal: sunday
        case .week3: calendar.date(byAdding: .day, value: -14, to: sunday)!
        case .repair: calendar.date(byAdding: .day, value: -7, to: sunday)!
        case nil: calendar.date(byAdding: .day, value: -7 * weeks, to: today)!
        }
        if !startsAtOnboarding {
            defaults.set(true, forKey: "onboardingComplete")
            defaults.set(34, forKey: "age")
            defaults.set(UserGender.woman.rawValue, forKey: "gender")
            defaults.set(ActivityLevel.sedentary.rawValue, forKey: "activityLevel")
            defaults.set(start, forKey: "onboardingDate")
            defaults.set(90, forKey: "weeklyTarget")
            defaults.set("Alex", forKey: "displayName")
            defaults.set("demo-player", forKey: "family.myId")
            // Four active days in each week of history.
            let leanFrom = weeks - (value(after: "-demoLean").flatMap(Int.init) ?? 0)
            defaults.set((shipwreck == nil ? 0..<max(weeks, 0) * 7 : 0..<0).filter {
                let lean = $0 / 7 == 2 || $0 / 7 >= leanFrom
                return lean ? $0 % 7 == 2 : [1, 2, 4, 6].contains($0 % 7)
            }.compactMap {
                calendar.date(byAdding: .day, value: $0, to: start).map { HarborWeek.key(for: $0) }
            }, forKey: "harbor.animalDays")
            if let founder { defaults.set(founder.rawValue, forKey: "harbor.founder") }
            // Earlier landmarks were already seen, so only this week's (if any) is revealed.
            let revealPending = screen == nil || screen == "reveal"
            defaults.set(revealPending ? max(weeks - 2, 0) : weeks, forKey: "harbor.landmarksRevealed")
            defaults.set(value(after: "-demoFortress").flatMap(Int.init) ?? 0, forKey: "harbor.fortressRevealed")
            defaults.set(screen == "move" ? 1 : ProgramStore.currentVillagePlan, forKey: "harbor.villagePlan")
            // Demo islands grew up with limited stores, like a new player's.
            defaults.set(0, forKey: "harbor.oldStoresThrough")
            if let shipwreck {
                defaults.set(true, forKey: "harbor.shipwreckStart")
                defaults.set((founder ?? .fisher).rawValue, forKey: "harbor.founder")
                defaults.set(shipwreck == .week3 || shipwreck == .repair ? 1 : 0, forKey: "harbor.landmarksRevealed")
            }
        }

        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("stoke-demo", isDirectory: true)
        try? FileManager.default.removeItem(at: directory)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let container = StokePersistence.makeContainer(storeURL: directory.appendingPathComponent("Demo.store"), backupsRoot: directory)

        let zones = HeartRateZones.compute(age: 34, gender: .woman)
        // The store scores with resting heart rate from Health (60 below), so script sessions against those zones.
        let scored = HeartRateZones.compute(age: 34, gender: .woman, restingHeartRate: 60)
        let easy = (scored.zone2.lowerBound + scored.zone2.upperBound) / 2
        let tempo = (scored.zone3.lowerBound + scored.zone3.upperBound) / 2
        let earlier = max(today.addingTimeInterval(60), now.addingTimeInterval(-2 * 3600))
        let sundayMorning = sunday.addingTimeInterval(9 * 3600)
        let health: DemoHealthSource = switch shipwreck {
        case .day1: DemoHealthSource(sessions: [], now: now)
        case .fire: DemoHealthSource(sessions: [(earlier, easy, 8)], now: now)
        case .mid: DemoHealthSource(sessions: [(sundayMorning, easy, 20), (earlier, easy, 12)], now: now)
        case .reveal: DemoHealthSource(sessions: [(sundayMorning, tempo, 45), (earlier, easy, 12)], now: now)
        case .week3: DemoHealthSource(start: start, now: now, zones: zones, leanWeek: 1)
        case .repair: DemoHealthSource(sessions: [(start.addingTimeInterval(9 * 3600), tempo, 50), (sundayMorning, tempo, 20), (earlier, easy, 12)], now: now)
        case nil: DemoHealthSource(start: start, now: now, zones: zones, leanFrom: weeks - (value(after: "-demoLean").flatMap(Int.init) ?? 0))
        }
        if let minutes = value(after: "-demoThisWeek").flatMap(Int.init) {
            health.add(bpm: tempo, from: sunday.addingTimeInterval(60), minutes: minutes)
        }
        let store = ProgramStore(
            defaults: defaults,
            health: LiveMergedHealthSource(health: health, live: .shared),
            sendsPaceNudges: false
        )
        return (store, container)
    }

    private static var liveTask: Task<Void, Never>?

    /// A steady tempo effort with gentle drift, like a Stairmaster session.
    @MainActor
    static func startLiveStream() {
        guard streamsLive, liveTask == nil else { return }
        liveTask = Task { @MainActor in
            var tick = 0.0
            let endAfter = value(after: "-demoEndAfter").flatMap(Double.init) ?? .infinity
            let jog = value(after: "-demoFastJog").flatMap(Double.init) ?? 0
            var filled = Date().addingTimeInterval(-jog * 60)
            while !Task.isCancelled {
                if tick * 2 >= endAfter { LiveHeartRateHub.shared.endSession(); return }
                let effort = arguments.contains("-demoWarmUp") ? min(84 + tick * 1.5, 138) : 138
                let bpm = effort + 6 * sin(tick / 9) + Double(Int(tick) % 3)
                LiveHeartRateHub.shared.ingest(bpm: bpm, at: Date(), source: .watch)
                if jog > 0, tick == 0 { LiveHeartRateHub.shared.handle(.started(at: filled)) }
                // Minutes already behind us arrive 40 seconds at a time.
                for _ in 0..<8 where jog > 0 && filled < Date().addingTimeInterval(-6) {
                    LiveHeartRateHub.shared.ingest(bpm: bpm, at: filled, source: .watch)
                    filled += 5
                }
                tick += 1
                try? await Task.sleep(for: .seconds(2))
            }
        }
    }
}

/// Plays the part of Apple Health with a believable mix: tempo runs, intervals, long walks, and lifts.
@MainActor
final class DemoHealthSource: HealthDataSource {
    private var readings: [HeartRateReading] = []
    private var lifts: [StrengthSession] = []
    private let now: Date

    /// Just these sessions: start, steady bpm, minutes.
    init(sessions: [(Date, Double, Int)], now: Date) {
        self.now = now
        for (start, bpm, minutes) in sessions { add(bpm: bpm, from: start, minutes: minutes) }
        readings.removeAll { $0.start > now }
    }

    init(start: Date, now: Date, zones: HeartRateZones, leanWeek leanIndex: Int = 2, leanFrom: Int = .max) {
        self.now = now
        let calendar = Calendar.current
        let easy = (zones.zone2.lowerBound + zones.zone2.upperBound) / 2
        let tempo = (zones.zone3.lowerBound + zones.zone3.upperBound) / 2
        let brisk = (zones.zone4.lowerBound + zones.zone4.upperBound) / 2
        var day = start
        var index = 0
        while day < now {
            let morning = calendar.date(bySettingHour: 7, minute: 0, second: 0, of: day)!
            add(bpm: 64, from: calendar.date(bySettingHour: 6, minute: 0, second: 0, of: day)!, minutes: 0)
            // Week three is a lean week, so a shark shows up and the harbor recovers after.
            let leanWeek = index / 7 == leanIndex || index / 7 >= leanFrom
            switch index % 7 {
            case 1 where !leanWeek: add(bpm: tempo, from: morning, minutes: 35)
            case 2: intervals(from: morning, reps: 5, hard: brisk, easy: easy - 8)
            case 3 where !leanWeek: lifts.append(StrengthSession(start: morning, end: morning.addingTimeInterval(40 * 60)))
                add(bpm: easy - 12, from: morning, minutes: 40)
            case 4 where !leanWeek: add(bpm: easy, from: morning, minutes: 50)
            case 5 where !leanWeek: intervals(from: morning, reps: 4, hard: brisk, easy: easy - 8)
            case 6 where !leanWeek: add(bpm: tempo, from: morning, minutes: 30)
                lifts.append(StrengthSession(start: morning.addingTimeInterval(3600), end: morning.addingTimeInterval(3600 + 35 * 60)))
            default: break
            }
            day = calendar.date(byAdding: .day, value: 1, to: day)!
            index += 1
        }
        readings.removeAll { $0.start > now }
        lifts.removeAll { $0.start > now }
    }

    func add(bpm: Double, from start: Date, minutes: Int) {
        for minute in 0...minutes {
            let t = start.addingTimeInterval(Double(minute) * 60)
            readings.append(HeartRateReading(bpm: bpm + Double(minute % 4) - 1.5, start: t, end: t))
        }
    }

    private func intervals(from start: Date, reps: Int, hard: Double, easy: Double) {
        for rep in 0..<reps {
            for half in 0..<8 {
                let t = start.addingTimeInterval(Double(rep * 240 + half * 30))
                readings.append(HeartRateReading(bpm: half < 4 ? hard : easy, start: t, end: t))
            }
        }
    }

    func requestAuthorization() async throws {}

    func heartRateReadings(from: Date, to: Date) async throws -> [HeartRateReading] {
        readings.filter { $0.end >= from && $0.start < to }.sorted { $0.start < $1.start }
    }

    func restingHeartRateReadings(from: Date, to: Date) async throws -> [Double] { [58, 60, 61] }
    func enableBackgroundDeliveryForTrackedTypesIfPossible() async {}

    func latestHeartRateSampleDate() async throws -> Date? {
        DemoMode.healthProblem ? now.addingTimeInterval(-40 * 3600) : readings.map(\.end).max() ?? now.addingTimeInterval(-600)
    }

    func latestRestingHeartRateSampleDate() async throws -> Date? { DemoMode.healthProblem ? nil : now }
    func latestWorkoutEndDate() async throws -> Date? { DemoMode.healthProblem ? nil : lifts.map(\.end).max() }

    func strengthSessions(from: Date, to: Date) async throws -> [StrengthSession] {
        lifts.filter { $0.end > from && $0.start < to }
    }

    func cardioSessions(from: Date, to: Date) async throws -> [StrengthSession] { [] }
    func stepCount(from: Date, to: Date) async throws -> Double { 6_000 }
    func exerciseMinutes(from: Date, to: Date) async throws -> Double { 20 }
    func flightsClimbed(from: Date, to: Date) async throws -> Double { 4 }
    func latestStepSampleDate() async throws -> Date? { now.addingTimeInterval(-600) }
}
#endif
