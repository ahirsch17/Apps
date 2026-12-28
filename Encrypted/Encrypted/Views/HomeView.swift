import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: GameStore
    @State private var showHelp = false

    var body: some View {
        VStack(spacing: 14) {
            Spacer()
            Wordmark().frame(maxWidth: 300)
            Spacer()
            if store.canContinue { Button("Continue") { store.screen = .game }.buttonStyle(LampButton.paper) }
            Button("Play on TV") { store.screen = .tvSetup }.buttonStyle(LampButton())
            Button("Play on this phone") { store.screen = .phoneSetup }.buttonStyle(LampButton.dark)
            Button("How to play") { showHelp = true }.font(Theme.type(19)).foregroundStyle(Theme.paper).frame(minHeight: 44)
        }
        .padding(24)
        .frame(maxWidth: 480)
        .frame(maxWidth: .infinity)
        .sheet(isPresented: $showHelp) { HelpView() }
    }
}
