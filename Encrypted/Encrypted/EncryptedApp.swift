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
            .environmentObject(store)
            .preferredColorScheme(.dark)
            .tint(Theme.lamp)
        }
    }
}
