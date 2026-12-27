import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: GameStore
    @State private var showHelp = false

    var body: some View {
        VStack(spacing: 14) {
            // Nine letters on the game's nine cards.
            Image("Wordmark")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 216)
                .shadow(color: .black.opacity(0.6), radius: 14, y: 6)
                .padding(.top, 28)
                .accessibilityLabel("Encrypted")
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if store.canContinue {
                Button("Continue") { store.screen = .game }.buttonStyle(LampButton())
                Button("New game") { store.screen = .setup }.buttonStyle(LampButton.paper)
            } else {
                Button("New game") { store.screen = .setup }.buttonStyle(LampButton())
            }
            Button("How to play") { showHelp = true }.buttonStyle(LampButton.dark)
        }
        .padding(24)
        .frame(maxWidth: 480)
        .frame(maxWidth: .infinity)
        .background {
            Color.clear
                .overlay { Image("MainBackground").resizable().scaledToFill() }
                .overlay { LinearGradient(colors: [.clear, .clear, Theme.night.opacity(0.9)], startPoint: .top, endPoint: .bottom) }
                .clipped()
                .ignoresSafeArea()
                .accessibilityHidden(true)
        }
        .sheet(isPresented: $showHelp) { HelpView() }
    }
}
