import SwiftUI

@main
struct EncryptedApp: App {
    @StateObject private var store = GameStore()

    var body: some Scene {
        WindowGroup {
            ZStack {
                Theme.night.ignoresSafeArea()
                switch store.screen {
                case .home: HomeView().transition(.opacity)
                case .setup: SetupView().transition(.move(edge: .trailing))
                case .game: GameView().transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.3), value: store.screen)
            // A turn can be a long silent think; the board shouldn't go dark in the middle of it.
            .onChange(of: store.screen) { _, screen in UIApplication.shared.isIdleTimerDisabled = screen == .game }
            .environmentObject(store)
            .preferredColorScheme(.dark)
            .tint(Theme.lamp)
        }
    }
}
