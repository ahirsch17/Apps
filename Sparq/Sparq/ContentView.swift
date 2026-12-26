import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            SparqTheme.screenBackground(colorScheme).ignoresSafeArea()

            if viewModel.isResuming {
                ProgressView()
            } else if viewModel.me == nil {
                AuthFlowView()
            } else if viewModel.needsConsent {
                ConsentView()
            } else if viewModel.showOnboarding {
                InterestsOnboardingView()
            } else {
                MainTabView()
            }

            if let toast = viewModel.toastMessage {
                VStack {
                    Spacer()
                    Text(toast)
                        .font(SparqFont.secondary().weight(.medium))
                        .foregroundStyle(SparqTheme.ink)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 14)
                        .background(SparqTheme.fill)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .padding(.horizontal, 24)
                        .padding(.bottom, 76)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .animation(.easeOut(duration: 0.25), value: viewModel.toastMessage)
            }
        }
        .dynamicTypeSize(.xSmall ... .accessibility2)
        .task {
            await viewModel.bootstrap()
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppViewModel.make())
}
