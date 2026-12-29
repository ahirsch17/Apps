import SwiftUI

@main
struct LanternApp: App {
    @StateObject private var store = Store.shared
    @State private var agreed: Bool

    init() {
        Theme.loadFonts()
        if ProcessInfo.processInfo.arguments.contains("-freshStart") { Legal.accepted = false }
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-previewHome") { Legal.accepted = true }
        #endif
        _agreed = State(initialValue: Legal.accepted)
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                NightSky()
                if agreed {
                    switch store.screen {
                    case .home: HomeView()
                    case .setup: SetupView()
                    case .game: TableView()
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
