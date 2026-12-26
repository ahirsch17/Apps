import Foundation
import SwiftData

/// Where Stoke keeps what a user has earned, and how it survives app updates.
///
/// Two stores, on purpose:
/// - **UserDefaults**: profile, goal, streaks, badges (`ProgramStore.Keys`). Never rename a key; add new ones
///   and bump `ProgramStore.currentDataVersion` with a step in `runDataMigrations()`.
/// - **SwiftData**: week history, recaps, per-day point cache.
///
/// Rules for changing the SwiftData models in a later release:
/// 1. Freeze the current models into a `StokeSchemaV2` copy of the old shape *before* editing them
///    (or nest the old classes in `StokeSchemaV1`), add `StokeSchemaV2` to `StokeMigrationPlan.schemas`,
///    and add a `MigrationStage` (lightweight if you only add properties that have default values).
/// 2. New stored properties must be optional or have a default value.
/// 3. Never delete or rename a stored property without a custom migration stage.
enum StokeSchemaV1: VersionedSchema {
    static var versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [WeekHistoryRecord.self, DayPointsRecord.self, WeekRecapRecord.self]
    }
}

enum StokeMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [StokeSchemaV1.self]
    }

    static var stages: [MigrationStage] {
        []
    }
}

enum StokePersistence {
    /// Builds the app's container. If the store can't be opened (a bad migration, a corrupted file), the old
    /// files are copied aside instead of being deleted, and the app starts on a fresh store rather than crashing
    /// on launch. Day points are rebuilt from Apple Health on the next refresh.
    /// `storeURL` and `backupsRoot` exist so tests can use a throwaway location; the app passes neither.
    static func makeContainer(storeURL: URL? = nil, backupsRoot: URL? = nil) -> ModelContainer {
        let schema = Schema(versionedSchema: StokeSchemaV1.self)
        let configuration = storeURL.map { ModelConfiguration(schema: schema, url: $0) }
            ?? ModelConfiguration(schema: schema)

        do {
            return try ModelContainer(
                for: schema,
                migrationPlan: StokeMigrationPlan.self,
                configurations: configuration
            )
        } catch {
            print("Stoke: could not open the store (\(error)). Keeping a copy and starting fresh.")
            preserveBrokenStore(at: configuration.url, backupsRoot: backupsRoot)

            if let fresh = try? ModelContainer(
                for: schema,
                migrationPlan: StokeMigrationPlan.self,
                configurations: configuration
            ) {
                return fresh
            }

            // Last resort so the app still launches and Home still works from Health data.
            let memory = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            // swiftlint:disable:next force_try
            return try! ModelContainer(for: schema, configurations: memory)
        }
    }

    private static func preserveBrokenStore(at url: URL, backupsRoot: URL?) {
        let fileManager = FileManager.default
        guard let support = backupsRoot ?? (try? fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )) else { return }

        let stamp = ISO8601DateFormatter().string(from: Date()).replacingOccurrences(of: ":", with: "-")
        let backupDir = support.appendingPathComponent("StoreBackups/\(stamp)", isDirectory: true)
        try? fileManager.createDirectory(at: backupDir, withIntermediateDirectories: true)

        for suffix in ["", "-shm", "-wal"] {
            let source = URL(fileURLWithPath: url.path + suffix)
            guard fileManager.fileExists(atPath: source.path) else { continue }
            let destination = backupDir.appendingPathComponent(source.lastPathComponent)
            try? fileManager.copyItem(at: source, to: destination)
            try? fileManager.removeItem(at: source)
        }
    }
}
