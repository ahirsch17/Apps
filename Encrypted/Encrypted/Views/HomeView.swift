import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: GameStore
    @State private var showHelp = false
    @State private var showAbout = false

    var body: some View {
        VStack(spacing: 12) {
            Spacer(minLength: 0)
            Wordmark().frame(maxWidth: 300).layoutPriority(-1)
            Spacer(minLength: 0)
            if store.canContinue { Button("Continue") { store.resumeGame() }.buttonStyle(LampButton.paper) }
            Button("Play on TV") { store.screen = .tvSetup }.buttonStyle(LampButton())
            Button("Play on this phone") { store.screen = .phoneSetup }.buttonStyle(LampButton.dark)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 28) { links }
                VStack(spacing: 0) { links }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .frame(maxWidth: 480)
        .frame(maxWidth: .infinity)
        .sheet(isPresented: $showHelp) { HelpView() }
        .sheet(isPresented: $showAbout) { AboutView() }
    }

    @ViewBuilder private var links: some View {
        QuietButton("How to play") { showHelp = true }
        QuietButton("About & Privacy") { showAbout = true }
    }
}

/// A plain text button with a full-size tap area.
struct QuietButton: View {
    let title: String
    let action: () -> Void

    init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.type(18))
                .foregroundStyle(Theme.paper)
                .multilineTextAlignment(.center)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
    }
}
