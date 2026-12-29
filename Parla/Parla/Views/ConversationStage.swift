import SwiftUI

// MARK: - Speech bubble

/// A small chat bubble with who is speaking, the line, and an optional English translation under it.
struct SpeechBubble: View {
    enum Tail { case leading, trailing, left }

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
    var lines: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text(speaker)
                    .font(Parla.caption(12))
                    .foregroundStyle(tail == .trailing ? Parla.turn : Parla.accent)
                Spacer(minLength: 0)
                if let onReplay {
                    Button(action: onReplay) {
                        Image(systemName: "speaker.wave.2")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Parla.muted)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Hear it again")
                }
            }
            if let onReveal {
                Button(action: onReveal) {
                    HStack(spacing: 12) {
                        Image(systemName: "waveform")
                            .font(.system(size: 22, weight: .medium))
                            .foregroundStyle(Parla.accent)
                        Text("Show words")
                            .font(Parla.caption(15))
                            .foregroundStyle(Parla.accent)
                    }
                    .frame(minHeight: 40)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } else {
                Text(text)
                    .font(italic ? Parla.body(text, 16).italic() : Parla.phrase(text, lines == nil ? 21 : 18))
                    .foregroundStyle(Parla.ink)
                    .lineLimit(lines)
                    .lineSpacing(Parla.covers(text, .display) ? 0 : 3)
                    .padding(.vertical, 1)
                    .fixedSize(horizontal: false, vertical: true)
                if let language, lines == nil { ReadingText(line: text, language: language, onPhoto: false) }
                if let translation, !translation.isEmpty {
                    Text(translation)
                        .font(Parla.ui(14))
                        .foregroundStyle(Parla.muted)
                        .lineLimit(lines)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(Parla.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(alignment: tail == .left ? .leading : tail == .leading ? .bottomLeading : .bottomTrailing) {
            BubbleTail()
                .fill(Parla.surface)
                .frame(width: 18, height: 10)
                .rotationEffect(.degrees(tail == .left ? 90 : 0))
                .offset(x: tail == .left ? -17 : tail == .leading ? 24 : -24, y: tail == .left ? 0 : 9.5)
        }
        .compositingGroup()
        .shadow(color: .black.opacity(0.10), radius: 14, y: 6)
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

/// Two characters face each other over the scene, and whoever is talking gets the bubble above their heads.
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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 14) {
            if let line {
                HStack(spacing: 0) {
                    if line.speaker == .you { Spacer(minLength: 36) }
                    SpeechBubble(
                        speaker: line.label,
                        text: line.text,
                        translation: line.translation,
                        tail: line.speaker == .guide ? .leading : .trailing,
                        italic: line.italic,
                        onReveal: line.onReveal,
                        language: line.language
                    )
                    .frame(maxWidth: 320, alignment: line.speaker == .guide ? .leading : .trailing)
                    if line.speaker == .guide { Spacer(minLength: 36) }
                }
                .padding(.horizontal, Parla.gutter)
                .layoutPriority(1)
                .transition(.opacity)
            }

            floor
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .animation(.easeOut(duration: 0.2), value: line?.speaker)
        .animation(.easeInOut(duration: 0.3), value: active)
        .onAppear {
            withAnimation(.easeOut(duration: 0.45)) { entered = true }
        }
    }

    /// Heads sit just under the bubble. The figures are cut off at the panel below.
    private var floor: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let figureH = max(h * (closeUp ? 1.9 : 1.6), 260)
            ZStack(alignment: .top) {
                figure(guide, speaking: active == .guide)
                    .frame(width: figureH * 0.46, height: figureH)
                    .position(x: w * 0.28, y: figureH / 2 + 6)
                    .zIndex(active == .guide ? 2 : 0)
                figure(you, speaking: active == .you)
                    .frame(width: figureH * 0.46, height: figureH)
                    .position(x: w * 0.72, y: figureH / 2 + 6)
                    .zIndex(active == .you ? 2 : 0)
            }
            .opacity(entered ? 1 : 0)
            .offset(y: entered || reduceMotion ? 0 : 16)
        }
        .clipped()
        .accessibilityHidden(true)
    }

    private func figure(_ side: Side, speaking: Bool) -> some View {
        TalkingCharacter(spec: side.spec, pose: side.pose, expression: side.expression, speaking: speaking)
            .scaleEffect(speaking && !reduceMotion ? 1.03 : 1, anchor: .top)
            .brightness(active == nil || speaking ? 0 : -0.06)
    }
}

/// A character who leans in briefly when they start talking, then holds still.
struct TalkingCharacter: View {
    let spec: CharacterSpec
    var pose: Pose = .stand
    var expression: Expression = .neutral
    let speaking: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var nod = false

    var body: some View {
        CharacterView(spec: spec, pose: pose, expression: expression, alive: true)
            .offset(y: nod ? -3 : 0)
            .task(id: speaking) {
                guard speaking, !reduceMotion else { nod = false; return }
                withAnimation(.easeOut(duration: 0.25)) { nod = true }
                try? await Task.sleep(for: .milliseconds(260))
                withAnimation(.easeInOut(duration: 0.35)) { nod = false }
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
                ConversationStage(
                    guide: .init(spec: guide, pose: .stand, expression: s.2),
                    you: .init(spec: settings.playerLook, pose: .stand, expression: s.3),
                    active: s.0,
                    line: s.1,
                    closeUp: true
                )
                .padding(.top, 16)
                .frame(height: 520)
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
                .font(Parla.covers(reading, .displayItalic) ? Parla.displayItalic(16) : Parla.body(reading, 15).italic())
                .foregroundStyle(onPhoto ? Parla.turnOnDark : Parla.accent)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
