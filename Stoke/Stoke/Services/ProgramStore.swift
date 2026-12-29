import Foundation
import SwiftData
import SwiftUI
import UIKit

@Observable
@MainActor
final class ProgramStore {
    /// Bump when the shape or meaning of a UserDefaults value changes, and add a step to `runDataMigrations()`.
    /// Never rename or reuse an existing key: those values are the user's progress.
    static let currentDataVersion = 3

    private enum Keys {
        static let dataVersion = "stokeDataVersion"
        static let rescoreAfterSparseFix = "rescoreAfterSparseFix"
        static let onboardingComplete = "onboardingComplete"
        static let age = "age"
        static let gender = "gender"
        static let activityLevel = "activityLevel"
        static let onboardingDate = "onboardingDate"
        static let weekNumber = "weekNumber"
        static let weeklyTarget = "weeklyTarget"
        static let goalRules = "goalRules"
        static let metGoals = "metGoals"
        static let restingHeartRateBpm = "restingHeartRateBpm"
        static let lastRolloverPeriodEnd = "lastRolloverPeriodEnd"
        static let previousWeekEarned = "previousWeekEarned"
        static let previousWeekTarget = "previousWeekTarget"
        static let previousWeekMet = "previousWeekMet"
        static let badgeTilesRequired = "badgeTilesRequired"
        static let badgeTilesCompleted = "badgeTilesCompleted"
        static let badgesEarned = "badgesEarned"
        static let unlockedTileActivities = "unlockedTileActivities"
        static let displayName = "displayName"
        static let consecutiveWeeksMet = "consecutiveWeeksMet"
        static let bestWeekStreak = "bestWeekStreak"
        static let silentWeeksInARow = "silentWeeksInARow"
        static let comebackNoticeTarget = "comebackNoticeTarget"
        static let landmarksRevealed = "harbor.landmarksRevealed"
        static let fortressRevealed = "harbor.fortressRevealed"
        static let villagePlan = "harbor.villagePlan"
        static let harborCache = "harbor.cache"
        static let founder = "harbor.founder"
        static let shipwreckStart = "harbor.shipwreckStart"
        static let openDoorsThrough = "harbor.openDoorsThrough"
        static let oldStoresThrough = "harbor.oldStoresThrough"
        static let buildPicks = "harbor.buildPicks"
        static let placePicks = "harbor.placePicks"
        static let activityLedger = "harbor.activityLedger"
        static let chestsOpened = "harbor.chestsOpened"
        static let animalDays = "harbor.animalDays"
        static let beforeCloses = "beforeCloses"
        static let reopening = "reopeningWeekEnd"
        static let goalSetByHandAt = "goalSetByHandAt"
        static let timeZone = "stoke.timeZone"

        /// Every setting a backup carries. Add new keys here too.
        static let all = [
            dataVersion, onboardingComplete, age, gender, activityLevel, onboardingDate, weekNumber, weeklyTarget, goalRules, metGoals,
            restingHeartRateBpm, lastRolloverPeriodEnd, previousWeekEarned, previousWeekTarget, previousWeekMet, badgeTilesRequired,
            badgeTilesCompleted, badgesEarned, unlockedTileActivities, displayName, consecutiveWeeksMet, bestWeekStreak, silentWeeksInARow,
            comebackNoticeTarget, landmarksRevealed, fortressRevealed, villagePlan, harborCache, founder, shipwreckStart, openDoorsThrough,
            oldStoresThrough, buildPicks, placePicks, activityLedger, chestsOpened, animalDays, beforeCloses, reopening, goalSetByHandAt,
            timeZone, rescoreAfterSparseFix, "family.myId", "family.members",
        ]
    }

    /// The harbor's inputs as of the last refresh, so it's drawn right away at launch. A copy of the week log,
    /// rewritten on every refresh, never a source of truth.
    private struct HarborCache: Codable {
        var closedWeeks: [HarborWeek]
        var unclosedPoints: Double
        var unclosedWeeks: [HarborWeek]?
        var weekPoints: Double
        var periodEnd: Date
    }

    private func saveHarborCache() {
        let cache = HarborCache(
            closedWeeks: closedWeeks,
            unclosedPoints: 0,
            unclosedWeeks: unclosedWeeks,
            weekPoints: harborWeekPoints,
            periodEnd: pointsPeriodEnd ?? currentPeriod.end
        )
        if let data = try? JSONEncoder().encode(cache) {
            defaults.set(data, forKey: Keys.harborCache)
        }
    }

    private func loadHarborCache() {
        guard let data = defaults.data(forKey: Keys.harborCache),
              let cache = try? JSONDecoder().decode(HarborCache.self, from: data) else { return }
        closedWeeks = cache.closedWeeks
        var waiting = cache.unclosedWeeks ?? []
        if cache.unclosedPoints > 0 { waiting.append(HarborWeek(points: cache.unclosedPoints, met: false, closed: false)) }
        if Calendar.current.isDate(cache.periodEnd, inSameDayAs: currentPeriod.end) {
            cachedWeekPoints = cache.weekPoints
            pointsPeriodEnd = cache.periodEnd
        } else {
            // The week turned over while the app was closed; its points wait as unclosed until the refresh closes it.
            let key = HarborWeek.key(for: cache.periodEnd)
            waiting.append(HarborWeek(points: cache.weekPoints, met: false, closed: false, key: key, activity: activity(forWeekEnding: cache.periodEnd),
                                      target: waiting.isEmpty ? periodTarget(for: WeekPeriod.current(onboardingDate: onboardingDate, now: cache.periodEnd), week: weekNumber) : 0))
        }
        unclosedWeeks = waiting
    }

    // MARK: Animals

    /// Every day that earned ten points or a lift, each of which moved an animal in. Days are only ever added:
    /// an animal that lives here never leaves, whatever Health says later.
    private var animalDays: Set<Int> = []

    /// Active days in a row, from the days that moved an animal in.
    var dayStreak: DayStreak {
        let now = clock()
        var days = animalDays
        if todayPoints >= HarborAnimal.pointsToStay { days.insert(HarborWeek.key(for: now)) }
        return DayStreak.count(activeDays: days, today: now)
    }

    private func welcomeAnimal(day: Date, points: Double) {
        let key = HarborWeek.key(for: day)
        guard !animalDays.contains(key), points >= HarborAnimal.pointsToStay || activityLedger[ledgerKey(day)]?.strengthSessions ?? 0 > 0 else { return }
        animalDays.insert(key)
        defaults.set(animalDays.sorted(), forKey: Keys.animalDays)
    }

    /// Players from before the animals came get one for every active day they've already had.
    private func welcomeEarlierAnimals(modelContext: ModelContext) {
        guard defaults.object(forKey: Keys.animalDays) == nil,
              let days = try? modelContext.fetch(FetchDescriptor<DayPointsRecord>()) else { return }
        for day in days {
            if day.points >= HarborAnimal.pointsToStay { animalDays.insert(HarborWeek.key(for: day.dayStart)) }
        }
        for (key, activity) in activityLedger where activity.strengthSessions > 0 {
            if let day = Int(key) { animalDays.insert(day) }
        }
        defaults.set(animalDays.sorted(), forKey: Keys.animalDays)
    }

    // MARK: Founder, activity, chests

    /// Who settled the island. Nil until picked; the harbor uses its classic layout until then.
    private(set) var founder: HarborFounder?

    /// The player started from a shipwreck: their first week builds a camp and a raft before the harbor opens.
    /// Only ever set for someone brand new, so an existing island is never rebuilt.
    private(set) var shipwreckStart = false

    /// Which way this install's goals are set. 1 (or nothing saved): a short first week got a sliver of the goal, and
    /// starting goals were low. 2: a short first week is at least one good session, and starting goals are higher.
    /// An older install finishes its first week on the goal it was shown, then steps up. See `archivePeriod`.
    private var goalRules = 2
    /// Goals that were already met when the weekly goal was changed by hand, by week key. Those weeks keep the goal
    /// they met, so changing it never takes back a build or a chest.
    private var metGoals: [String: Int] = [:]
    private static let currentGoalRules = 2

    /// The week this island moved to the food-and-trade economy, as a week key. Weeks up to then never make people
    /// wait for food, so nobody already living there goes missing. 0 for islands that began with it.
    private var openDoorsThrough = 0
    /// The last week whose stores had no limit. 0 for anyone who started since.
    private var oldStoresThrough = 0

    /// What the player chose to build, by position. Only choices are saved; the rest is the usual order.
    private(set) var buildOrder = HarborBuildOrder()

    /// Builds this next. Planks already laid carry over, and nothing that's finished can change.
    func build(_ option: HarborBuildOrder.Option) {
        let state = harbor
        guard state.buildOptions.contains(option) else { return }
        saveBuildOrder(state.order.choosing(option.code, at: state.currentProject.index))
    }

    /// Grows the island into this place next. Only until something stands there.
    func grow(into place: HarborChapter) {
        let state = harbor
        guard state.placeOptions.contains(place) else { return }
        saveBuildOrder(state.order.choosing(place, at: state.currentProject.index))
    }

    /// The build going up now was picked by the player, not by the usual order.
    var hasPickedBuild: Bool { buildOrder.builds[harbor.currentProject.index] != nil }

    private func saveBuildOrder(_ order: HarborBuildOrder) {
        let order = anchor.unheld(order, chosen: buildOrder)
        buildOrder = order
        func text(_ picks: [Int: Int]) -> [String: Int] { Dictionary(uniqueKeysWithValues: picks.map { (String($0.key), $0.value) }) }
        defaults.set(text(order.builds), forKey: Keys.buildPicks)
        defaults.set(text(order.places), forKey: Keys.placePicks)
    }

    private func loadBuildOrder() {
        func picks(_ key: String) -> [Int: Int] {
            (defaults.dictionary(forKey: key) as? [String: Int] ?? [:]).reduce(into: [:]) { if let k = Int($1.key), k >= 0 { $0[k] = $1.value } }
        }
        buildOrder = HarborBuildOrder(founder: founder, builds: picks(Keys.buildPicks), places: picks(Keys.placePicks))
    }

    /// `freshStart` is a brand-new player picking their first founder (not an existing player being asked to pick).
    func chooseFounder(_ pick: HarborFounder, freshStart: Bool = false) {
        founder = pick
        defaults.set(pick.rawValue, forKey: Keys.founder)
        if freshStart, closedWeeks.isEmpty, unclosedWeeks.isEmpty, !shipwreckStart {
            shipwreckStart = true
            defaults.set(true, forKey: Keys.shipwreckStart)
        }
    }

    /// Seeds every chest. The family ID is created once per install, kept in settings, and survives updates.
    var playerID: String { family.myID }

    /// Each day's activity (zone minutes, interval, long easy and strength sessions), keyed yyyymmdd.
    /// Health only ever gains samples, so each reading is merged by taking the larger count.
    private var activityLedger: [String: HarborActivity] = [:]

    private func ledgerKey(_ day: Date) -> String { String(HarborWeek.key(for: day)) }

