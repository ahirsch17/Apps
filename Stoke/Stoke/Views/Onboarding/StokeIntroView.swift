import SwiftUI

/// The first thing a new person sees: three short beats that say what Stoke is for, before any questions.
/// Beat 1: the wreck. Beat 2: how effort turns into points. Beat 3: what the points build.
struct StokeIntroView: View {
    let onFinish: () -> Void

    @Binding var beat: Int

    static let beatCount = 3

    init(beat: Binding<Int>, onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
        _beat = beat
    }

    /// For previews and snapshots.
    init(startBeat: Int, onFinish: @escaping () -> Void) {
        self.init(beat: .constant(startBeat), onFinish: onFinish)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Image("Wordmark")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 42)
                    .accessibilityLabel("Stoke")
                Spacer()
                if beat < Self.beatCount - 1 {
                    Button(action: onFinish) {
                        Text("Skip").frame(minWidth: 44, minHeight: 44, alignment: .trailing).contentShape(Rectangle())
                    }
                    .buttonStyle(LogbookButtonStyle(kind: .text))
                }
            }
            .frame(height: 44)
            .padding(.horizontal, 24)

            Spacer(minLength: 8)

            visual
                .frame(minHeight: 250)
                .id(beat)
                .transition(.opacity.combined(with: .scale(scale: 0.97)))

            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(Logbook.display(38))
                    .foregroundStyle(Logbook.ink)
                    .fixedSize(horizontal: false, vertical: true)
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
                Button(action: advance) {
                    Text(beat == Self.beatCount - 1 ? "Get started" : "Next")
                        .frame(maxWidth: .infinity, minHeight: 52)
                }
                .buttonStyle(LogbookButtonStyle(kind: .signal))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(PaperBackground())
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
        case 0: return "This island needs you."
        case 1: return "Cardio rebuilds it."
        default: return "Then watch it grow."
        }
    }

    var message: String {
        switch beat {
        case 0: return "A storm wrecked it and everyone left. Your workouts bring it back."
        case 1: return "Stoke reads your heart rate from Apple Health. The harder you go, the more each minute repairs."
        default: return "People move back in. Meet your weekly goal and a landmark goes up. Miss it and sharks show up."
        }
    }

    // MARK: Visuals

    @ViewBuilder
    private var visual: some View {
        switch beat {
        case 0:
            island(.compute(closedWeeks: [], currentWeekPoints: 0, currentWeekMet: false, shipwreck: true, currentWeekTarget: 90))
        case 1:
            HStack(alignment: .bottom, spacing: 8) {
                effortStack("Easy", points: 1)
                effortStack("Tempo", points: 2)
                effortStack("Brisk", points: 3)
            }
            .padding(.horizontal, 20)
        default:
            island(.display(builds: 12, landmarks: 3))
        }
    }

    private func island(_ state: HarborState) -> some View {
        HarborSceneView(state: state, style: .card)
            .frame(height: 250)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .floatingPanel(radius: 24, depth: 5)
            .padding(.horizontal, 20)
            .allowsHitTesting(false)
    }

    private func effortStack(_ name: String, points: Int) -> some View {
        VStack(spacing: 6) {
            VStack(spacing: 4) {
                ForEach(0..<points * 2, id: \.self) { _ in
                    InkIconView(.plank, size: 44, color: Logbook.ropeDeep, weight: 1.3)
                        .frame(height: 16)
                }
            }
            .frame(height: 140, alignment: .bottom)
            InkRule(color: Logbook.ink)
                .frame(width: 64)
            Text(name)
                .font(Logbook.heading(18))
                .foregroundStyle(Logbook.ink)
            Text(points == 1 ? "1 point\na minute" : "\(points) points\na minute")
                .multilineTextAlignment(.center)
                .font(Logbook.figures(14, .medium))
                .foregroundStyle(Logbook.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity)
        .floatingPanel(radius: 16)
        .accessibilityElement(children: .combine)
    }
}
