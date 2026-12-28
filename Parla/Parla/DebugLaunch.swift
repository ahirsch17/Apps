#if DEBUG
import Foundation

/// Debug-only launch options for UI tests and screenshots.
/// `-ParlaReset` starts from a clean install. `-ParlaDemo` starts as a learner a few lessons in.
@MainActor
enum DebugLaunch {
    private static let args = ProcessInfo.processInfo.arguments
    private static let env = ProcessInfo.processInfo.environment

    /// A lesson phase to open directly: cards, scene or result.
    static var phase: String? { env["PARLA_PHASE"] }

    static var skipsVoiceDownload: Bool {
        args.contains("-ParlaReset") || args.contains("-ParlaDemo") || env["PARLA_OPEN"] != nil
            || env["XCTestConfigurationFilePath"] != nil
    }

    static func apply() {
        guard args.contains("-ParlaReset") || args.contains("-ParlaDemo") else { return }
        if let id = Bundle.main.bundleIdentifier { UserDefaults.standard.removePersistentDomain(forName: id) }
        KeychainService.delete()
        guard args.contains("-ParlaDemo") else { return }

        let store = SettingsStore()
        store.nativeLanguage = .english
        store.language = Language(rawValue: env["PARLA_LANG"] ?? "") ?? .spanish
        store.hasSeenWelcome = true
        store.savePlayerDetails(name: "Maya", age: 24, hometown: "Denver")
        store.hasBuiltLook = true
        let done = Int(env["PARLA_DONE"] ?? "") ?? 5
        store.place(startingAt: done, level: .beginner)
        store.placedLanguages.insert(store.language.rawValue)
        var life = store.life
        life.money = 185
        life.homeTier = .studio
        life.upgrades = HomeTier.rentedRoom.fixList + ["rug", "desk", "paint.sage"]
        life.paint = "sage"
        life.backstory = .freshStart
        store.life = life
        store.streak = 6
        store.lastPracticeDay = store.todayKey
        store.flushProgress()
        if env["PARLA_OPEN"] == "reviewview" {
            PhrasebookStore().catchUp(topics: Array(SpeakPath.topics(for: store.language).prefix(done)), language: store.language)
        }
    }
}
#endif