    private func recordActivity(_ activity: HarborActivity, day: Date) {
        let key = ledgerKey(day)
        let merged = (activityLedger[key] ?? HarborActivity()).merged(with: activity)
        guard merged != activityLedger[key] else { return }
        activityLedger[key] = merged
        ledgerNeedsSaving = true
    }

    /// The ledger covers every day since install, so it's written when a refresh finishes, not on every heartbeat.
    @ObservationIgnored private var ledgerNeedsSaving = false

    private func saveActivityLedgerIfNeeded() {
        guard ledgerNeedsSaving else { return }
        ledgerNeedsSaving = false
        if let data = try? JSONEncoder().encode(activityLedger) {
            defaults.set(data, forKey: Keys.activityLedger)
        }
    }

    private func activity(from start: Date, through end: Date) -> HarborActivity {
        let calendar = Calendar.current
        var day = calendar.startOfDay(for: start)
        let last = calendar.startOfDay(for: end)
        var total = HarborActivity()
        while day <= last {
            if let entry = activityLedger[ledgerKey(day)] { total = total + entry }
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return total
    }

    private func activity(forWeekEnding end: Date) -> HarborActivity {
        let period = WeekPeriod.current(onboardingDate: onboardingDate, now: end)
        return activity(from: period.start, through: period.end)
    }

    var currentWeekActivity: HarborActivity {
        activity(from: currentPeriod.start, through: currentPeriod.end)
    }

    private(set) var chestsOpened: Set<String> = []

    /// Earned chests the player hasn't opened yet, oldest first.
    var pendingChests: [HarborChest] {
        harbor.chests.filter { !chestsOpened.contains($0.id) }
    }

    func markChestsOpened(_ ids: [String]) {
        chestsOpened.formUnion(ids)
        defaults.set(Array(chestsOpened).sorted(), forKey: Keys.chestsOpened)
    }

    var onboardingComplete = false
    var age = 0
    var gender: UserGender = .woman
    var activityLevel: ActivityLevel = .sedentary
    var onboardingDate = Date()
    var weekNumber = 1
    var weeklyTarget = 52
    var badgeTilesRequired = 5
    var badgeTilesCompleted = 0
    var badgesEarned = 0
    var unlockedTileActivities = 0
    var displayName = ""
    var consecutiveWeeksMet = 0
    var bestWeekStreak = 0
    /// Weeks in a row that closed with no heart rate at all in Health. Paused, never counted as missed.
    var silentWeeksInARow = 0
    /// Set when a long silence eased the goal: the new goal, shown once as a "welcome back" note on Home.
    var comebackNoticeTarget: Int?
    /// Median resting HR from Apple Health (cached). Zones use Karvonen when valid.
    var restingHeartRateBpm: Double?

    var zones: HeartRateZones {
        HeartRateZones.compute(age: age, gender: gender, restingHeartRate: restingHeartRateBpm)
    }

    var currentPeriod: WeekPeriod {
        WeekPeriod.current(onboardingDate: onboardingDate, now: clock())
    }

    var periodTarget: Int {
        periodTarget(for: currentPeriod, week: weekNumber)
    }

    func periodTarget(for period: WeekPeriod, week: Int) -> Int {
        metGoals[String(HarborWeek.key(for: period.end))]
            ?? Self.periodTarget(for: period, weeklyTarget: weeklyTarget, week: week, shortWeekFloor: goalRules >= 2)
    }

    /// Week 1: small bump so the ring means something, still reachable for new users.
    /// Static so onboarding shows the exact number Home will show.
    ///
    /// Signing up on a Saturday used to give a one-day week a seventh of the goal, gone in ten minutes. However short
    /// the first week is, it now asks for at least half a normal one: about one good session.
    nonisolated static func periodTarget(for period: WeekPeriod, weeklyTarget: Int, week: Int, shortWeekFloor: Bool = true) -> Int {
        var base = period.targetForWeek(fullTarget: weeklyTarget)
        if shortWeekFloor { base = max(base, Int((Double(weeklyTarget) * 0.5).rounded())) }
        guard week == 1 else { return base }
        return Int((Double(base) * 1.05).rounded())
    }

    var isPartialWeek: Bool {
        currentPeriod.dayCount < 7
    }

    var goalCaption: String? {
        guard isPartialWeek else { return nil }
        return "Short week through Saturday. Full weeks run Sun to Sat."
    }

    /// Finished weeks, oldest first, read from the week log on each refresh. The harbor is built from these.
    private(set) var closedWeeks: [HarborWeek] = []
    /// Earlier weeks whose points are saved but which haven't closed yet, so the harbor never shrinks while they wait.
    private(set) var unclosedWeeks: [HarborWeek] = []

    /// This week's goal is met and counts. Not while an earlier week is still waiting to close: the goal shown
    /// then is the old one, so meeting it means nothing yet.
    var goalMetThisWeek: Bool {
        !weekPointsAreStale && earlierWeeksAreClosed && periodTarget > 0 && harborWeekPoints >= Double(periodTarget)
    }

    /// The week `weekPoints` was read for. Behind the clock when a new week starts before the next refresh.
    private var pointsPeriodEnd: Date?

    /// This week's total from the harbor cache, so the harbor is whole at launch before Health is read.
    private var cachedWeekPoints: Double?

    private var harborWeekPoints: Double {
        dayPointsInPeriod.isEmpty ? max(weekPoints, cachedWeekPoints ?? 0) : weekPoints
    }

    private var weekPointsAreStale: Bool {
        guard let pointsPeriodEnd else { return false }
        return !Calendar.current.isDate(pointsPeriodEnd, inSameDayAs: currentPeriod.end)
    }

    /// Everything the harbor is worked out from.
    private struct HarborInputs: Equatable {
        var closedWeeks: [HarborWeek]
        var waiting: [HarborWeek]
        var points: Double
        var met: Bool
        var weekKey: Int
        var activity: HarborActivity
        var founder: HarborFounder?
        var playerID: String
        var shipwreck: Bool
        var target: Double
        var openDoorsThrough: Int
        var oldStoresThrough: Int
        var order: HarborBuildOrder
        var animals: Int
        var visitorStays: Bool
        var fortressRevealed: Int
        var keep = IslandKeep()
    }

    /// The last harbor and what it came from. Home asks for the harbor many times per redraw.
    @ObservationIgnored private var harborMemo: (inputs: HarborInputs, state: HarborState)?

    /// The harbor game, always worked out from the week log and this week's points, and only when one of them changed.
    var harbor: HarborState {
        let inputs = harborInputs(anchor)
        if let harborMemo, harborMemo.inputs == inputs { return harborMemo.state }
        let state = Self.island(from: inputs)
        harborMemo = (inputs, state)
        return state
    }

    private func harborInputs(_ anchor: IslandAnchor) -> HarborInputs {
        var waiting = unclosedWeeks
        var points = harborWeekPoints
        if weekPointsAreStale, let pointsPeriodEnd {
            // The week just ended and hasn't closed yet: it waits like any other, under its own key,
            // so its chests keep their ids and its landmark comes when it closes.
            waiting.append(HarborWeek(
                points: points,
                met: false,
                closed: false,
                key: HarborWeek.key(for: pointsPeriodEnd),
                activity: activity(forWeekEnding: pointsPeriodEnd),
                target: waiting.isEmpty ? periodTarget(for: WeekPeriod.current(onboardingDate: onboardingDate, now: pointsPeriodEnd), week: weekNumber) : 0
            ))
            points = 0
        }
        return HarborInputs(
            closedWeeks: closedWeeks,
            waiting: waiting,
            points: points,
            met: goalMetThisWeek,
            weekKey: HarborWeek.key(for: currentPeriod.end),
            activity: currentWeekActivity,
            founder: founder,
            playerID: playerID,
            shipwreck: shipwreckStart,
            target: Double(periodTarget),
            openDoorsThrough: openDoorsThrough,
            oldStoresThrough: oldStoresThrough,
            order: anchor.holding(buildOrder.with(founder: founder)),
            animals: animalDays.count,
            visitorStays: animalDays.contains(HarborWeek.key(for: clock())),
            fortressRevealed: fortressRevealed,
            keep: anchor.keep
        )
    }

    // MARK: Keeping the save

    private let vault: SaveVault?
    private let appBuild: String
    private var anchor = IslandAnchor()
    @ObservationIgnored private var lastBackup: StokeBackup?

    /// Remembers what the island shows, and keeps a copy of the whole save beside the database.
    private func keepSave(modelContext: ModelContext) {
        guard let vault, onboardingComplete, defaults.object(forKey: Keys.reopening) == nil,
              !modelContext.container.configurations.contains(where: \.isStoredInMemoryOnly) else { return }
        // Only a settled island is compared: a week waiting to close holds its landmark back.
        if earlierWeeksAreClosed, unclosedWeeks.isEmpty, !weekPointsAreStale, isProtectedDataAvailable() {
            var next = anchor
            next.settle(build: appBuild, closedWeeks: closedWeeks) { $0 == anchor ? harbor : Self.island(from: harborInputs($0)) }
            if next != anchor {
                anchor = next
                vault.save(next)
            }
        }
        guard var backup = StokeBackup.capture(defaults: defaults, keys: Keys.all, context: modelContext, anchor: anchor, now: clock()) else { return }
        backup.build = appBuild
        if let lastBackup {
            let now = backup.savedAt
            backup.savedAt = lastBackup.savedAt
            if backup == lastBackup { return }
            backup.savedAt = now
        }
        vault.save(backup)
        lastBackup = backup
    }

    /// If the database came up empty while a copy of the save is still here, the history goes back in.
    private func recoverHistoryIfLost(modelContext: ModelContext) {
        guard let vault, onboardingComplete, defaults.object(forKey: Keys.reopening) == nil else { return }
        guard (try? modelContext.fetchCount(FetchDescriptor<WeekHistoryRecord>())) == 0,
              (try? modelContext.fetchCount(FetchDescriptor<DayPointsRecord>())) == 0,
              (try? modelContext.fetchCount(FetchDescriptor<WeekRecapRecord>())) == 0,
              let backup = vault.latest, !(backup.weeks.isEmpty && backup.days.isEmpty),
              backup.values["family.myId"] as? String == family.myID else { return }
        do { try backup.restoreHistory(into: modelContext) } catch { modelContext.rollback() }
    }

    // MARK: Time zones

    /// Days and weeks are saved as local midnights. After a trip to another time zone they're moved to the same
    /// calendar day there, so a week keeps its key and a day keeps its points.
    func followTimeZone(modelContext: ModelContext, to zone: TimeZone = Calendar.current.timeZone) {
        guard onboardingComplete else { return }
        guard let saved = defaults.string(forKey: Keys.timeZone), let old = TimeZone(identifier: saved) else {
            defaults.set(zone.identifier, forKey: Keys.timeZone)
            return
        }
        guard old.identifier != zone.identifier else { return }
        var from = Calendar.current, to = Calendar.current
        from.timeZone = old
        to.timeZone = zone
        func move(_ date: Date) -> Date {
            let parts = from.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
            return to.date(from: parts) ?? date
        }
        // Only an old midnight moves, so being killed halfway and starting over never moves one twice.
        func midnight(_ date: Date) -> Date {
            guard from.startOfDay(for: date) == date, to.startOfDay(for: date) != date else { return date }
            let parts = from.dateComponents([.year, .month, .day], from: date)
            return to.date(from: parts).map(to.startOfDay(for:)) ?? date
        }
        guard let weeks = try? modelContext.fetch(FetchDescriptor<WeekHistoryRecord>()),
              let days = try? modelContext.fetch(FetchDescriptor<DayPointsRecord>()),
              let recaps = try? modelContext.fetch(FetchDescriptor<WeekRecapRecord>()) else { return }
        for week in weeks { week.startDate = midnight(week.startDate); week.endDate = midnight(week.endDate) }
        for recap in recaps { recap.endDate = midnight(recap.endDate) }
        var kept: [Date: DayPointsRecord] = [:]
        for day in days {
            let start = midnight(day.dayStart)
            if let same = kept[start] {
                same.points = max(same.points, day.points)
                modelContext.delete(day)
                continue
            }
            day.dayStart = start
            kept[start] = day
        }
        do { try modelContext.save() } catch { modelContext.rollback(); return }

        if let last = defaults.object(forKey: Keys.lastRolloverPeriodEnd) as? Date { defaults.set(midnight(last), forKey: Keys.lastRolloverPeriodEnd) }
        if defaults.object(forKey: Keys.beforeCloses) != nil {
            beforeCloses = beforeCloses.map { var b = $0; b.weekEnd = midnight(b.weekEnd); b.lastRollover = b.lastRollover.map(midnight); return b }
        }
        if let data = defaults.data(forKey: Keys.reopening), var r = try? JSONDecoder().decode(Reopening.self, from: data) {
            r.weekEnd = midnight(r.weekEnd)
            if let again = try? JSONEncoder().encode(r) { defaults.set(again, forKey: Keys.reopening) }
        }
        defaults.set(zone.identifier, forKey: Keys.timeZone)
        onboardingDate = move(onboardingDate)
        defaults.set(onboardingDate, forKey: Keys.onboardingDate)
        dayPointsInPeriod = [:]
        weekPoints = 0
        cachedWeekPoints = nil
        pointsPeriodEnd = nil
        todayInputs = nil
        lastRefreshed = nil
        liveChangesNeedSaving = false
    }

    /// What a finished session did for the island: this week with it, less this week without it.
    func haul(fromSession points: Double, activity: HarborActivity = .init()) -> SessionHaul {
        let now = harbor
        guard points > 0, var inputs = harborMemo?.inputs else { return SessionHaul() }
        inputs.points = max(inputs.points - points, 0)
        inputs.met = inputs.met && inputs.points >= inputs.target
        inputs.activity = inputs.activity.less(activity)
        let before = Self.island(from: inputs)

        var built: [String] = []
        if now.landmarks.count > before.landmarks.count { built += now.landmarks.dropFirst(before.landmarks.count).map(\.name) }
        let climbed = HarborFortress.level(for: before.fortress.points)..<max(HarborFortress.level(for: now.fortress.points), HarborFortress.level(for: before.fortress.points))
        built += climbed.map { HarborFortress.levels[$0].name }
        built += now.completedProjects.dropFirst(before.completedProjects.count).map(\.name)
        built += now.defenses.built.dropFirst(before.defenses.tier).map(\.name)
        built += now.branchBuilds.dropFirst(before.branchBuilds.count).map(\.name)
        if let camp = now.camp, let old = before.camp {
            built += camp.built.filter { $0 != .raft && !old.isBuilt($0) }.map(camp.name)
        }
        let small = HarborKeepsakes.earned(points: before.defenses.points)..<max(HarborKeepsakes.earned(points: now.defenses.points), HarborKeepsakes.earned(points: before.defenses.points))
        return SessionHaul(
            caught: max(Int((now.economy.caught - before.economy.caught).rounded()), 0),
            traded: max(Int((now.economy.traded - before.economy.traded).rounded()), 0),
            planks: max(now.economy.weekTradePlanks - before.economy.weekTradePlanks, 0),
            built: built,
            keepsakes: small.compactMap { HarborKeepsakes.name($0, stage: HarborLayout.landStage(of: now)) },
            chests: max(now.chests.count - before.chests.count, 0),
            newcomers: (before.villagers..<max(now.villagers, before.villagers)).map(HarborFolk.name)
        )
    }

    /// What the next points bring, soonest first.
    func milestones(limit: Int = 14) -> [HarborMilestone] {
        harbor.milestones(weekPoints: harborWeekPoints, target: periodTarget, limit: limit)
    }

    /// The number to aim for now: the weekly goal, then each bonus mark. Nil once they're all passed.
    var nextMark: Int? { GoalMarks.next(points: goalMetThisWeek ? max(weekPoints, Double(periodTarget)) : min(weekPoints, Double(periodTarget) - 0.01), target: periodTarget) }

    private static func island(from inputs: HarborInputs) -> HarborState {
        var state = HarborState.compute(
            closedWeeks: inputs.closedWeeks,
            unclosedWeeks: inputs.waiting,
            currentWeekPoints: inputs.points,
            currentWeekMet: inputs.met,
            currentWeekKey: inputs.weekKey,
            currentActivity: inputs.activity,
            founder: inputs.founder,
            playerID: inputs.playerID,
            shipwreck: inputs.shipwreck,
            currentWeekTarget: inputs.target,
            openDoorsThrough: inputs.openDoorsThrough,
            oldStoresThrough: inputs.oldStoresThrough,
            order: inputs.order,
            keep: inputs.keep
        )
        state.animals = (0..<inputs.animals).map { HarborAnimal.arrival($0, playerID: inputs.playerID) }
        state.visitor = inputs.visitorStays ? nil : HarborAnimal.arrival(inputs.animals, playerID: inputs.playerID)
        state.fortress.reached = inputs.fortressRevealed
        return state
    }

    /// The island as the player last saw it: a new fortress waits until they're there to watch it land.
    var islandOnShow: HarborState {
        var state = harbor
        if state.fortress.level > fortressRevealed { state.fortress.holding = fortressRevealed }
        return state
    }

    var fortressRevealPending: Bool { !harbor.isCampStage && harbor.fortress.level > fortressRevealed }

    private(set) var fortressRevealed = 0

    func markFortressRevealed() {
        fortressRevealed = harbor.fortress.level
        defaults.set(fortressRevealed, forKey: Keys.fortressRevealed)
    }

    /// The street plan the player last saw. Before plan 2, buildings stood wherever there was room.
    private(set) var villagePlan = ProgramStore.currentVillagePlan
    static let currentVillagePlan = 2

    /// Everything they built has a new place, and they haven't watched it move yet.
    var villageMovePending: Bool {
        villagePlan < Self.currentVillagePlan && !harbor.isCampStage && !harbor.completedProjects.isEmpty
    }

    func markVillageMoved() {
        villagePlan = Self.currentVillagePlan
        defaults.set(villagePlan, forKey: Keys.villagePlan)
    }

    /// The newest landmark the player hasn't watched go up yet.
    var pendingLandmarkReveal: HarborLandmark? {
        let landmarks = harbor.landmarks
        guard landmarks.count > landmarksRevealed, let newest = landmarks.last else { return nil }
        return newest
    }

    private(set) var landmarksRevealed = 0

    func markLandmarksRevealed() {
        landmarksRevealed = harbor.landmarks.count
        defaults.set(landmarksRevealed, forKey: Keys.landmarksRevealed)
    }

    /// The people on your family board. Saved on this phone only.
    let family: FamilyStore

    private let defaults: UserDefaults
    private let health: any HealthDataSource
    /// The app's idea of "now". Real time in the app; a controllable clock in tests.
    private let clock: () -> Date
    private let isProtectedDataAvailable: @MainActor () -> Bool
    private let sendsPaceNudges: Bool

    var todayPoints: Double = 0
    /// Minutes today in each effort zone ("zone2" easy, "zone3" tempo, "zone4" brisk).
    var todayZoneMinutes: [String: Double] = [:]
    var weekPoints: Double = 0
    var dayPointsInPeriod: [Date: Double] = [:]
    var isRefreshing = false
    var refreshError: String?
    var lastRefreshed: Date?
    /// Heart-rate samples read from Health on the most recent successful refresh (all days in period).
    var lastRefreshHeartRateSampleCount: Int = 0
    /// Set when heart rate has stopped arriving (or never has), so Home can say so instead of showing a quiet zero.
    var healthProblem: HealthProblem?
    /// What recorded the newest heart rate, so help is about the thing they wear.
    private(set) var healthDevice: HealthDevice?
    private var healthAuthorizationFailed = false
    /// When the newest heart-rate sample in Health was recorded, as of the last refresh that could read Health.
    var lastHeartRateSample: Date?
    var healthLooksDisconnected: Bool { healthProblem != nil }

    init(
        defaults: UserDefaults = .standard,
        health: (any HealthDataSource)? = nil,
        clock: @escaping () -> Date = { Date() },
        isProtectedDataAvailable: @escaping @MainActor () -> Bool = { UIApplication.shared.isProtectedDataAvailable },
        sendsPaceNudges: Bool = true,
        vault: SaveVault? = nil,
        appBuild: String = IslandAnchor.currentBuild
    ) {
        self.defaults = defaults
        self.vault = vault
        self.appBuild = appBuild
        anchor = vault?.anchor ?? IslandAnchor()
        self.health = health ?? LiveMergedHealthSource(health: HealthKitService.shared, live: .shared)
        self.clock = clock
        self.isProtectedDataAvailable = isProtectedDataAvailable
        self.sendsPaceNudges = sendsPaceNudges
        self.family = FamilyStore(defaults: defaults)
        runDataMigrations()
        loadPersistedState()
    }

    /// Runs once per version step, in order, before state is loaded. Steps must be safe to re-run.
    private func runDataMigrations() {
        let stored = defaults.integer(forKey: Keys.dataVersion)
        guard stored < Self.currentDataVersion else { return }

        // v0 -> v1: first versioned release. Nothing to convert; existing keys are already the v1 layout.
        // v1 -> v2: background heart-rate checks no longer fill the minutes between them. Days already saved
        // have to be scored again, and a lower fresh score has to replace the old one.
        // v2 -> v3: build 9 wrote the lower score, then the launch cache put the old total back. Score again.
        if stored < 3 { defaults.set(true, forKey: Keys.rescoreAfterSparseFix) }

        defaults.set(Self.currentDataVersion, forKey: Keys.dataVersion)
    }

    private func loadPersistedState() {
        onboardingComplete = defaults.bool(forKey: Keys.onboardingComplete)
        age = defaults.integer(forKey: Keys.age)
        gender = UserGender(rawValue: defaults.string(forKey: Keys.gender) ?? "") ?? .woman
        activityLevel = ActivityLevel(rawValue: defaults.string(forKey: Keys.activityLevel) ?? "") ?? .sedentary
        onboardingDate = defaults.object(forKey: Keys.onboardingDate) as? Date ?? clock()
        let storedWeek = defaults.integer(forKey: Keys.weekNumber)
        weekNumber = storedWeek == 0 ? 1 : storedWeek
        let storedTarget = defaults.integer(forKey: Keys.weeklyTarget)
        weeklyTarget = storedTarget == 0 ? 52 : storedTarget
        let storedRules = defaults.integer(forKey: Keys.goalRules)
        goalRules = storedRules > 0 ? storedRules : onboardingComplete ? 1 : Self.currentGoalRules
        metGoals = defaults.dictionary(forKey: Keys.metGoals) as? [String: Int] ?? [:]
        let storedTilesRequired = defaults.integer(forKey: Keys.badgeTilesRequired)
        badgeTilesRequired = storedTilesRequired == 0 ? BadgeCycle.tilesRequired(badgeIndex: 0) : storedTilesRequired
        badgeTilesCompleted = max(defaults.integer(forKey: Keys.badgeTilesCompleted), 0)
        badgesEarned = max(defaults.integer(forKey: Keys.badgesEarned), 0)
        unlockedTileActivities = max(defaults.integer(forKey: Keys.unlockedTileActivities), 0)
        displayName = defaults.string(forKey: Keys.displayName) ?? ""
        consecutiveWeeksMet = max(defaults.integer(forKey: Keys.consecutiveWeeksMet), 0)
        bestWeekStreak = max(defaults.integer(forKey: Keys.bestWeekStreak), 0)
        silentWeeksInARow = max(defaults.integer(forKey: Keys.silentWeeksInARow), 0)
        let storedComeback = defaults.integer(forKey: Keys.comebackNoticeTarget)
        comebackNoticeTarget = storedComeback > 0 ? storedComeback : nil
        landmarksRevealed = max(defaults.integer(forKey: Keys.landmarksRevealed), 0)
        fortressRevealed = max(defaults.integer(forKey: Keys.fortressRevealed), 0)
        if defaults.object(forKey: Keys.villagePlan) == nil {
            // New players start on the current plan. Everyone else gets to watch their village move, once.
            defaults.set(onboardingComplete ? 1 : Self.currentVillagePlan, forKey: Keys.villagePlan)
        }
        villagePlan = defaults.integer(forKey: Keys.villagePlan)
        founder = defaults.string(forKey: Keys.founder).flatMap(HarborFounder.init(rawValue:))
        shipwreckStart = defaults.bool(forKey: Keys.shipwreckStart)
        if defaults.object(forKey: Keys.openDoorsThrough) == nil {
            defaults.set(onboardingComplete ? HarborWeek.key(for: currentPeriod.end) : 0, forKey: Keys.openDoorsThrough)
        }
        openDoorsThrough = defaults.integer(forKey: Keys.openDoorsThrough)
        if defaults.object(forKey: Keys.oldStoresThrough) == nil {
            defaults.set(onboardingComplete ? HarborWeek.key(for: currentPeriod.end) : 0, forKey: Keys.oldStoresThrough)
        }
        oldStoresThrough = defaults.integer(forKey: Keys.oldStoresThrough)
        loadBuildOrder()
        if let data = defaults.data(forKey: Keys.activityLedger) {
            if let ledger = try? JSONDecoder().decode([String: HarborActivity].self, from: data) {
                activityLedger = ledger
            } else {
                // Keep whatever can still be read, and set the original aside before anything overwrites it.
                if defaults.object(forKey: Keys.activityLedger + ".unreadable") == nil { defaults.set(data, forKey: Keys.activityLedger + ".unreadable") }
                if let raw = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    for (day, entry) in raw {
                        guard JSONSerialization.isValidJSONObject(entry), let one = try? JSONSerialization.data(withJSONObject: entry),
                              let activity = try? JSONDecoder().decode(HarborActivity.self, from: one) else { continue }
                        activityLedger[day] = activity
                    }
                }
            }
        }
        chestsOpened = Set(defaults.stringArray(forKey: Keys.chestsOpened) ?? [])
        animalDays = Set(defaults.array(forKey: Keys.animalDays) as? [Int] ?? [])
        loadHarborCache()
        if defaults.object(forKey: Keys.restingHeartRateBpm) != nil {
            let cached = defaults.double(forKey: Keys.restingHeartRateBpm)
            if cached >= 35, cached <= 115 {
                restingHeartRateBpm = cached
            }
        }
    }

