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
            #if DEBUG
            .overlay(alignment: .top) {
                if TestHooks.has(TestHooks.fakeTV) {
                    Button("Test TV") {
                        NotificationCenter.default.post(name: tv.showing ? TestHooks.tvOff : TestHooks.tvOn, object: nil)
                    }
                    .font(.system(size: 10))
                    .frame(width: 60, height: 30)
                    .padding(.top, 20)
                }
            }
            #endif
            .animation(.easeInOut(duration: 0.3), value: store.screen)
            // A turn can be a long silent think; the board shouldn't go dark in the middle of it.
            .onChange(of: store.screen) { _, screen in UIApplication.shared.isIdleTimerDisabled = screen == .game || screen == .tvSetup }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in store.backgrounded() }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in store.foregrounded() }
            .environmentObject(store)
            .environmentObject(tv)
            // Text grows with the reader's setting, up to what a 25-card board can hold.
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .preferredColorScheme(.dark)
            .tint(Theme.lamp)
        }
    }
}
