import Foundation

/// What someone wears, told apart by who wrote the heart rate in Apple Health. Each one needs different help: telling
/// a Garmin owner to turn off Low Power Mode on a Watch they don't have fixes nothing.
enum HealthDevice: Equatable {
    case appleWatch, garmin, whoop, hume
    case other(String)

    static func identify(source: String, bundleID: String, productType: String?) -> HealthDevice? {
        let bundle = bundleID.lowercased(), name = source.lowercased()
        // Garmin's app is just called "Connect", so its bundle is what gives it away.
        if bundle.contains("garmin") || name.contains("garmin") { return .garmin }
        if bundle.contains("whoop") || name.contains("whoop") { return .whoop }
        if bundle.contains("humehealth") || name == "hume" || name.hasPrefix("hume ") { return .hume }
        if productType?.hasPrefix("Watch") == true || bundle.hasPrefix("com.hirschengineering.stoke") { return .appleWatch }
        // Typed into the Health app by hand, or from this iPhone: not something anyone wears.
        if bundle.hasPrefix("com.apple.") { return nil }
        return source.isEmpty ? nil : .other(source)
    }

    var name: String {
        switch self {
        case .appleWatch: return "Apple Watch"
        case .garmin: return "Garmin"
        case .whoop: return "Whoop"
        case .hume: return "Hume Band"
        case .other(let name): return name
        }
    }

    /// The app that has to pass the readings on to Apple Health.
    var appName: String {
        switch self {
        case .appleWatch: return "Watch"
        case .garmin: return "Garmin Connect"
        case .whoop: return "Whoop"
        case .hume: return "Hume Health"
        case .other(let name): return name
        }
    }

    /// Where Apple Health sharing is turned on in that app.
    var sharingSteps: String {
        switch self {
        case .appleWatch: return "In the Watch app, tap Privacy and turn on Heart Rate and Fitness Tracking."
        case .garmin: return "In Garmin Connect, tap More, Settings, Connect Apps, then Apple Health. Turn on Heart Rate and Workouts."
        case .whoop: return "In Whoop, tap More, App Settings, Integrations, then Apple Health. Turn on Heart Rate and Workouts."
        case .hume: return "In Hume Health, tap your profile, Connected Apps, then Apple Health. Turn on Heart Rate."
        case .other(let name): return "In \(name), look for Apple Health in the settings and turn on Heart Rate and Workouts."
        }
    }

    /// What gets missing readings moving again.
    var syncSteps: [String] {
        let open = self == .garmin
            ? "Open Garmin Connect and keep it on screen until it finishes syncing. It only sends to Health while it's open."
            : "Open \(appName) and let it finish syncing."
        return [open, sharingSteps, "Come back to Stoke and pull down on Home. Late workouts still count, even last week's."]
    }

    /// The Hume Band has no broadcast, so there's nothing to follow live.
    var canGoLive: Bool { self != .hume }

    /// How to follow a workout live, or why you can't.
    static let liveGuide: [(device: String, how: String)] = [
        ("Garmin", "On the watch, turn on Broadcast Heart Rate."),
        ("Whoop", "In the Whoop app, tap More, Device Settings, then turn on HR Broadcast. Whoop updates can turn it off again."),
        ("Hume Band", "It can't broadcast live. Turn on Apple Health in the Hume app and your heart rate counts after it syncs."),
        ("Polar and chest straps", "Put it on. It broadcasts by itself."),
    ]
}