    private func persistProfile() {
        defaults.set(onboardingComplete, forKey: Keys.onboardingComplete)
        defaults.set(age, forKey: Keys.age)
        defaults.set(gender.rawValue, forKey: Keys.gender)
        defaults.set(activityLevel.rawValue, forKey: Keys.activityLevel)
        defaults.set(onboardingDate, forKey: Keys.onboardingDate)
        defaults.set(weekNumber, forKey: Keys.weekNumber)
        defaults.set(weeklyTarget, forKey: Keys.weeklyTarget)
        defaults.set(badgeTilesRequired, forKey: Keys.badgeTilesRequired)
        defaults.set(badgeTilesCompleted, forKey: Keys.badgeTilesCompleted)
        defaults.set(badgesEarned, forKey: Keys.badgesEarned)
        defaults.set(unlockedTileActivities, forKey: Keys.unlockedTileActivities)
        defaults.set(displayName, forKey: Keys.displayName)
        defaults.set(consecutiveWeeksMet, forKey: Keys.consecutiveWeeksMet)
        defaults.set(bestWeekStreak, forKey: Keys.bestWeekStreak)
        defaults.set(silentWeeksInARow, forKey: Keys.silentWeeksInARow)
        defaults.set(comebackNoticeTarget ?? 0, forKey: Keys.comebackNoticeTarget)
    }

