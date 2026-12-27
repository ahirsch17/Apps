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
    .animation(.spring(duration: 0.4), value: store.room?.stage)
    .animation(.spring(duration: 0.4), value: store.room?.code)
    .onAppear { store.connect() }
  }
}
