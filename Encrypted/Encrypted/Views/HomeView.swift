import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: GameStore
    @State private var showHelp = false

    var body: some View {
        VStack(spacing: 14) {
            Text("ENCRYPTED")
                .font(.custom("AmericanTypewriter-CondensedBold", fixedSize: 58))
                .tracking(3)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, 18)
                .padding(.vertical, 4)
                .background(Theme.paper)
                .rotationEffect(.degrees(-2))
                .padding(.top, 24)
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