    /// The "welcome back" note has been read.
    func dismissComebackNotice() {
        comebackNoticeTarget = nil
        persistProfile()
    }

    func completeOnboarding(
        age: Int,
        gender: UserGender,
        activity: ActivityLevel,
        weeklyTarget: Int,
        displayName: String? = nil
    ) {
        guard StokeLegal.allows(age: age) else { return }
        self.age = age
        self.gender = gender
        if let displayName {
            self.displayName = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        self.activityLevel = activity
        self.weeklyTarget = weeklyTarget
        self.onboardingDate = clock()
        self.weekNumber = 1
        self.onboardingComplete = true
        self.badgeTilesRequired = BadgeCycle.tilesRequired(badgeIndex: 0)
        self.badgeTilesCompleted = 0
        self.badgesEarned = 0
        self.unlockedTileActivities = 0
        self.silentWeeksInARow = 0
        self.comebackNoticeTarget = nil

        goalRules = Self.currentGoalRules
        defaults.set(goalRules, forKey: Keys.goalRules)
        openDoorsThrough = 0
        defaults.set(0, forKey: Keys.openDoorsThrough)
        oldStoresThrough = 0
        defaults.set(0, forKey: Keys.oldStoresThrough)
        anchor = IslandAnchor()
        vault?.erase()
        lastBackup = nil
        saveBuildOrder(HarborBuildOrder())
        defaults.set(Calendar.current.timeZone.identifier, forKey: Keys.timeZone)
        defaults.removeObject(forKey: Keys.lastRolloverPeriodEnd)
        defaults.removeObject(forKey: Keys.previousWeekEarned)
        defaults.removeObject(forKey: Keys.previousWeekTarget)
        defaults.removeObject(forKey: Keys.previousWeekMet)
        defaults.removeObject(forKey: Keys.beforeCloses)
        defaults.removeObject(forKey: Keys.reopening)
        persistProfile()
    }

    func updateProfile(age: Int, gender: UserGender, displayName: String? = nil) {
        self.age = age
        self.gender = gender
        if let displayName {
            self.displayName = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        persistProfile()
    }

    /// Erases everything Stoke saved on this device. Apple Health data isn't touched: Stoke only reads it.
    func deleteAllLocalData(modelContext: ModelContext) {
        eraseGeneration += 1
        refreshRerunRequested = false
        // The copies go first, so nothing can bring the data back.
        vault?.erase()
        anchor = IslandAnchor()
        lastBackup = nil
        // Recovery copies live beside the database, so the unreadable-store copies next to them go too.
        StokePersistence.eraseBrokenStores(in: vault?.directory.deletingLastPathComponent())
        health.forgetLiveReadings()
        liveChangesNeedSaving = false
        try? modelContext.delete(model: WeekHistoryRecord.self)
        try? modelContext.delete(model: DayPointsRecord.self)
        try? modelContext.delete(model: WeekRecapRecord.self)
        try? modelContext.save()

        if defaults === UserDefaults.standard, let bundleID = Bundle.main.bundleIdentifier {
            defaults.removePersistentDomain(forName: bundleID)
        } else {
            for key in defaults.dictionaryRepresentation().keys { defaults.removeObject(forKey: key) }
        }
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()

        closedWeeks = []
        unclosedWeeks = []
        landmarksRevealed = 0
        fortressRevealed = 0
        markVillageMoved()
        founder = nil
        shipwreckStart = false
        openDoorsThrough = 0
        oldStoresThrough = 0
        buildOrder = HarborBuildOrder()
        activityLedger = [:]
        ledgerNeedsSaving = false
        todayInputs = nil
        chestsOpened = []
        animalDays = []
        family.resetAll()

        onboardingComplete = false
        age = 0
        gender = .woman
        activityLevel = .sedentary
        onboardingDate = clock()
        weekNumber = 1
        weeklyTarget = 52
        metGoals = [:]
        badgeTilesRequired = BadgeCycle.tilesRequired(badgeIndex: 0)
        badgeTilesCompleted = 0
        badgesEarned = 0
        unlockedTileActivities = 0
        displayName = ""
        consecutiveWeeksMet = 0
        bestWeekStreak = 0
        silentWeeksInARow = 0
        comebackNoticeTarget = nil
        restingHeartRateBpm = nil
        healthDevice = nil
        lastLateCheck = nil
        lastOlderLateCheck = nil
        todayPoints = 0
        todayZoneMinutes = [:]
        weekPoints = 0
        dayPointsInPeriod = [:]
        cachedWeekPoints = nil
        pointsPeriodEnd = nil
        lastRefreshed = nil
        refreshError = nil
        healthProblem = nil
        healthAuthorizationFailed = false
        lastHeartRateSample = nil
        lastRefreshHeartRateSampleCount = 0
        earlierWeeksAreClosed = true
        goalRules = Self.currentGoalRules
        harborMemo = nil
    }

    func updateDisplayName(_ name: String) {
        displayName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        persistProfile()
    }

    /// Manual override (injury, travel, or a goal that's clearly off). Applies to the current week too, unless it's
    /// already met.
    func updateWeeklyTarget(_ target: Int) {
        var met: [String: Int] = [:]
        if goalMetThisWeek { met[String(HarborWeek.key(for: currentPeriod.end))] = periodTarget }
        if let week = unclosedWeeks.first, week.target > 0, week.points >= Double(week.target) { met[String(week.key)] = week.target }
        if weekPointsAreStale, unclosedWeeks.isEmpty, let pointsPeriodEnd {
            let goal = periodTarget(for: WeekPeriod.current(onboardingDate: onboardingDate, now: pointsPeriodEnd), week: weekNumber)
            if harborWeekPoints >= Double(goal) { met[String(HarborWeek.key(for: pointsPeriodEnd))] = goal }
        }
        metGoals = met
        defaults.set(metGoals, forKey: Keys.metGoals)
        weeklyTarget = min(max(target, WeekProgression.minimumTarget), WeekProgression.maximumTarget)
        defaults.set(clock(), forKey: Keys.goalSetByHandAt)
        persistProfile()
    }

    var greenDaysThisWeek: Int {
        GamificationEngine.greenDayCount(
            period: currentPeriod,
            periodTarget: periodTarget,
            pointsByDay: dayPointsInPeriod,
            weekNumber: weekNumber
        )
    }

    var weekCompletionPercent: Int {
        GamificationEngine.weekCompletionPercent(earned: weekPoints, target: periodTarget)
    }

    /// Which days of the current week were lit (moved at all), in order.
    func litDaysThisWeek() -> [Bool] {
        let calendar = Calendar.current
        return currentPeriod.datesInPeriod().map { (dayPointsInPeriod[calendar.startOfDay(for: $0)] ?? 0) >= 0.5 }
    }

    /// What goes out in a family link: this week, as a percent of your own goal.
    func familySnapshot() -> FamilySnapshot {
        let period = currentPeriod
        let lit = litDaysThisWeek()
        let harbor = harbor
        return FamilySnapshot(
            id: family.myID,
            name: displayName.isEmpty ? "Friend" : displayName,
            percent: weekCompletionPercent,
            earned: Int(weekPoints.rounded(.down)),
            target: periodTarget,
            streak: consecutiveWeeksMet,
            weekNumber: weekNumber,
            weekEnd: Calendar.current.startOfDay(for: period.end).timeIntervalSince1970,
            litDays: lit.filter { $0 }.count,
            days: period.dayCount,
            buildings: harbor.completedProjects.count,
            sentAt: clock().timeIntervalSince1970,
            landmarks: harbor.landmarks.count,
            boats: harbor.boats,
            villagers: harbor.villagers,
            founder: founder?.rawValue,
            collection: harbor.collection.setCounts
        )
    }

    func sharePayload() -> StokeSharePayload {
        let period = currentPeriod
        return GamificationEngine.makeSharePayload(
            displayName: displayName,
            weekNumber: weekNumber,
            earned: weekPoints,
            target: periodTarget,
            streak: consecutiveWeeksMet,
            dateRange: WeekHistoryFormatting.dateRange(start: period.start, end: period.end),
            periodEnd: period.end,
            issuedAt: lastRefreshed ?? clock(),
            harborBuilds: harbor.completedProjects.count,
            harborLandmarks: harbor.landmarks.count,
            litDays: litDaysThisWeek(),
            dayLetters: period.datesInPeriod().map { Self.dayLetter(for: $0) },
            earnedFraction: actualProgressFraction()
        )
    }

    nonisolated static func dayLetter(for date: Date) -> String {
        ["S", "M", "T", "W", "T", "F", "S"][Calendar.current.component(.weekday, from: date) - 1]
    }

    func shareProgressUIImage(island: UIImage? = nil) -> UIImage? {
        let payload = sharePayload()
        let card = StokeShareCardView(payload: payload, island: island)
        let renderer = ImageRenderer(content: card)
        renderer.scale = 3
        return renderer.uiImage
    }

    /// False while an earlier week is still waiting to be closed (Health errored, phone locked, or data not trusted yet).
    /// The goal shown for the new week is the old one until that week closes, so a build shouldn't be granted against it.
    private var earlierWeeksAreClosed = true

    private var refreshInFlight: Task<Void, Never>?
    /// Set when someone asks for a refresh while one is running (new heart-rate samples may have landed
    /// after that pass already read Health), so the running pass goes around once more.
    private var refreshRerunRequested = false

    /// Changes whenever everything is deleted, so a refresh already under way can't write it back.
    @ObservationIgnored private var eraseGeneration = 0

    func refresh(modelContext: ModelContext) async {
        guard onboardingComplete else { return }
        // Always mark "need a pass." If a refresh is already running, join it — the in-flight loop
        // keeps going until this flag stays clear. Fixes a race where Watch samples landed after
        // the last Health read but before refreshInFlight was cleared, and the joiner returned
        // without ever reading them (looked like "Health has HR, Stoke doesn't").
        refreshRerunRequested = true
        if let flight = refreshInFlight {
            await flight.value
            return
        }
        let flight = Task { @MainActor in
            while self.refreshRerunRequested, self.onboardingComplete {
                self.refreshRerunRequested = false
                let generation = self.eraseGeneration
                await self.executeRefreshPass(modelContext: modelContext)
                if generation != self.eraseGeneration, !self.onboardingComplete {
                    self.deleteAllLocalData(modelContext: modelContext)
                }
            }
            if !self.onboardingComplete { self.refreshRerunRequested = false }
            self.refreshInFlight = nil
            // Someone may have requested another pass in the gap after the while-check and before nil —
            // start a fresh flight rather than dropping those samples.
            if self.refreshRerunRequested {
                Task { await self.refresh(modelContext: modelContext) }
            }
        }
        refreshInFlight = flight
        await flight.value
    }

    /// Today as Health last described it. Live readings are scored on top of this in memory.
    @ObservationIgnored private var todayInputs: (dayStart: Date, inputs: DayInputs)?
    @ObservationIgnored private var lastLiveSave: Date = .distantPast
    @ObservationIgnored private var liveChangesNeedSaving = false
    static let liveSaveInterval: TimeInterval = 15

    /// Rescores today for live readings, about once a second during a session. It never waits on Health, not even when
    /// a full refresh is running, so effort shows up as it happens. Health is asked only if today hasn't been read yet.
    func refreshLive(modelContext: ModelContext) async {
        guard onboardingComplete else { return }
        let todayStart = Calendar.current.startOfDay(for: clock())
        if weekPointsAreStale || (todayInputs?.dayStart != todayStart && refreshInFlight == nil) {
            // A new week, a new day, or a cold launch: the old numbers can't be added to.
            await refresh(modelContext: modelContext)
        }
        rescoreToday(modelContext: modelContext)
    }

    /// Scores today from memory. Today's number only ever goes up: a reading can add effort, never take it away.
    private func rescoreToday(modelContext: ModelContext) {
        guard onboardingComplete, !weekPointsAreStale else { return }
        let calendar = Calendar.current
        let now = clock()
        let todayStart = calendar.startOfDay(for: now)
        guard currentPeriod.datesInPeriod().contains(where: { calendar.isDate($0, inSameDayAs: now) }) else { return }

        let live = health.liveReadings(from: todayStart, to: now)
        guard !live.isEmpty else { return }
        hydrateFromCacheIfNeeded(modelContext: modelContext)
        var inputs = todayInputs.flatMap { $0.dayStart == todayStart ? $0.inputs : nil } ?? DayInputs()
        inputs.readings = merge(inputs.readings, live)
        let score = DayScore.make(inputs, from: todayStart, to: now, zones: zones)

        let before = dayPointsInPeriod[todayStart] ?? 0
        let points = max(score.points, before)
        if points != before || dayPointsInPeriod[todayStart] == nil {
            dayPointsInPeriod[todayStart] = points
            weekPoints = dayPointsInPeriod.values.reduce(0, +)
            todayPoints = points
            liveChangesNeedSaving = true
        }
        pointsPeriodEnd = currentPeriod.end
        cachedWeekPoints = nil
        if todayZoneMinutes != score.zoneMinutes { todayZoneMinutes = score.zoneMinutes }
        recordActivity(score.activity, day: todayStart)
        welcomeAnimal(day: todayStart, points: points)
        if now.timeIntervalSince(lastLiveSave) >= Self.liveSaveInterval { saveLiveProgress(modelContext: modelContext) }
    }

    /// Two lists already in time order, combined in one pass.
    private func merge(_ a: [HeartRateReading], _ b: [HeartRateReading]) -> [HeartRateReading] {
        guard !a.isEmpty else { return b }
        var result: [HeartRateReading] = []
        result.reserveCapacity(a.count + b.count)
        var i = 0, j = 0
        while i < a.count || j < b.count {
            if j == b.count || (i < a.count && a[i].start <= b[j].start) {
                result.append(a[i]); i += 1
            } else {
                result.append(b[j]); j += 1
            }
        }
        return result
    }

    /// Writes live progress to disk. Also call when a session ends or the app is about to be suspended.
    func saveLiveProgress(modelContext: ModelContext) {
        lastLiveSave = clock()
        guard onboardingComplete, liveChangesNeedSaving else { return }
        liveChangesNeedSaving = false
        let todayStart = Calendar.current.startOfDay(for: clock())
        if let points = dayPointsInPeriod[todayStart] {
            let saved = fetchDayRecord(dayStart: todayStart, context: modelContext)?.points ?? 0
            // A live save must not raise a day back to the old overcount while that day is being scored again.
            let written = defaults.bool(forKey: Keys.rescoreAfterSparseFix) ? points : max(points, saved)
            upsertDayRecord(dayStart: todayStart, points: written, context: modelContext)
        }
        saveHarborCache()
        saveActivityLedgerIfNeeded()
        try? modelContext.save()
    }

    private func loadClosedWeeks(modelContext: ModelContext) {
        let descriptor = FetchDescriptor<WeekHistoryRecord>(sortBy: [SortDescriptor(\.endDate)])
        guard let records = try? modelContext.fetch(descriptor) else { return }
        closedWeeks = records.map {
            HarborWeek(
                points: $0.pointsEarned,
                met: $0.metTarget,
                key: HarborWeek.key(for: $0.endDate),
                activity: activity(from: $0.startDate, through: $0.endDate),
                target: $0.periodTarget
            )
        }

        let calendar = Calendar.current
        let currentStart = calendar.startOfDay(for: currentPeriod.start)
        let lastClosed = defaults.object(forKey: Keys.lastRolloverPeriodEnd) as? Date
        let firstOpenDay = lastClosed
            .flatMap { calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: $0)) }
            ?? calendar.startOfDay(for: onboardingDate)
        guard firstOpenDay < currentStart else {
            unclosedWeeks = []
            return
        }
        let days = FetchDescriptor<DayPointsRecord>(
            predicate: #Predicate { $0.dayStart >= firstOpenDay && $0.dayStart < currentStart }
        )
        // Grouped by the week each day belongs to, so each waiting week seeds its own chests.
        var byWeek: [Date: Double] = [:]
        for record in (try? modelContext.fetch(days)) ?? [] {
            let end = calendar.startOfDay(for: WeekPeriod.current(onboardingDate: onboardingDate, now: record.dayStart).end)
            byWeek[end, default: 0] += max(record.points, 0)
        }
        // Only the first waiting week's goal is settled: closing it can change the goal of the ones after.
        let first = byWeek.keys.min()
        unclosedWeeks = byWeek.keys.sorted().map { end in
            HarborWeek(
                points: byWeek[end] ?? 0,
                met: false,
                closed: false,
                key: HarborWeek.key(for: end),
                activity: activity(forWeekEnding: end),
                target: end == first ? periodTarget(for: WeekPeriod.current(onboardingDate: onboardingDate, now: end), week: weekNumber) : 0
            )
        }
    }

