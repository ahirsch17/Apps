import SwiftUI

/// The first thing a new person sees: three short beats that say what Stoke is for, before any questions.
/// Beat 1: the idea. Beat 2: how effort turns into points. Beat 3: what the points build.
struct StokeIntroView: View {
    let onFinish: () -> Void

    @State private var beat: Int
    @State private var flicker = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static let beatCount = 3

    /// `startBeat` is only for previews and snapshots; the app always starts at beat 0.
    init(startBeat: Int = 0, onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
        _beat = State(initialValue: startBeat)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                LogLabel("Stoke · Harbor log", color: Logbook.ropeDeep)
                Spacer()
                if beat < Self.beatCount - 1 {
                    Button("Skip", action: onFinish)
                        .buttonStyle(LogbookButtonStyle(kind: .text))
                }
            }
            .frame(height: 32)
            .padding(.horizontal, 24)

            Spacer(minLength: 8)

            visual
                .frame(height: 250)
                .id(beat)
                .transition(.opacity.combined(with: .scale(scale: 0.97)))

            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(Logbook.display(38))
                    .foregroundStyle(Logbook.ink)
                    .fixedSize(horizontal: false, vertical: true)
                InkRule(color: Logbook.ink.opacity(0.55), double: true)
                Text(message)
                    .font(Logbook.text(17))
                    .foregroundStyle(Logbook.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 28)
            .padding(.top, 18)
            .id("text\(beat)")
            .transition(.opacity)

            Spacer(minLength: 16)

            HStack(spacing: 14) {
                Text("\(beat + 1) of \(Self.beatCount)")
                    .font(Logbook.figures(13, .medium))
                    .foregroundStyle(Logbook.inkSoft)
                Button(action: advance) {
                    Text(beat == Self.beatCount - 1 ? "Open the log" : "Next")
                        .frame(maxWidth: .infinity, minHeight: 52)
                }
                .buttonStyle(LogbookButtonStyle(kind: beat == Self.beatCount - 1 ? .signal : .ink))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(PaperBackground(chart: beat != 0))
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { flicker = 1 }
        }
    }

    private func advance() {
        LogHaptics.tick()
        if beat < Self.beatCount - 1 {
            withAnimation(.easeInOut(duration: 0.35)) { beat += 1 }
        } else {
            onFinish()
        }
    }

    // MARK: Copy

    var title: String {
        switch beat {
        case 0: return "Your heart lays the planks."
        case 1: return "Harder minutes, more planks."
        default: return "Build a harbor."
        }
    }

    var message: String {
        switch beat {
        case 0: return "Stoke reads heart rate from your Watch or band. Raise it and the work gets done."
        case 1: return "Easy counts. Tempo counts double. Hard counts triple. Health keeps the tally."
        default: return "Make the week's goal and a landmark goes up. Miss it and sharks circle the bay."
        }
    }

    // MARK: Visuals

    @ViewBuilder
    private var visual: some View {
        switch beat {
        case 0:
            ZStack {
                CompassRose()
                    .stroke(Logbook.ink.opacity(0.45), lineWidth: 0.8)
                    .frame(width: 230, height: 230)
                InkIconView(.heart, size: 96, color: Logbook.signal, weight: 1.6)
                    .scaleEffect(1 + 0.05 * flicker)
            }
        case 1:
            HStack(alignment: .bottom, spacing: 26) {
                effortStack("Easy", points: 1)
                effortStack("Tempo", points: 2)
                effortStack("Hard", points: 3)
            }
        default:
            HarborSceneView(state: .display(builds: 4, landmarks: 1), style: .card)
                .frame(height: 250)
                .clipShape(TornEdge(top: true, bottom: true, depth: 6, seed: "intro"))
                .allowsHitTesting(false)
        }
    }

    private func effortStack(_ name: String, points: Int) -> some View {
        VStack(spacing: 6) {
            VStack(spacing: 4) {
                ForEach(0..<points * 2, id: \.self) { _ in
                    InkIconView(.plank, size: 40, color: Logbook.ropeDeep, weight: 1.3)
                        .frame(height: 16)
                }
            }
            .frame(height: 140, alignment: .bottom)
            InkRule(color: Logbook.ink)
                .frame(width: 64)
            Text(name)
                .font(Logbook.heading(18))
                .foregroundStyle(Logbook.ink)
            Text("\(points) pt a minute")
                .font(Logbook.figures(12, .medium))
                .foregroundStyle(Logbook.inkSoft)
        }
        .accessibilityElement(children: .combine)
    }
}
