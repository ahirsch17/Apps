import SwiftUI

struct AuthFlowView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            SparqTheme.screenBackground(colorScheme).ignoresSafeArea()

            switch viewModel.authStep {
            case .welcome:
                welcomeScreen
            case .sso:
                ssoScreen
            case .newUser:
                newUserScreen
            }
        }
    }

    private var welcomeScreen: some View {
        VStack(alignment: .leading, spacing: 0) {
            FlyerRow()
                .frame(minHeight: 120, maxHeight: 280)
                .padding(.horizontal, -24)
                .padding(.top, 12)

            Spacer(minLength: 20)

            SparqWordmark()
                .padding(.bottom, 20)
            Text("What's on at Virginia Tech")
                .font(.largeTitle.weight(.heavy))
                .fixedSize(horizontal: false, vertical: true)
            Text("Games, clubs and pickup spots, all in one calendar.")
                .font(.title3)
                .foregroundStyle(SparqTheme.muted)
                .padding(.top, 8)

            Spacer(minLength: 20)

            VStack(spacing: 12) {
                Button("Sign in with your VT email") { go(.sso) }
                    .buttonStyle(SparqPrimaryButtonStyle())
                Button("I have an activation code") { go(.newUser) }
                    .buttonStyle(SparqSecondaryButtonStyle())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
        .padding(.bottom, 24)
    }

    private func go(_ step: AuthStep) {
        viewModel.authStep = step
        viewModel.errorMessage = nil
    }

    private var emailField: some View {
        TextField("you@vt.edu", text: $viewModel.loginEmail)
            .textContentType(.emailAddress)
            .keyboardType(.emailAddress)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .modifier(SparqField())
    }

    private var ssoScreen: some View {
        authForm(title: "What's your VT email?", subtitle: nil) {
            emailField

            #if DEBUG
            Text("Demo: alex.demo@vt.edu")
                .font(SparqFont.caption())
                .foregroundStyle(SparqTheme.muted)
                .frame(maxWidth: .infinity, alignment: .leading)
            #endif

            Button {
                Task { await viewModel.loginWithSSO() }
            } label: {
                progressLabel("Continue", busy: "Signing in…")
            }
            .buttonStyle(SparqPrimaryButtonStyle())
            .disabled(!isValidVTEmail(viewModel.loginEmail) || viewModel.isLoading)
        }
    }

    private func progressLabel(_ title: String, busy: String) -> some View {
        HStack(spacing: 8) {
            if viewModel.isLoading { ProgressView().tint(SparqTheme.ink) }
            Text(viewModel.isLoading ? busy : title)
        }
    }

    private var newUserScreen: some View {
        authForm(
            title: "Enter your code",
            subtitle: "It's in your welcome email."
        ) {
            emailField

            TextField("6-digit code", text: $viewModel.activationCode)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .modifier(SparqField())

            #if DEBUG
            Text("Demo code: 482910")
                .font(SparqFont.caption())
                .foregroundStyle(SparqTheme.muted)
            #endif

            Button {
                Task { await viewModel.activateNewUser() }
            } label: {
                progressLabel("Continue", busy: "Checking…")
            }
            .buttonStyle(SparqPrimaryButtonStyle())
            .disabled(
                !isValidVTEmail(viewModel.loginEmail)
                    || viewModel.activationCode.count < 6
                    || viewModel.isLoading
            )
        }
    }

    private func isValidVTEmail(_ email: String) -> Bool {
        email.lowercased().hasSuffix("@vt.edu") && email.contains("@")
    }

    private func authForm<Content: View>(
        title: String,
        subtitle: String?,
        @ViewBuilder fields: () -> Content
    ) -> some View {
        VStack(spacing: 0) {
            HStack {
                Button { go(.welcome) } label: {
                    Label("Back", systemImage: "chevron.left")
                        .font(.body)
                        .frame(minHeight: 44)
                }
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(title)
                            .font(SparqFont.screenTitle())
                        if let subtitle {
                            Text(subtitle)
                                .font(.body)
                                .foregroundStyle(SparqTheme.muted)
                        }
                    }

                    VStack(spacing: 14) {
                        fields()
                    }

                    if let message = viewModel.errorMessage {
                        Text(message)
                            .font(SparqFont.caption())
                            .foregroundStyle(.red)
                    }
                }
                .padding(20)
            }
        }
    }
}

private struct SparqField: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .font(.body)
            .padding(.horizontal, 16)
            .frame(minHeight: 52)
            .background(SparqTheme.surfaceMuted(colorScheme))
            .clipShape(RoundedRectangle(cornerRadius: SparqTheme.buttonRadius, style: .continuous))
    }
}

/// Three flyers overlapping like they do on a campus board, running off both sides of the screen.
private struct FlyerRow: View {
    var body: some View {
        GeometryReader { geo in
            let h = min(geo.size.height * 0.86, geo.size.width * 0.62)
            let w = h * 0.76
            ZStack {
                flyer("Pickup soccer", "soccerball", .green, w, h).rotationEffect(.degrees(-8)).position(x: geo.size.width * 0.14, y: geo.size.height * 0.53)
                flyer("Yoga on the lawn", "figure.yoga", .orange, w, h).rotationEffect(.degrees(7)).position(x: geo.size.width * 0.87, y: geo.size.height * 0.55)
                flyer("Board game night", "dice.fill", .sky, w, h).rotationEffect(.degrees(-2)).position(x: geo.size.width * 0.5, y: geo.size.height * 0.47)
            }
        }
        .accessibilityHidden(true)
    }

    private func flyer(_ title: String, _ symbol: String, _ paper: FlyerColor, _ w: CGFloat, _ h: CGFloat) -> some View {
        ZStack(alignment: .bottomLeading) {
            paper.fill
            Circle().fill(paper.shape)
                .frame(width: w * 1.05, height: w * 1.05)
                .position(x: w * 0.66, y: h * 0.30)
            Image(systemName: symbol)
                .resizable()
                .scaledToFit()
                .frame(width: w * 0.46, height: w * 0.46)
                .foregroundStyle(paper.ink)
                .position(x: w * 0.60, y: h * 0.32)
            Text(title)
                .font(.system(size: h * 0.125, weight: .black).width(.condensed))
                .lineSpacing(-2)
                .foregroundStyle(paper.ink)
                .padding(w * 0.09)
        }
        .frame(width: w, height: h)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .shadow(color: .black.opacity(0.18), radius: 8, y: 4)
    }
}