    private func executeRefreshPass(modelContext: ModelContext) async {
        isRefreshing = true
        refreshError = nil
        defer { isRefreshing = false }

        // Show saved numbers immediately, so the ring is never empty while Health is still answering
        // (or if it never does).
        recoverHistoryIfLost(modelContext: modelContext)
        followTimeZone(modelContext: modelContext)
        hydrateFromCacheIfNeeded(modelContext: modelContext)

        // A failed permission call must not skip the rest: closing weeks and the cache fallback still work.
        do {
            try await health.requestAuthorization()
            healthAuthorizationFailed = false
        } catch {
            refreshError = error.localizedDescription
            healthAuthorizationFailed = true
        }

        // Poke Health before scoring — opening a short recent query encourages Watch sync the same way
        // opening the Health app does, and warms the process before day-by-day reads.
        _ = try? await health.heartRateReadings(
            from: clock().addingTimeInterval(-3 * 3600),
            to: clock()
        )
        _ = try? await health.latestHeartRateSampleDate()
        _ = try? await health.latestWorkoutEndDate()

        await refreshRestingHeartRateFromHealth()
        await countLateData(modelContext: modelContext)
        await performRolloverIfNeeded(modelContext: modelContext)
        await reloadPoints(modelContext: modelContext)
        if sendsPaceNudges { await PaceNudgeService.shared.maybeSendOffPaceNudge(
            weekPoints: weekPoints,
            expectedPoints: expectedPointsSoFar(),
            periodTarget: periodTarget,
            weekNumber: weekNumber,
            period: currentPeriod
        ) }
        lastRefreshed = clock()
        await health.enableBackgroundDeliveryForTrackedTypesIfPossible()
    }

