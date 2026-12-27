import SwiftUI

// MARK: - Speech bubble

/// A small chat bubble with who is speaking, the line, and an optional English translation under it.
struct SpeechBubble: View {
    enum Tail { case leading, trailing }

    let speaker: String
    let text: String
    var translation: String?
    var tail: Tail = .leading
    var italic = false
    var onReplay: (() -> Void)?
    /// Set while the words are hidden for listening practice. Tapping shows them.
    var onReveal: (() -> Void)?
    /// Set to spell out how the line sounds, for languages with their own script.
    var language: Language?

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 8) {
                Text(speaker)
                    .font(Parla.caption(13))
                    .foregroundStyle(Parla.muted)
                Spacer(minLength: 0)
                if let onReplay {
                    Button(action: onReplay) {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Parla.accent)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Hear it again")
                }
            }
            if let onReveal {
                Button(action: onReveal) {
                    HStack(spacing: 12) {
                        Image(systemName: "waveform")
                            .font(.system(size: 26, weight: .semibold))
                            .foregroundStyle(Parla.turn)
                        Text("Show words")
                            .font(Parla.uiBold(15))
                            .foregroundStyle(Parla.accent)
                    }
                    .frame(minHeight: 36)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } else {
            Text(text)
                .font(italic ? Parla.ui(16).italic() : Parla.uiBold(18))
                .foregroundStyle(Parla.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let language { ReadingText(line: text, language: language, onPhoto: false) }
            if let translation, !translation.isEmpty {
                Text(translation)
                    .font(Parla.ui(14))
                    .foregroundStyle(Parla.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(Parla.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Parla.line, lineWidth: 1))
        .overlay(alignment: tail == .leading ? .bottomLeading : .bottomTrailing) {
            BubbleTail()
                .fill(Parla.surface)
                .overlay(BubbleTail().stroke(Parla.line, lineWidth: 1))
                .frame(width: 18, height: 10)
                .offset(x: tail == .leading ? 26 : -26, y: 9)
        }
        .shadow(color: .black.opacity(0.18), radius: 6, y: 3)
    }
}

/// The little pointer under a bubble, aimed at the speaker.
private struct BubbleTail: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 0, y: 0))
        p.addLine(to: CGPoint(x: rect.width, y: 0))
        p.addLine(to: CGPoint(x: rect.width / 2, y: rect.height))
        p.closeSubpath()
        return p
    }
}

// MARK: - Conversation stage

/// Two characters face each other over the scene, and whoever is talking gets the bubble.
/// Framed as a visual-novel close-up so faces read first — not tiny full-body stickers.
struct ConversationStage: View {
    enum Speaker { case guide, you }

    struct Side {
        var spec: CharacterSpec
        var pose: Pose
        var expression: Expression
    }

    struct Line {
        var speaker: Speaker
        var label: String
        var text: String
        var translation: String?
        var italic = false
        var onReveal: (() -> Void)?
        var language: Language?
    }

    let guide: Side
    let you: Side
    /// Who is talking right now. Nil means nobody is, so both stand still.
    let active: Speaker?
    let line: Line?
    /// Tighter crop while you read / speak — faces fill more of the stage.
    var closeUp = false

    @State private var entered = false

