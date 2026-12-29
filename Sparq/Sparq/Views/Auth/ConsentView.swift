import SwiftUI

struct ConsentView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.colorScheme) private var colorScheme
    @State private var showLegal = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Your plans stay yours")
                    .font(SparqFont.screenTitle())

                promise(icon: "bookmark", "Others see how many people saved an event, never who.")
                promise(icon: "person.2", "Your name shows only if you ask to meet people going.")
                promise(icon: "calendar.badge.minus", "Sparq doesn't ask for your class schedule.")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 72)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 12) {
                if let message = viewModel.errorMessage {
                    Text(message).font(.footnote).foregroundStyle(.red)
                }
                Text("Continuing means you agree to the Terms of Use and the Privacy Policy.")
                    .font(.footnote)
                    .foregroundStyle(SparqTheme.muted)
                    .multilineTextAlignment(.center)
                Button("Terms & Privacy") { showLegal = true }
                    .font(.footnote.weight(.semibold))
                Button {
                    Task { await viewModel.acceptConsent() }
                } label: {
                    HStack(spacing: 8) {
                        if viewModel.isLoading { ProgressView().tint(SparqTheme.ink) }
                        Text("Agree and continue")
                    }
                }
                .buttonStyle(SparqPrimaryButtonStyle())
                .disabled(viewModel.isLoading)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(SparqTheme.screenBackground(colorScheme).ignoresSafeArea())
        .sheet(isPresented: $showLegal) { SparqLegalView() }
    }

    private func promise(icon: String, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(SparqTheme.accent)
                .frame(width: 28)
            Text(text)
                .font(.title3)
        }
    }
}