    /// Fills this week's points from the saved per-day cache before the first Health read lands.
    private func hydrateFromCacheIfNeeded(modelContext: ModelContext) {
        guard lastRefreshed == nil, dayPointsInPeriod.isEmpty else { return }
        loadClosedWeeks(modelContext: modelContext)
        let calendar = Calendar.current
        var byDay: [Date: Double] = [:]
        for day in currentPeriod.datesInPeriod() {
            let dayStart = calendar.startOfDay(for: day)
            if let cached = fetchDayRecord(dayStart: dayStart, context: modelContext) {
                byDay[dayStart] = cached.points
            }
        }
        guard !byDay.isEmpty else { return }
        dayPointsInPeriod = byDay
        weekPoints = byDay.values.reduce(0, +)
        pointsPeriodEnd = currentPeriod.end
        cachedWeekPoints = nil
        todayPoints = byDay[calendar.startOfDay(for: clock())] ?? 0
    }

    /// One day's points from Health, never worse than what was already saved for that day.
    /// - `points` is nil only when Health couldn't be read and nothing was cached.
    private struct DayReading {
        var points: Double?
        var zoneMinutes: [String: Double]?
        var sampleCount = 0
        var readFailed = false
        /// True when `points` is a saved value written after the day had ended, so it can't be missing a late
        /// workout. A value saved mid-week is only a snapshot of that moment.
        var savedValueIsComplete = false
    }

    private func readDay(dayStart: Date, dayEnd: Date, context: ModelContext) async -> DayReading {
        let cached = fetchDayRecord(dayStart: dayStart, context: context)
        do {
            let inputs = try await health.dayInputs(from: dayStart, to: dayEnd)
            if Calendar.current.isDate(dayStart, inSameDayAs: clock()) {
                var sorted = inputs
                sorted.readings = HeartRateScoring.dedupe(inputs.readings)
                todayInputs = (dayStart, sorted)
            }
            let result = DayScore.make(inputs, from: dayStart, to: dayEnd, zones: zones)
            // Lift-only days often have 0 HR samples (phone workout / Watch between sets). Treat lift
            // minutes as a real signal so we never discard a fresh lift in favor of an older cache,
            // and never wipe a saved day when Health briefly returns empty.
            let liftMinutes = result.zoneMinutes["lift"] ?? 0
            let hasFreshSignal = result.sampleCount > 0 || liftMinutes > 0 || result.points > 0
            if !hasFreshSignal, let cached, cached.points > 0 {
                // Health answered "nothing" for a day we already scored. Revoked access, a mid-sync Watch,
                // or a read hiccup all look like an empty result. Keep the saved score rather than zeroing it.
                return DayReading(points: cached.points, savedValueIsComplete: (cached.lastRefreshed ?? .distantPast) >= dayEnd)
            }
            if let cached, cached.points > result.points, !hasFreshSignal {
                return DayReading(points: cached.points, savedValueIsComplete: (cached.lastRefreshed ?? .distantPast) >= dayEnd)
            }
            // Prefer the better of fresh vs saved when both exist (Watch backlog can raise a day later).
            // After the sparse-reading fix, a successful read replaces the old score even when it is lower.
            let replacingOldScore = defaults.bool(forKey: Keys.rescoreAfterSparseFix) && hasFreshSignal
            let points = replacingOldScore ? result.points : max(result.points, cached?.points ?? 0)
            upsertDayRecord(dayStart: dayStart, points: points, context: context)
            recordActivity(result.activity, day: dayStart)
            return DayReading(
                points: points,
                zoneMinutes: result.zoneMinutes,
                sampleCount: result.sampleCount,
                savedValueIsComplete: false
            )
        } catch {
            return DayReading(
                points: cached?.points,
                readFailed: true,
                savedValueIsComplete: cached.map { ($0.lastRefreshed ?? .distantPast) >= dayEnd } ?? false
            )
        }
    }

    private func refreshRestingHeartRateFromHealth() async {
        do {
            if let median = try await health.medianRestingHeartRateBpm(now: clock()) {
                restingHeartRateBpm = median
                defaults.set(median, forKey: Keys.restingHeartRateBpm)
            }
        } catch {
            // Keep last cached value so zones stay stable if Health is temporarily unavailable.
        }
    }

    private func reloadPoints(modelContext: ModelContext) async {
        let period = currentPeriod
        let calendar = Calendar.current
        var weekTotal: Double = 0
        var byDay: [Date: Double] = [:]
        var freshQuerySuccessCount = 0
        var freshQueryFailureCount = 0
        var totalHeartRateSamples = 0
        var zoneMinutesToday: [String: Double]?
        loadClosedWeeks(modelContext: modelContext)

        for day in period.datesInPeriod() {
            let dayStart = calendar.startOfDay(for: day)
            let dayEnd: Date
            if calendar.isDate(day, inSameDayAs: clock()) {
                dayEnd = clock()
            } else if let next = calendar.date(byAdding: .day, value: 1, to: dayStart) {
                dayEnd = next
            } else {
                continue
            }

            let reading = await readDay(dayStart: dayStart, dayEnd: dayEnd, context: modelContext)
            if reading.readFailed {
                freshQueryFailureCount += 1
            } else {
                freshQuerySuccessCount += 1
                totalHeartRateSamples += reading.sampleCount
            }
            if let points = reading.points {
                byDay[dayStart] = points
                weekTotal += points
            }
            if calendar.isDate(day, inSameDayAs: clock()), let zoneMinutes = reading.zoneMinutes {
                zoneMinutesToday = zoneMinutes
            }
        }

        // Live ticks keep scoring while this reads Health, so today may already be further along than what was read.
        // The sparse-reading rescore is the exception: the cached total is the old overcount, and putting it back
        // would undo the lower score that was just written.
        let todayStart = calendar.startOfDay(for: clock())
        let keepingOldToday = defaults.bool(forKey: Keys.rescoreAfterSparseFix)
        if !keepingOldToday, !weekPointsAreStale, pointsPeriodEnd != nil, let shown = dayPointsInPeriod[todayStart], shown > (byDay[todayStart] ?? 0) {
            weekTotal += shown - (byDay[todayStart] ?? 0)
            byDay[todayStart] = shown
            liveChangesNeedSaving = true
        }
        dayPointsInPeriod = byDay
        weekPoints = weekTotal
        pointsPeriodEnd = period.end
        cachedWeekPoints = nil
        todayPoints = byDay[calendar.startOfDay(for: clock())] ?? 0
        todayZoneMinutes = zoneMinutesToday ?? [:]
        rescoreToday(modelContext: modelContext)
        welcomeEarlierAnimals(modelContext: modelContext)
        for (day, points) in dayPointsInPeriod { welcomeAnimal(day: day, points: points) }
        // Nothing stood on the old plan, so there's nothing to watch move.
        if villagePlan < Self.currentVillagePlan, freshQueryFailureCount == 0, harbor.isCampStage || harbor.completedProjects.isEmpty {
            markVillageMoved()
        }
        saveHarborCache()
        saveActivityLedgerIfNeeded()

        lastRefreshHeartRateSampleCount = totalHeartRateSamples

        if freshQuerySuccessCount == 0, freshQueryFailureCount > 0 {
            refreshError = "Could not read Apple Health right now. Showing last saved points."
        } else if freshQueryFailureCount > 0 {
            refreshError = "Some days did not refresh. Pull down to try again."
        } else if freshQuerySuccessCount > 0 {
            defaults.set(false, forKey: Keys.rescoreAfterSparseFix)
        }
        // Only judge Health when it answered every question: an error says nothing about the Watch.
        if freshQueryFailureCount == 0 {
            do {
                lastHeartRateSample = try await health.latestHeartRateSampleDate()
                healthDevice = await health.latestHeartRateDevice()
                let latestWorkout = try? await health.latestWorkoutEndDate()
                let latestResting = try? await health.latestRestingHeartRateSampleDate()
                let latestSteps = try? await health.latestStepSampleDate()
                healthProblem = HealthProblem.judge(
                    latestSample: lastHeartRateSample,
                    latestWorkout: latestWorkout,
                    latestResting: latestResting,
                    latestSteps: latestSteps,
                    now: clock()
                )
            } catch {
                healthProblem = nil
            }
        } else {
            // A read error alone may be transient, but a failed permission request is a setup problem worth showing.
            healthProblem = healthAuthorizationFailed && freshQuerySuccessCount == 0 ? .nothingAtAll : nil
        }
        if (try? modelContext.save()) != nil { keepSave(modelContext: modelContext) }
    }

    /// Called as the app leaves the screen.
    func saveEverything(modelContext: ModelContext) {
        saveLiveProgress(modelContext: modelContext)
        saveActivityLedgerIfNeeded()
        guard lastRefreshed != nil, refreshInFlight == nil, (try? modelContext.save()) != nil else { return }
        keepSave(modelContext: modelContext)
    }

    // MARK: Late data

