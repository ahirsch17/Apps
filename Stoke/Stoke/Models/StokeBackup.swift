import Foundation
import SwiftData

/// Everything Stoke has saved, in one plain file that doesn't depend on the database's layout.
/// New fields must be optional or defaulted in `init(from:)`, so old backups keep opening.
struct StokeBackup: Codable, Equatable {
    static let format = 1

    struct Week: Codable, Equatable {
        var weekNumber, fullWeekTarget, periodTarget: Int
        var pointsEarned: Double
        var startDate, endDate: Date
        var dayCount: Int
        var metTarget, wasRecalibrated: Bool
        var greenDayCount: Int
    }

    struct Day: Codable, Equatable {
        var dayStart: Date
        var points: Double
        var lastRefreshed: Date?
    }

    struct Recap: Codable, Equatable {
        var weekNumber: Int
        var pointsEarned: Double
        var periodTarget: Int
        var metTarget: Bool
        var greenDayCount, dayCount: Int
        var nextWeeklyTarget: Int?
        var wasRecalibrated: Bool
        var summary: String
        var endDate: Date
    }

    var format = StokeBackup.format
    var app = "stoke"
    var build = IslandAnchor.currentBuild
    var savedAt: Date
    /// The settings, as a property list.
    var settings: Data
    var weeks: [Week]
    var days: [Day]
    var recaps: [Recap]
    var anchor: IslandAnchor?

    enum Problem: Error {
        case unreadable, newer, empty
    }

    var values: [String: Any] {
        (try? PropertyListSerialization.propertyList(from: settings, format: nil)) as? [String: Any] ?? [:]
    }

    func encoded() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(self)
    }

    static func decode(_ data: Data) throws -> StokeBackup {
        guard data.count < 50_000_000, let backup = try? JSONDecoder().decode(StokeBackup.self, from: data), backup.app == "stoke" else {
            throw Problem.unreadable
        }
        guard backup.format <= format else { throw Problem.newer }
        guard backup.values["onboardingComplete"] as? Bool == true else { throw Problem.empty }
        return backup
    }

    /// Reads what's saved right now. Nil if the database can't be read, so a bad read never becomes a backup.
    @MainActor
    static func capture(defaults: UserDefaults, keys: [String], context: ModelContext, anchor: IslandAnchor?, now: Date) -> StokeBackup? {
        guard let weeks = try? context.fetch(FetchDescriptor<WeekHistoryRecord>(sortBy: [SortDescriptor(\.endDate)])),
              let days = try? context.fetch(FetchDescriptor<DayPointsRecord>(sortBy: [SortDescriptor(\.dayStart)])),
              let recaps = try? context.fetch(FetchDescriptor<WeekRecapRecord>(sortBy: [SortDescriptor(\.endDate)])) else { return nil }
        var values: [String: Any] = [:]
        for key in keys { if let value = defaults.object(forKey: key) { values[key] = value } }
        guard let settings = try? PropertyListSerialization.data(fromPropertyList: values, format: .binary, options: 0) else { return nil }
        return StokeBackup(
            savedAt: now,
            settings: settings,
            weeks: weeks.map { Week(weekNumber: $0.weekNumber, fullWeekTarget: $0.fullWeekTarget, periodTarget: $0.periodTarget, pointsEarned: $0.pointsEarned,
                                    startDate: $0.startDate, endDate: $0.endDate, dayCount: $0.dayCount, metTarget: $0.metTarget,
                                    wasRecalibrated: $0.wasRecalibrated, greenDayCount: $0.greenDayCount) },
            days: days.map { Day(dayStart: $0.dayStart, points: $0.points, lastRefreshed: $0.lastRefreshed) },
            recaps: recaps.map { Recap(weekNumber: $0.weekNumber, pointsEarned: $0.pointsEarned, periodTarget: $0.periodTarget, metTarget: $0.metTarget,
                                       greenDayCount: $0.greenDayCount, dayCount: $0.dayCount, nextWeeklyTarget: $0.nextWeeklyTarget,
                                       wasRecalibrated: $0.wasRecalibrated, summary: $0.summary, endDate: $0.endDate) },
            anchor: anchor
        )
    }

    /// Puts the history back into an empty database.
    @MainActor
    func restoreHistory(into context: ModelContext) throws {
        for w in weeks {
            context.insert(WeekHistoryRecord(weekNumber: w.weekNumber, fullWeekTarget: w.fullWeekTarget, periodTarget: w.periodTarget, pointsEarned: w.pointsEarned,
                                             startDate: w.startDate, endDate: w.endDate, dayCount: w.dayCount, metTarget: w.metTarget,
                                             wasRecalibrated: w.wasRecalibrated, greenDayCount: w.greenDayCount))
        }
        var seen = Set<Date>()
        for d in days where seen.insert(d.dayStart).inserted {
            context.insert(DayPointsRecord(dayStart: d.dayStart, points: d.points, lastRefreshed: d.lastRefreshed))
        }
        for r in recaps {
            context.insert(WeekRecapRecord(weekNumber: r.weekNumber, pointsEarned: r.pointsEarned, periodTarget: r.periodTarget, metTarget: r.metTarget,
                                           greenDayCount: r.greenDayCount, dayCount: r.dayCount, nextWeeklyTarget: r.nextWeeklyTarget,
                                           wasRecalibrated: r.wasRecalibrated, summary: r.summary, endDate: r.endDate))
        }
        try context.save()
    }
}

/// Copies of the save kept beside the database: the latest, the one before it, and the last one from before an update.
struct SaveVault {
    let directory: URL

    static var standard: SaveVault? {
        (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true))
            .map { SaveVault(directory: $0.appendingPathComponent("Saves", isDirectory: true)) }
    }

    private var latestURL: URL { directory.appendingPathComponent("latest.json") }
    private var previousURL: URL { directory.appendingPathComponent("previous.json") }
    private var beforeUpdateURL: URL { directory.appendingPathComponent("before-update.json") }
    private var anchorURL: URL { directory.appendingPathComponent("island.json") }

    private func read(_ url: URL) -> StokeBackup? { (try? Data(contentsOf: url)).flatMap { try? StokeBackup.decode($0) } }

    private func write(_ data: Data, to url: URL) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }

    /// The newest copy that still opens.
    var latest: StokeBackup? { read(latestURL) ?? read(previousURL) ?? read(beforeUpdateURL) }

    func save(_ backup: StokeBackup) {
        guard let data = try? backup.encoded() else { return }
        if let old = try? Data(contentsOf: latestURL), let was = try? StokeBackup.decode(old) {
            // A save with less history than the last one is never trusted to replace it.
            guard backup.weeks.count >= was.weeks.count || was.values["reopeningWeekEnd"] != nil else { return }
            if was.build != backup.build { try? write(old, to: beforeUpdateURL) }
            try? write(old, to: previousURL)
        }
        try? write(data, to: latestURL)
    }

    var anchor: IslandAnchor? { (try? Data(contentsOf: anchorURL)).flatMap { try? JSONDecoder().decode(IslandAnchor.self, from: $0) } }

    func save(_ anchor: IslandAnchor) {
        if let data = try? JSONEncoder().encode(anchor) { try? write(data, to: anchorURL) }
    }

    func erase() { try? FileManager.default.removeItem(at: directory) }
}
