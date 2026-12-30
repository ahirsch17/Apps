import SwiftUI

struct ContentView: View {
    @StateObject private var engine = RaceEngine()

    var body: some View {
        if engine.plan == nil { noPlan } else { race }
    }

    private var noPlan: some View {
        VStack(spacing: 10) {
            Image(systemName: "iphone")
                .font(.system(size: 40, weight: .semibold))
                .foregroundStyle(RaceStyle.first)
            Text("Make your plan on your iPhone")
                .font(.system(size: 22, weight: .heavy).width(.condensed))
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 12)
    }

    private var race: some View {
        ZStack {
            (finished ? RaceStyle.first : background).ignoresSafeArea()
            fill.ignoresSafeArea()

            VStack(spacing: 0) {
                Text(finished ? " " : engine.estimateText)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(finished ? .black : estimateColor)
                    .monospacedDigit()
                    .accessibilityHidden(finished)

                Spacer(minLength: 0)

                VStack(spacing: -2) {
                    Text(whoAndWhat)
                        .font(.system(size: 22, weight: .heavy).width(.condensed))
                        .foregroundStyle(titleColor)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                        .multilineTextAlignment(.center)

                    Text(engine.centerText)
                        .font(.system(size: centerFontSize, weight: .black).width(.condensed))
                        .foregroundStyle(finished ? .black : .white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.4)
                        .monospacedDigit()
                }

                Spacer(minLength: 0)

                Text(handoffLine)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(finished ? .black : .white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .multilineTextAlignment(.center)
                    .frame(minHeight: 24)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
        }
        .contentShape(Rectangle())
        .onTapGesture(count: 2) { engine.handleTap() }
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 0.55)
                .onEnded { _ in engine.handleTap() }
        )
    }

    /// The screen fills from the bottom in the color of whoever is working. In a break it drains.
    private var fill: some View {
        GeometryReader { geo in
            let color = RaceStyle.color(for: engine.athlete)
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                Rectangle().fill(color.opacity(0.34)).frame(height: geo.size.height * engine.fraction)
            }
            .opacity(engine.isFlashingRed || engine.phase == .idle || finished ? 0 : 1)
        }
        .accessibilityHidden(true)
    }

    private var finished: Bool { engine.phase == .finished }

    private var titleColor: Color {
        if finished { return .black }
        guard !engine.isFlashingRed, let athlete = engine.athlete else { return .white }
        return RaceStyle.color(for: athlete)
    }

    /// "Sam · Ski", or just the station on runs and when racing solo.
    private var whoAndWhat: String {
        guard let name = engine.athleteName else { return engine.stationTitle }
        return "\(name) · \(engine.stationTitle)"
    }

    /// One glanceable line. During work: next person/station. During buffer: who opens.
    private var handoffLine: String {
        if engine.phase == .idle {
            return "Hold or double-tap"
        }
        if finished { return "Hold to reset" }
        if case .redAlert = engine.phase {
            return "Hold or double-tap"
        }

        let preferActive: Bool
        if case .buffering = engine.phase {
            preferActive = true
        } else {
            preferActive = false
        }

        if preferActive, let active = engine.activeSlot {
            return formatSlot(active)
        }
        if let upcoming = engine.upcomingSlot {
            return "Next " + formatSlot(upcoming)
        }
        if let active = engine.activeSlot {
            return formatSlot(active)
        }
        return " "
    }

    private func formatSlot(_ slot: HandoffSlot) -> String {
        [slot.title, slot.subtitle].filter { !$0.isEmpty }.joined(separator: "  ")
    }

    private var background: Color {
        engine.isFlashingRed ? .red : .black
    }

    private var estimateColor: Color {
        if engine.isFlashingRed { return .white }
        switch engine.estimateStatus {
        case .ahead: return Color(red: 0.45, green: 0.92, blue: 0.55)
        case .behind: return Color(red: 1.0, green: 0.5, blue: 0.45)
        case .onPace: return .white.opacity(0.8)
        }
    }

    private var centerFontSize: CGFloat {
        if case .buffering = engine.phase { return 72 }
        if engine.phase == .idle || engine.phase == .finished { return 54 }
        let n = engine.centerText.count
        if n >= 9 { return 48 }
        if n >= 6 { return 58 }
        return 72
    }
}

#Preview {
    ContentView()
}