    /// Everything closing a week changes, as it was just before. Garmin, Whoop and Hume only reach Health once their own
    /// app is opened, often days later, so a week can close before its workouts arrive. With this it closes again,
    /// exactly as if they had been on time.
    private struct BeforeClose: Codable {
        var weekEnd: Date
        var closedAt: Date
        var lastRollover: Date?
        var weekNumber: Int
        var weeklyTarget: Int
        var goalRules: Int
        var consecutiveWeeksMet: Int
        var silentWeeksInARow: Int
        var badgeTilesRequired: Int
        var badgeTilesCompleted: Int
        var badgesEarned: Int
        var unlockedTileActivities: Int
        var previousWeekEarned: Double?
        var previousWeekTarget: Int?
        var previousWeekMet: Bool?
    }

    /// What was on screen when a closed week was opened again. Saved first, so being killed partway loses none of it.
    private struct Reopening: Codable {
        var weekEnd: Date
        var goal: Int
        var weekKey: String
        var weekGoal: Int
        var streak: Int
        var comeback: Int?
        var changedByHand: Bool
    }

    /// Garmin backfills Health up to two weeks when sharing is turned on.
    private static let lateDataDays = 14
    private static let lateCheckInterval: TimeInterval = 60
    private static let olderLateCheckInterval: TimeInterval = 30 * 60
    /// Less than this is the same week scored a hair differently, say because resting heart rate moved.
    private static let latePointsWorthReopening = 5.0

    @ObservationIgnored private var lastLateCheck: Date?
    @ObservationIgnored private var lastOlderLateCheck: Date?

    private var beforeCloses: [BeforeClose] {
        get { defaults.data(forKey: Keys.beforeCloses).flatMap { try? JSONDecoder().decode([BeforeClose].self, from: $0) } ?? [] }
        set { if let data = try? JSONEncoder().encode(newValue) { defaults.set(data, forKey: Keys.beforeCloses) } }
    }

    private func rememberBeforeClosing(_ period: WeekPeriod) {
        // Already there if the app was killed halfway through closing this week: the first one is the true "before".
        guard !beforeCloses.contains(where: { $0.weekEnd == period.end }) else { return }
        let before = BeforeClose(
            weekEnd: period.end,
            closedAt: clock(),
            lastRollover: defaults.object(forKey: Keys.lastRolloverPeriodEnd) as? Date,
            weekNumber: weekNumber,
            weeklyTarget: weeklyTarget,
            goalRules: goalRules,
            consecutiveWeeksMet: consecutiveWeeksMet,
            silentWeeksInARow: silentWeeksInARow,
            badgeTilesRequired: badgeTilesRequired,
            badgeTilesCompleted: badgeTilesCompleted,
            badgesEarned: badgesEarned,
            unlockedTileActivities: unlockedTileActivities,
            previousWeekEarned: defaults.object(forKey: Keys.previousWeekEarned) as? Double,
            previousWeekTarget: defaults.object(forKey: Keys.previousWeekTarget) as? Int,
            previousWeekMet: defaults.object(forKey: Keys.previousWeekMet) as? Bool
        )
        beforeCloses = Array((beforeCloses + [before]).suffix(4))
    }

    /// Looks again at weeks that closed lately, and closes them over if more has arrived since.
    private func countLateData(modelContext: ModelContext) async {
        guard isProtectedDataAvailable() else { return }
        let calendar = Calendar.current
        let now = clock()
        // Reading old weeks can wait until a workout is over.
        guard health.liveReadings(from: now.addingTimeInterval(-60), to: now).isEmpty else { return }
        let recent = beforeCloses.filter {
            (calendar.dateComponents([.day], from: calendar.startOfDay(for: $0.weekEnd), to: now).day ?? .max) <= Self.lateDataDays
        }
        guard let newest = recent.last else { return }
        func isDue(_ last: Date?, every interval: TimeInterval) -> Bool { last.map { now < $0 || now.timeIntervalSince($0) >= interval } ?? true }
        guard isDue(lastLateCheck, every: Self.lateCheckInterval) else { return }
        lastLateCheck = now
        let checkAll = isDue(lastOlderLateCheck, every: Self.olderLateCheckInterval)
        if checkAll { lastOlderLateCheck = now }

        let interrupted = defaults.data(forKey: Keys.reopening).flatMap { try? JSONDecoder().decode(Reopening.self, from: $0) }
        var known: [Date: ClosingWeek] = [:]
        var reopenFrom: BeforeClose?
        for week in recent where checkAll || week.weekEnd == newest.weekEnd || reopenFrom != nil {
            let period = WeekPeriod.current(onboardingDate: onboardingDate, now: week.weekEnd)
            // Every week from the late one on is read before anything changes, so a failed read leaves it all as it was.
            guard let closing = await archivedDayPoints(for: period, modelContext: modelContext) else { return }
            known[week.weekEnd] = closing
            if reopenFrom == nil, week.weekEnd == interrupted?.weekEnd || cameLate(closing, weekEnd: week.weekEnd, modelContext: modelContext) {
                reopenFrom = week
            }
        }
        if let reopenFrom { await reopen(from: reopenFrom, known: known, interrupted: interrupted, modelContext: modelContext) }
    }

