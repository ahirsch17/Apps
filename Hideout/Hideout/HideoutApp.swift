import SwiftUI

@main
struct HideoutApp: App {
  @StateObject private var store = HideoutApp.makeStore()

  private static func makeStore() -> HideoutStore {
    #if DEBUG
    if Demo.scene != nil { return Demo.makeStore() }
    #endif
    return HideoutStore()
  }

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
  @EnvironmentObject private var store: HideoutStore
  @Environment(\.scenePhase) private var phase
  @Environment(\.dynamicTypeSize) private var typeSize

  var body: some View {
    ZStack {
      MapBackground()
      if let room = store.room {
        switch room.stage {
        case .lobby: LobbyView(room: room).transition(.move(edge: .trailing).combined(with: .opacity))
        case .playing: RoundView(room: room).id(room.round).transition(.scale(scale: 0.94).combined(with: .opacity))
        case .over: ResultView(room: room).transition(.scale(scale: 0.94).combined(with: .opacity))
        }
      } else {
        MainMenuView().transition(.opacity)
      }
    }
    // Map fonts are computed from the current text size, so redraw when it changes.
    .id(typeSize)
    .safeAreaInset(edge: .top) {
      if store.room != nil, !store.isConnected {
        Label("Reconnecting to the host…", systemImage: "wifi.exclamationmark")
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
    .onChange(of: phase) { _, now in store.scene(now) }
    // The phone sits on the table between questions; if it slept, the player would drop out.
    .onChange(of: store.room != nil) { _, inRoom in UIApplication.shared.isIdleTimerDisabled = inRoom }
  }
}
