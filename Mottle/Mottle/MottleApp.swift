import SwiftUI

@main
struct MottleApp: App {
    @StateObject private var store = Store.shared
    @State private var agreed: Bool

    init() {
        if ProcessInfo.processInfo.arguments.contains("-freshStart") { Legal.accepted = false }
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-previewHome") { Legal.accepted = true }
        #endif
        _agreed = State(initialValue: Legal.accepted || ProcessInfo.processInfo.arguments.contains("-autoplay"))
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                Theme.night.ignoresSafeArea()
                if agreed {
                    switch store.screen {
                    case .home: HomeView()
                    case .play: PlayView()
                    }
                } else {
                    AgreementView { agreed = true }
                }
            }
            .environmentObject(store)
            .preferredColorScheme(.dark)
        }
    }
}