    private func cameLate(_ closing: ClosingWeek, weekEnd: Date, modelContext: ModelContext) -> Bool {
        let points = closing.pointsByDay.values.reduce(0, +)
        let descriptor = FetchDescriptor<WeekHistoryRecord>(predicate: #Predicate { $0.endDate == weekEnd })
        guard let record = try? modelContext.fetch(descriptor).first else { return points >= Self.latePointsWorthReopening }
        return points >= record.pointsEarned + Self.latePointsWorthReopening || (!record.metTarget && points >= Double(record.periodTarget))
    }

    /// Goes back to just before `first` closed and closes it and every week since again. Nothing already shown is taken
    /// back: goals stay as they were for those weeks and this one, and streaks only grow.
    private func reopen(from first: BeforeClose, known: [Date: ClosingWeek], interrupted: Reopening?, modelContext: ModelContext) async {
        let shown = Reopening(
            weekEnd: first.weekEnd,
            goal: max(weeklyTarget, interrupted?.goal ?? 0),
            weekKey: String(HarborWeek.key(for: currentPeriod.end)),
            weekGoal: periodTarget,
            streak: max(consecutiveWeeksMet, interrupted?.streak ?? 0),
            comeback: comebackNoticeTarget ?? interrupted?.comeback,
            changedByHand: interrupted?.changedByHand ?? false
                || (defaults.object(forKey: Keys.goalSetByHandAt) as? Date).map { $0 >= first.closedAt } ?? false
        )
        guard let saved = try? JSONEncoder().encode(shown) else { return }
        let start = first.weekEnd
        let records = (try? modelContext.fetch(FetchDescriptor<WeekHistoryRecord>(predicate: #Predicate { $0.endDate >= start }))) ?? []
        let recaps = (try? modelContext.fetch(FetchDescriptor<WeekRecapRecord>(predicate: #Predicate { $0.endDate >= start }))) ?? []

        // If the app is killed partway, the next refresh sees this and starts over from the same place.
        for record in records { metGoals[String(HarborWeek.key(for: record.endDate))] = record.periodTarget }
        metGoals[shown.weekKey] = shown.weekGoal
        defaults.set(metGoals, forKey: Keys.metGoals)
        defaults.set(saved, forKey: Keys.reopening)

        for record in records { modelContext.delete(record) }
        for recap in recaps { modelContext.delete(recap) }

        weekNumber = first.weekNumber
        weeklyTarget = first.weeklyTarget
        goalRules = first.goalRules
        consecutiveWeeksMet = first.consecutiveWeeksMet
        silentWeeksInARow = first.silentWeeksInARow
        badgeTilesRequired = first.badgeTilesRequired
        badgeTilesCompleted = first.badgeTilesCompleted
        badgesEarned = first.badgesEarned
        unlockedTileActivities = first.unlockedTileActivities
        comebackNoticeTarget = nil
        restore(first.previousWeekEarned, forKey: Keys.previousWeekEarned)
        restore(first.previousWeekTarget, forKey: Keys.previousWeekTarget)
        restore(first.previousWeekMet, forKey: Keys.previousWeekMet)
        restore(first.lastRollover, forKey: Keys.lastRolloverPeriodEnd)
        beforeCloses.removeAll { $0.weekEnd > first.weekEnd }

        await performRolloverIfNeeded(modelContext: modelContext, known: known)

        // This week keeps the goal it was shown. A higher one, now deserved, starts next week.
        weeklyTarget = shown.changedByHand ? shown.goal : max(weeklyTarget, shown.goal)
        consecutiveWeeksMet = max(consecutiveWeeksMet, shown.streak)
        bestWeekStreak = max(bestWeekStreak, consecutiveWeeksMet)
        if silentWeeksInARow >= LapsePolicy.silentWeeksBeforeEasing { comebackNoticeTarget = shown.comeback }
        metGoals = [shown.weekKey: shown.weekGoal]
        defaults.set(metGoals, forKey: Keys.metGoals)
        persistProfile()
        try? modelContext.save()
        defaults.removeObject(forKey: Keys.reopening)
    }

    private func restore(_ value: Any?, forKey key: String) {
        if let value { defaults.set(value, forKey: key) } else { defaults.removeObject(forKey: key) }
    }

    /// `known` are weeks already read, by week end, so closing them again doesn't wait on Health.
    private func performRolloverIfNeeded(modelContext: ModelContext, known: [Date: ClosingWeek] = [:]) async {
        // Published once at the end, so the harbor's landmark for this week doesn't flicker off mid-refresh.
        var closed = false
        defer { earlierWeeksAreClosed = closed }
        // Health data is encrypted while the phone is locked (background delivery); closing a week then would read zeros.
        let calendar = Calendar.current
        let now = clock()
        guard isProtectedDataAvailable() else {
            // An earlier week still to close keeps this week's landmark waiting. With none, a locked phone changes nothing.
            let start = calendar.startOfDay(for: currentPeriod.start)
            let nextToClose = (defaults.object(forKey: Keys.lastRolloverPeriodEnd) as? Date)
                .flatMap { calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: $0)) } ?? calendar.startOfDay(for: onboardingDate)
            closed = nextToClose >= start
            return
        }

        var checkDate = onboardingDate
        if let lastClosed = defaults.object(forKey: Keys.lastRolloverPeriodEnd) as? Date,
           let dayAfterClosed = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: lastClosed)) {
            checkDate = dayAfterClosed
        }

        while true {
            let period = WeekPeriod.current(onboardingDate: onboardingDate, now: checkDate)
            let periodEndDay = calendar.startOfDay(for: period.end)
            guard let dayAfterPeriod = calendar.date(byAdding: .day, value: 1, to: periodEndDay) else { break }

            if now < dayAfterPeriod {
                closed = true
                break
            }

            if let lastClosed = defaults.object(forKey: Keys.lastRolloverPeriodEnd) as? Date,
               calendar.startOfDay(for: lastClosed) >= periodEndDay {
                // This week is already closed. Keep walking; stopping here would freeze every later week.
                if dayAfterPeriod <= checkDate { break }
                checkDate = dayAfterPeriod
                continue
            }

            var closingWeek = known[period.end]
            if closingWeek == nil { closingWeek = await archivedDayPoints(for: period, modelContext: modelContext) }
            guard let closing = closingWeek else {
                // Retry on a later refresh instead of locking in a week that looks empty.
                break
            }
            let pointsByDay = closing.pointsByDay
            rememberBeforeClosing(period)

            if closing.silent {
                // Not a missed week: Health held no heart rate at all, which a broken Watch and a week off look like.
                // Pause instead: no history entry, streak and week number stay put, nothing is granted.
                pausePeriod()
                persistProfile()
            } else if weekAlreadyArchived(period, modelContext: modelContext) {
                // A previous run saved this week's record but was interrupted before marking it closed.
                // Don't count it (or its streak step) twice.
            } else {
                archivePeriod(period, pointsByDay: pointsByDay, modelContext: modelContext)
                // History first, then the profile it changed, then the "closed" marker. If the app is killed
                // between steps, the next run re-checks and never double counts a week.
                do { try modelContext.save() } catch {
                    // Not on disk, so not closed. The next refresh tries again from the same place.
                    modelContext.rollback()
                    loadPersistedState()
                    break
                }
                persistProfile()
            }
            defaults.set(period.end, forKey: Keys.lastRolloverPeriodEnd)
            checkDate = dayAfterPeriod
        }

        try? modelContext.save()
    }

    private func weekAlreadyArchived(_ period: WeekPeriod, modelContext: ModelContext) -> Bool {
        let periodEnd = period.end
        let descriptor = FetchDescriptor<WeekHistoryRecord>(
            predicate: #Predicate { $0.endDate == periodEnd }
        )
        return ((try? modelContext.fetchCount(descriptor)) ?? 0) > 0
    }

    /// A silent week: remember it, and after a long enough silence ease the goal once so coming back is winnable.
    private func pausePeriod() {
        silentWeeksInARow += 1
        guard silentWeeksInARow == LapsePolicy.silentWeeksBeforeEasing else { return }
        let eased = LapsePolicy.easedTarget(current: weeklyTarget)
        guard eased < weeklyTarget else { return }
        weeklyTarget = eased
        comebackNoticeTarget = eased
    }

    private func archivePeriod(_ period: WeekPeriod, pointsByDay: [Date: Double], modelContext: ModelContext) {
        silentWeeksInARow = 0
        let target = periodTarget(for: period, week: weekNumber)
        let earned = pointsByDay.values.reduce(0, +)
        let met = earned >= Double(target)
        let greenDays = GamificationEngine.greenDayCount(
            period: period,
            periodTarget: target,
            pointsByDay: pointsByDay,
            weekNumber: weekNumber
        )

        let record = WeekHistoryRecord(
            weekNumber: weekNumber,
            fullWeekTarget: weeklyTarget,
            periodTarget: target,
            pointsEarned: earned,
            startDate: period.start,
            endDate: period.end,
            dayCount: period.dayCount,
            metTarget: met,
            wasRecalibrated: false,
            greenDayCount: greenDays
        )
        modelContext.insert(record)
        let recentWeeks = recentFullWeeks(modelContext: modelContext)

        let prevEarned = defaults.object(forKey: Keys.previousWeekEarned) as? Double
        let prevTarget = defaults.object(forKey: Keys.previousWeekTarget) as? Int
        let prevMet = defaults.object(forKey: Keys.previousWeekMet) as? Bool

        var nextTargetAfterWeek: Int?
        var wasRecalibrated = false
        var wasEased = false

        if met {
            consecutiveWeeksMet += 1
            bestWeekStreak = max(bestWeekStreak, consecutiveWeeksMet)
            let result = WeekProgression.nextTarget(
                current: weeklyTarget,
                earned: earned,
                periodTarget: target,
                dayCount: period.dayCount,
                weekNumber: weekNumber,
                previousWeekEarned: prevEarned,
                previousWeekTarget: prevTarget,
                previousWeekMet: prevMet,
                recentWeeks: recentWeeks
            )
            weeklyTarget = result.target
            if goalRules < Self.currentGoalRules, weekNumber == 1 {
                // Started under the old, low goals and beat the first one: step up to where a new player starts now.
                weeklyTarget = max(weeklyTarget, OnboardingCalibrator.startingTarget(age: age, activityLevel: activityLevel))
            }
            goalRules = Self.currentGoalRules
            defaults.set(goalRules, forKey: Keys.goalRules)
            nextTargetAfterWeek = weeklyTarget
            wasRecalibrated = result.wasRecalibrated
            record.wasRecalibrated = result.wasRecalibrated
            awardBadgeTileProgress()
            weekNumber += 1
        } else {
            consecutiveWeeksMet = 0
            if let eased = WeekProgression.targetAfterMiss(
                current: weeklyTarget,
                previousWeekMet: prevMet,
                recentWeeks: recentWeeks,
                floor: min(WeekProgression.healthyMinimum, OnboardingCalibrator.startingTarget(age: age, activityLevel: activityLevel))
            ) {
                weeklyTarget = eased
                nextTargetAfterWeek = eased
                wasEased = true
            }
        }

        let recap = WeekRecapRecord(
            weekNumber: record.weekNumber,
            pointsEarned: earned,
            periodTarget: target,
            metTarget: met,
            greenDayCount: greenDays,
            dayCount: period.dayCount,
            nextWeeklyTarget: nextTargetAfterWeek,
            wasRecalibrated: wasRecalibrated,
            summary: GamificationEngine.recapSummary(
                weekNumber: record.weekNumber,
                earned: earned,
                target: target,
                met: met,
                nextWeeklyTarget: nextTargetAfterWeek,
                wasRecalibrated: wasRecalibrated,
                wasEased: wasEased
            ),
            endDate: period.end
        )
        modelContext.insert(recap)

        defaults.set(earned, forKey: Keys.previousWeekEarned)
        defaults.set(target, forKey: Keys.previousWeekTarget)
        defaults.set(met, forKey: Keys.previousWeekMet)
    }

    /// Points in the last few full weeks, oldest first, the one just closed included. A short first week
    /// says nothing about a normal one, and neither does a week off.
    private func recentFullWeeks(modelContext: ModelContext) -> [Double] {
        var descriptor = FetchDescriptor<WeekHistoryRecord>(
            predicate: #Predicate { $0.dayCount >= 7 && $0.pointsEarned > 0 },
            sortBy: [SortDescriptor(\.endDate, order: .reverse)]
        )
        descriptor.fetchLimit = WeekProgression.weeksRemembered
        return ((try? modelContext.fetch(descriptor)) ?? []).map(\.pointsEarned).reversed()
    }

    /// Fresh Health numbers per day, falling back to the points cached during the week.
    /// Nil means Health couldn't be read and the week ended recently — better to wait than archive zeros.
    private func archivedDayPoints(for period: WeekPeriod, modelContext: ModelContext) async -> ClosingWeek? {
        let calendar = Calendar.current
        var byDay: [Date: Double] = [:]
        var unreadableDays = 0
        var totalSamples = 0
        for day in period.datesInPeriod() {
            let dayStart = calendar.startOfDay(for: day)
            let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? dayStart
            let reading = await readDay(dayStart: dayStart, dayEnd: dayEnd, context: modelContext)
            if let points = reading.points {
                byDay[dayStart] = points
            }
            // A failed read that fell back to a mid-week snapshot is as untrustworthy as no number at all.
            if reading.points == nil || (reading.readFailed && !reading.savedValueIsComplete) {
                unreadableDays += 1
            }
            totalSamples += reading.sampleCount
        }

        // Two different kinds of "can't trust this week yet":
        //  - Health threw an error (or only a mid-week snapshot is saved). Errors are transient, and archiving
        //    stale numbers is permanent, so keep waiting for a good read. The cap just stops it waiting forever.
        //  - Health answered "nothing at all" for the whole week. That looks the same as a permission hiccup or a
        //    Watch that hasn't synced, so give it a short grace period. A genuinely empty week still closes.
        let heardNothingAllWeek = totalSamples == 0 && byDay.values.allSatisfy { $0 <= 0 }
        let periodEndDay = calendar.startOfDay(for: period.end)
        let daysSinceEnd = calendar.dateComponents([.day], from: periodEndDay, to: calendar.startOfDay(for: clock())).day ?? 0

        let readFailureGraceDays = 30
        let emptyWeekGraceDays = 3
        if unreadableDays > 0, daysSinceEnd <= readFailureGraceDays { return nil }
        if heardNothingAllWeek, daysSinceEnd <= emptyWeekGraceDays { return nil }
        return ClosingWeek(pointsByDay: byDay, silent: heardNothingAllWeek)
    }

    /// A week ready to close: its points per day, and whether Health had no heart rate at all for it.
    private struct ClosingWeek {
        let pointsByDay: [Date: Double]
        let silent: Bool
    }

    private func upsertDayRecord(dayStart: Date, points: Double, context: ModelContext) {
        if let existing = fetchDayRecord(dayStart: dayStart, context: context) {
            existing.points = points
            existing.lastRefreshed = clock()
        } else {
            context.insert(DayPointsRecord(dayStart: dayStart, points: points, lastRefreshed: clock()))
        }
    }

    private func fetchDayRecord(dayStart: Date, context: ModelContext) -> DayPointsRecord? {
        let start = dayStart
        let descriptor = FetchDescriptor<DayPointsRecord>(
            predicate: #Predicate { $0.dayStart == start }
        )
        return try? context.fetch(descriptor).first
    }

    func expectedPointsSoFar(now: Date? = nil) -> Double {
        PaceCurve.expectedPointsSoFar(
            period: currentPeriod,
            periodTarget: periodTarget,
            now: now ?? clock(),
            calendar: Calendar.current
        )
    }

    func paceStatus(now: Date? = nil) -> String {
        PaceMessaging.status(
            weekPoints: weekPoints,
            expectedPoints: expectedPointsSoFar(now: now),
            periodTarget: periodTarget
        )
    }

    func expectedProgressFraction(now: Date? = nil) -> Double {
        guard periodTarget > 0 else { return 0 }
        let expected = expectedPointsSoFar(now: now)
        return min(expected / Double(periodTarget), 1.0)
    }

    /// Outer pace ring: time-based expectation through each calendar day (aligned with HealthKit day buckets).
    func paceRingDisplayFraction(now: Date? = nil) -> Double {
        expectedProgressFraction(now: now)
    }

    /// Inner progress ring: earned points over the goal, 0 until Health data adds to the week.
    /// Goes past 1.0 once the goal is met (the ring draws a bonus lap), capped at two laps.
    func actualProgressFraction() -> Double {
        guard periodTarget > 0 else { return 0 }
        return min(max(weekPoints, 0) / Double(periodTarget), 2.0)
    }

    private func awardBadgeTileProgress() {
        badgeTilesCompleted += 1
        unlockedTileActivities += 1
        if badgeTilesCompleted >= badgeTilesRequired {
            badgesEarned += 1
            badgeTilesCompleted = 0
            badgeTilesRequired = BadgeCycle.tilesRequired(badgeIndex: badgesEarned)
        }
    }
}
