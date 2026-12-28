import Foundation

/// How long reveals stay up. Debug builds can shorten them for UI tests.
enum Pace {
    static var reveal: Double {
        #if DEBUG
        if TestHooks.has("-fastReveals") { return 0.15 }
        #endif
        return 1
    }
}

#if DEBUG
/// Launch arguments used only by the UI tests.
enum TestHooks {
    static func has(_ flag: String) -> Bool { ProcessInfo.processInfo.arguments.contains(flag) }

    static let fresh = "-freshStart"
    static let fakeTV = "-fakeTV"
    static let tvOff = Notification.Name("encrypted.test.tvOff")
    static let tvOn = Notification.Name("encrypted.test.tvOn")
}
#endif