    private var illustrated: Bool {
        CharacterArt.image(for: guide.spec, expression: guide.expression) != nil
            || CharacterArt.image(for: you.spec, expression: you.expression) != nil
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .top) {
                if let line {
                    HStack(spacing: 0) {
                        if line.speaker == .you { Spacer(minLength: 40) }
                        SpeechBubble(
                            speaker: line.label,
                            text: line.text,
                            translation: line.translation,
                            tail: line.speaker == .guide ? .leading : .trailing,
                            italic: line.italic,
                            onReveal: line.onReveal,
                            language: line.language
                        )
                        .frame(maxWidth: 280, alignment: line.speaker == .guide ? .leading : .trailing)
                        if line.speaker == .guide { Spacer(minLength: 40) }
                    }
                    .padding(.horizontal, 14)
                    .id(line.label + line.text)
                    .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: line.speaker == .guide ? .bottomLeading : .bottomTrailing)))
                }
            }
            .frame(height: 110, alignment: .bottom)
            .frame(maxWidth: .infinity)

            if illustrated {
                illustratedFloor
            } else {
                HStack(alignment: .bottom) {
                    figure(guide, speaking: active == .guide)
                    Spacer(minLength: 0)
                    figure(you, speaking: active == .you)
                }
                .padding(.horizontal, 24)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: line?.text)
        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: active)
        .animation(.easeInOut(duration: 0.35), value: closeUp)
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.82).delay(0.15)) { entered = true }
        }
    }

    /// Knee-up / bust framing. Heads sit large in the frame so expression changes are readable.
    private var illustratedFloor: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            // Close-up pulls the crop toward the face; wide shot still shows shoulders.
            let figureH = h * (closeUp ? 2.15 : 1.72)
            let lean: CGFloat = active == .guide ? 18 : (active == .you ? -18 : 0)
            let yBias = closeUp ? h * 0.12 : h * 0.04
            ZStack(alignment: .bottom) {
                artFigure(guide, speaking: active == .guide)
                    .frame(width: w * (closeUp ? 0.50 : 0.44), height: figureH)
                    .position(x: w * 0.26, y: figureH / 2 + yBias)
                    .offset(x: entered ? 0 : -w * 0.55)
                    .zIndex(active == .guide ? 2 : 0)
                artFigure(you, speaking: active == .you)
                    .frame(width: w * (closeUp ? 0.50 : 0.44), height: figureH)
                    .position(x: w * 0.74, y: figureH / 2 + yBias)
                    .offset(x: entered ? 0 : w * 0.55)
                    .zIndex(active == .you ? 2 : 0)
            }
            .frame(width: w, height: h, alignment: .top)
            .offset(x: lean)
            .scaleEffect(active == nil ? 1 : 1.03, anchor: .bottom)
            .mask(
                LinearGradient(
                    stops: [
                        .init(color: .black, location: 0),
                        .init(color: .black, location: closeUp ? 0.72 : 0.78),
                        .init(color: .clear, location: 1)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
        // Fixed height so listen / speak never resizes the stage and shoves the prompt.
        .frame(height: 268)
        .clipped()
    }

    private func artFigure(_ side: Side, speaking: Bool) -> some View {
        TalkingCharacter(spec: side.spec, pose: side.pose, expression: side.expression, speaking: speaking)
        .scaleEffect(speaking ? 1.05 : (active == nil ? 1 : 0.94), anchor: .bottom)
        .brightness(active == nil || speaking ? 0 : -0.10)
        .saturation(active == nil || speaking ? 1 : 0.85)
    }

    private func figure(_ side: Side, speaking: Bool) -> some View {
        CharacterView(spec: side.spec, pose: speaking ? .talk : side.pose, expression: side.expression, alive: !speaking)
            .frame(width: closeUp ? 110 : 96, height: closeUp ? 210 : 180)
            .scaleEffect(speaking ? 1.04 : 1, anchor: .bottom)
            .opacity(active == nil || speaking ? 1 : 0.72)
    }
}

/// A character who idles while quiet and visibly talks while `speaking`.
/// The art is whole-body, so talking is carried by movement: swapping faces would also swap arms.
struct TalkingCharacter: View {
    let spec: CharacterSpec
    var pose: Pose = .stand
    var expression: Expression = .neutral
    let speaking: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if speaking && !reduceMotion {
            TimelineView(.animation(minimumInterval: 1 / 30)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                // Uneven rhythms read as speech; one steady sine reads as a metronome.
                let bounce = abs(sin(t * 2 * .pi * 2.3)) * (0.7 + 0.3 * sin(t * 2 * .pi * 0.9))
                let nod = sin(t * 2 * .pi * 1.1 + 0.7) + 0.4 * sin(t * 2 * .pi * 2.9)
                CharacterView(spec: spec, pose: pose, expression: expression, alive: false)
                    .rotationEffect(.degrees(nod * 1.1), anchor: .bottom)
                    .scaleEffect(1 + 0.008 * bounce, anchor: .bottom)
                    .offset(y: -CGFloat(bounce) * 3)
            }
        } else {
            CharacterView(spec: spec, pose: pose, expression: expression, alive: true)
        }
    }
}

#if DEBUG
/// Debug-only: the stage cycling through who is talking, for screenshots without the mic.
struct StagePreview: View {
    @EnvironmentObject private var settings: SettingsStore
    @State private var step = Int(ProcessInfo.processInfo.environment["PARLA_STEP"] ?? "0") ?? 0

    var body: some View {
        let guide = Cast.guide(for: .spanish, stage: .stranger)
        let states: [(ConversationStage.Speaker?, ConversationStage.Line?, Expression, Expression)] = [
            (.guide, .init(speaker: .guide, label: "Sofía", text: "¡Hola! Soy Sofía.", translation: "Hi! I'm Sofía."), .laugh, .neutral),
            (.you, .init(speaker: .you, label: "You", text: "Mucho gusto."), .neutral, .happy),
            (nil, nil, .happy, .laugh),
            (.guide, .init(speaker: .guide, label: "Sofía", text: "¿De dónde eres?", translation: "Where are you from?"), .happy, .thinking)
        ]
        let s = states[step % states.count]
        ZStack {
            SceneBackdrop(sceneKey: "scene_cafe").ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer().frame(height: 90)
                ConversationStage(
                    guide: .init(spec: guide, pose: .stand, expression: s.2),
                    you: .init(spec: settings.playerLook, pose: .stand, expression: s.3),
                    active: s.0,
                    line: s.1,
                    closeUp: true
                )
                HStack(spacing: 12) {
                    ForEach([guide, settings.playerLook], id: \.art) { spec in
                        CharacterBust(spec: spec, expression: .happy)
                            .frame(width: 56, height: 56)
                            .background(Parla.accentSoft)
                            .clipShape(Circle())
                    }
                }
                .padding(.top, 24)
                Spacer()
            }
        }
        .onTapGesture { withAnimation { step += 1 } }
    }
}
#endif

/// How the line above sounds, in Latin letters. Nothing for languages that already use them.
struct ReadingText: View {
    let line: String
    let language: Language
    var onPhoto = true

    var body: some View {
        if let reading = Reading.of(line, language: language) {
            Text(reading)
                .font(Parla.caption(16))
                .foregroundStyle(onPhoto ? Parla.turnOnDark : Parla.turn)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
