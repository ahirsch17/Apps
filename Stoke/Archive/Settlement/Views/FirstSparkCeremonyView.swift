import SwiftUI

/// Lightweight preview / fallback for the Shore Fire moment.
/// Production FTUE plays in `CampSheetView` + `CampScene` (camera, smoke, villagers).
struct FirstSparkCeremonyView: View {
    var onFinished: () -> Void

    @State private var phase: Phase = .cold
    @State private var flameScale: CGFloat = 0.15
    @State private var flameOpacity: Double = 0
    @State private var glowPulse = false
    @State private var leftPersonX: CGFloat = -140
    @State private var rightPersonX: CGFloat = 140
    @State private var peopleOpacity: Double = 0
    @State private var titleOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var ctaOpacity: Double = 0
    @State private var emberTicks = 0
    @State private var smokeRise: CGFloat = 0

    private enum Phase {
        case cold, lighting, arrived
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.04, green: 0.08, blue: 0.14),
                    Color(red: 0.08, green: 0.14, blue: 0.22),
                    Color(red: 0.12, green: 0.18, blue: 0.16),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 0.18, green: 0.38, blue: 0.48).opacity(0.55),
                            Color.clear,
                        ],
                        center: .center,
                        startRadius: 20,
                        endRadius: 220
                    )
                )
                .frame(width: 420, height: 160)
                .offset(y: 90)
                .blur(radius: 8)

            VStack(spacing: 0) {
                Spacer(minLength: 40)

                Text("STOKE")
                    .font(StokeTheme.display(28))
                    .foregroundStyle(.white.opacity(0.55))
                    .padding(.bottom, 28)

                ZStack {
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.42, green: 0.34, blue: 0.24),
                                    Color(red: 0.28, green: 0.22, blue: 0.15),
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 168, height: 28)
                        .offset(y: 58)

                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(red: 1.0, green: 0.55, blue: 0.18).opacity(glowPulse ? 0.55 : 0.28),
                                    Color.clear,
                                ],
                                center: .center,
                                startRadius: 4,
                                endRadius: 70
                            )
                        )
                        .frame(width: 140, height: 140)
                        .offset(y: 10)
                        .opacity(flameOpacity)

                    ForEach(0..<5, id: \.self) { i in
                        Circle()
                            .fill(Color.white.opacity(0.18))
                            .frame(width: 10 + CGFloat(i % 3) * 4, height: 10 + CGFloat(i % 3) * 4)
                            .offset(
                                x: CGFloat((i * 13) % 24) - 12,
                                y: 10 - smokeRise - CGFloat(i * 10)
                            )
                            .opacity(flameOpacity * 0.7)
                            .blur(radius: 2)
                    }

                    ForEach(0..<8, id: \.self) { i in
                        Circle()
                            .fill(Color(red: 1, green: 0.7, blue: 0.3).opacity(0.85))
                            .frame(width: 3 + CGFloat(i % 3), height: 3 + CGFloat(i % 3))
                            .offset(
                                x: CGFloat((i * 17) % 40) - 20,
                                y: 20 - CGFloat((emberTicks + i * 9) % 50)
                            )
                            .opacity(flameOpacity * (phase == .cold ? 0 : 0.9))
                    }

                    ZStack {
                        FlameShape(lean: -0.18)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(red: 0.95, green: 0.35, blue: 0.08),
                                        Color(red: 1.0, green: 0.72, blue: 0.25),
                                    ],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .frame(width: 54, height: 78)
                            .blur(radius: 0.3)

                        FlameShape(lean: 0.12)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(red: 1.0, green: 0.45, blue: 0.1),
                                        Color(red: 1.0, green: 0.92, blue: 0.55),
                                    ],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .frame(width: 36, height: 62)
                            .offset(y: -4)

                        Capsule()
                            .fill(Color(red: 0.35, green: 0.32, blue: 0.30))
                            .frame(width: 48, height: 14)
                            .offset(y: 36)
                            .opacity(phase == .cold ? 1 : 0.15)
                    }
                    .scaleEffect(flameScale)
                    .opacity(max(flameOpacity, phase == .cold ? 0.35 : flameOpacity))

                    HStack(spacing: 0) {
                        PersonSilhouette(facingRight: true)
                            .offset(x: leftPersonX, y: 70)
                        Spacer(minLength: 100)
                        PersonSilhouette(facingRight: false)
                            .offset(x: rightPersonX, y: 72)
                    }
                    .frame(width: 280)
                    .opacity(peopleOpacity)
                }
                .frame(height: 220)

                Text(phaseTitle)
                    .font(StokeTheme.display(32))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .opacity(titleOpacity)
                    .padding(.top, 28)
                    .padding(.horizontal, 28)

                Text(phaseSubtitle)
                    .font(StokeTheme.ui(16))
                    .foregroundStyle(.white.opacity(0.82))
                    .multilineTextAlignment(.center)
                    .opacity(subtitleOpacity)
                    .padding(.top, 10)
                    .padding(.horizontal, 36)

                Spacer()

                Button(action: finish) {
                    Text(phase == .arrived ? "See your shore" : "…")
                        .font(StokeTheme.ui(17).weight(.semibold))
                        .foregroundStyle(Color(red: 0.12, green: 0.16, blue: 0.14))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 1.0, green: 0.78, blue: 0.42),
                                            Color(red: 0.95, green: 0.55, blue: 0.22),
                                        ],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                        )
                }
                .buttonStyle(.plain)
                .opacity(ctaOpacity)
                .disabled(phase != .arrived)
                .padding(.horizontal, 28)
                .padding(.bottom, 48)
            }
        }
        .onAppear { runCeremony() }
        .accessibilityElement(children: .contain)
    }

    private var phaseTitle: String {
        switch phase {
        case .cold: return "An empty shore"
        case .lighting: return "The Shore Fire catches"
        case .arrived: return "People are coming"
        }
    }

    private var phaseSubtitle: String {
        switch phase {
        case .cold: return "Peaceful. Waiting. Yours to wake."
        case .lighting: return "One workout. The first thing a settlement needs."
        case .arrived: return "Keep moving — the cove grows while you do."
        }
    }

    private func runCeremony() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()

        withAnimation(.easeOut(duration: 0.45)) {
            titleOpacity = 1
            subtitleOpacity = 1
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            phase = .lighting
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            withAnimation(.spring(response: 0.55, dampingFraction: 0.62)) {
                flameScale = 1.05
                flameOpacity = 1
            }
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                glowPulse = true
            }
            withAnimation(.easeOut(duration: 2.4).repeatForever(autoreverses: false)) {
                smokeRise = 48
            }
            Timer.scheduledTimer(withTimeInterval: 0.12, repeats: true) { timer in
                emberTicks += 1
                if emberTicks > 200 { timer.invalidate() }
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.7) {
            phase = .arrived
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            withAnimation(.spring(response: 0.7, dampingFraction: 0.78)) {
                peopleOpacity = 1
                leftPersonX = -8
                rightPersonX = 8
            }
            withAnimation(.easeOut(duration: 0.45).delay(0.2)) {
                ctaOpacity = 1
            }
        }
    }

    private func finish() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onFinished()
    }
}

