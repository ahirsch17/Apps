import SwiftUI

@main
struct BluffLocationApp: App {
  @StateObject private var store = BluffLocationStore()

  var body: some Scene {
    WindowGroup {
      RootView()
        .environmentObject(store)
        .preferredColorScheme(.light)
        .tint(Map.pin)
    }
  }
}

struct RootView: View {
  @EnvironmentObject private var store: BluffLocationStore
  @Environment(\.scenePhase) private var phase

  var body: some View {
    ZStack {
      MapBackground()
      if let room = store.room {
        switch room.stage {
        case .lobby: LobbyView(room: room).transition(.move(edge: .trailing).combined(with: .opacity))
        case .playing: RoundView(room: room).transition(.scale(scale: 0.94).combined(with: .opacity))
        case .over: ResultView(room: room).transition(.scale(scale: 0.94).combined(with: .opacity))
        }
      } else {
        MainMenuView().transition(.opacity)
      }
    }
    .safeAreaInset(edge: .top) {
      if store.room != nil, !store.isConnected {
        Label("Reconnecting", systemImage: "wifi.exclamationmark")
          .font(Map.label(15))
          .foregroundStyle(.white)
          .padding(.horizontal, 16)
          .padding(.vertical, 8)
          .background(Capsule().fill(Map.ink))
          .transition(.move(edge: .top).combined(with: .opacity))
      }
    }
    .animation(.spring(duration: 0.4), value: store.isConnected)
    .animation(.spring(duration: 0.4), value: store.room?.stage)
    .animation(.spring(duration: 0.4), value: store.room?.code)
    .onAppear { store.connect() }
    .onChange(of: phase) { _, now in store.scene(now) }
    // The phone sits on the table between questions; if it slept, the player would drop out.
    .onChange(of: store.room != nil) { _, inRoom in UIApplication.shared.isIdleTimerDisabled = inRoom }
  }
}
