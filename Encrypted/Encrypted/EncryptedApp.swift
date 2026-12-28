import SwiftUI

@main
struct EncryptedApp: App {
    @StateObject private var store = GameStore.shared
    @StateObject private var tv = TVLink.shared

    init() { Theme.loadFonts() }

    var body: some Scene {
        WindowGroup {
            ZStack {
                Theme.night.ignoresSafeArea()
                switch store.screen {
                case .home: HomeView().transition(.opacity)
                case .phoneSetup: PhoneSetupView().transition(.move(edge: .trailing))
                case .teams: TeamsView().transition(.move(edge: .trailing))
                case .tvSetup: TVSetupView().transition(.move(edge: .trailing))
                case .game:
                    if store.game?.onTV == true { TVKeyView().transition(.opacity) } else { GameView().transition(.opacity) }
                }
            }
            .animation(.easeInOut(duration: 0.3), value: store.screen)
            // A turn can be a long silent think; the board shouldn't go dark in the middle of it.
            .onChange(of: store.screen) { _, screen in UIApplication.shared.isIdleTimerDisabled = screen == .game || screen == .tvSetup }
            .environmentObject(store)
            .environmentObject(tv)
            .preferredColorScheme(.dark)
            .tint(Theme.lamp)
        }
    }
}