// MARK: - Drawing

private struct FlameShape: Shape {
    var lean: CGFloat

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        p.move(to: CGPoint(x: w * 0.5 + lean * w, y: 0))
        p.addQuadCurve(
            to: CGPoint(x: w * 0.92, y: h * 0.55),
            control: CGPoint(x: w * 0.85 + lean * w, y: h * 0.22)
        )
        p.addQuadCurve(
            to: CGPoint(x: w * 0.5, y: h),
            control: CGPoint(x: w * 0.98, y: h * 0.85)
        )
        p.addQuadCurve(
            to: CGPoint(x: w * 0.08, y: h * 0.55),
            control: CGPoint(x: w * 0.02, y: h * 0.85)
        )
        p.addQuadCurve(
            to: CGPoint(x: w * 0.5 + lean * w, y: 0),
            control: CGPoint(x: w * 0.15 + lean * w, y: h * 0.22)
        )
        return p
    }
}

private struct PersonSilhouette: View {
    var facingRight: Bool

    var body: some View {
        ZStack {
            Ellipse()
                .fill(Color.black.opacity(0.25))
                .frame(width: 28, height: 8)
                .offset(y: 34)

            VStack(spacing: 0) {
                Circle()
                    .fill(skin)
                    .frame(width: 14, height: 14)
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(cloak)
                    .frame(width: 22, height: 28)
                    .overlay(alignment: facingRight ? .leading : .trailing) {
                        Capsule()
                            .fill(cloak.opacity(0.9))
                            .frame(width: 7, height: 18)
                            .offset(x: facingRight ? -6 : 6, y: 2)
                    }
                HStack(spacing: 4) {
                    Capsule().fill(boot).frame(width: 7, height: 12)
                    Capsule().fill(boot).frame(width: 7, height: 12)
                }
                .offset(y: -2)
            }
        }
        .scaleEffect(x: facingRight ? 1 : -1, y: 1)
        .shadow(color: .black.opacity(0.35), radius: 4, y: 2)
    }

    private var skin: Color { Color(red: 0.86, green: 0.72, blue: 0.55) }
    private var cloak: Color { Color(red: 0.28, green: 0.36, blue: 0.42) }
    private var boot: Color { Color(red: 0.18, green: 0.14, blue: 0.12) }
}

#Preview {
    FirstSparkCeremonyView(onFinished: {})
}
