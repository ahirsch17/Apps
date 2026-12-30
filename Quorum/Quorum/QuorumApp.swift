import SwiftUI

@main
struct QuorumApp: App {
    @StateObject private var store = Store.shared
    @State private var agreed: Bool

    init() {
        Theme.loadFonts()
        if Launch.fresh {
            Legal.accepted = false
            Store.shared.clear()
        }
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-previewHome") { Legal.accepted = true }
        #endif
        _agreed = State(initialValue: Legal.accepted)
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                Chamber()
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
            .onChange(of: store.screen) { _, screen in
                UIApplication.shared.isIdleTimerDisabled = screen == .game
            }
        }
    }
}
