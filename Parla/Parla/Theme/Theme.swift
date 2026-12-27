import SwiftUI
import UIKit

/// Parla visual system. Episode-style story game: light, simple, illustrated.
/// The painted scenes carry the color. Controls stay on plain light surfaces, with teal for actions and coral for "your turn".
enum Parla {
    static let canvas = Color(red: 0.957, green: 0.965, blue: 0.968)
    static let surface = Color(red: 1, green: 1, blue: 1)
    static let ink = Color(red: 0.10, green: 0.14, blue: 0.17)
    static let muted = Color(red: 0.34, green: 0.38, blue: 0.41)
    static let faint = Color(red: 0.42, green: 0.46, blue: 0.49)
    static let line = Color(red: 0.88, green: 0.90, blue: 0.91)
    static let track = Color(red: 0.88, green: 0.90, blue: 0.91)

    // Friendly teal, playful, not heavy editorial.
    static let accent = Color(red: 0.0, green: 0.43, blue: 0.47)
    static let accentSoft = Color(red: 0.0, green: 0.43, blue: 0.47).opacity(0.12)
    static let accentDeep = Color(red: 0.0, green: 0.33, blue: 0.37)
    static let success = Color(red: 0.24, green: 0.49, blue: 0.38)
    static let successSoft = Color(red: 0.24, green: 0.49, blue: 0.38).opacity(0.14)
    static let turn = Color(red: 0.69, green: 0.34, blue: 0.32) // coral, deepened so corrections read as text
    static let turnSoft = Color(red: 0.69, green: 0.34, blue: 0.32).opacity(0.14)
    // The same coral and green for text on dark photo cards, where the deep versions drop below 2:1.
    static let turnOnDark = Color(red: 1.0, green: 0.72, blue: 0.66)
    static let successOnDark = Color(red: 0.58, green: 0.88, blue: 0.72)
    static let danger = Color(red: 0.72, green: 0.25, blue: 0.29)
    static let dangerSoft = Color(red: 0.72, green: 0.25, blue: 0.29).opacity(0.12)

    // Legacy aliases
    static let bg = canvas
    static let card = surface
    static let paper = canvas
    static let teal = accent
    static let tealDeep = accentDeep
    static let mint = success
    static let coral = turn
    static let clay = turn

    static func display(_ size: CGFloat) -> Font {
        scaled(size, weight: .semibold, design: .rounded)
    }
    static func displayItalic(_ size: CGFloat) -> Font {
        scaled(size, weight: .medium, design: .rounded, italic: true)
    }
    static func ui(_ size: CGFloat) -> Font {
        scaled(size, weight: .regular, design: .default)
    }
    static func uiBold(_ size: CGFloat) -> Font {
        scaled(size, weight: .semibold, design: .default)
    }

    /// Scales with the user's Text Size setting. At the default size the result is the same as before.
    static func scaled(_ size: CGFloat, weight: UIFont.Weight, design: UIFontDescriptor.SystemDesign, italic: Bool = false) -> Font {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        var descriptor = base.fontDescriptor.withDesign(design) ?? base.fontDescriptor
        if italic, let slanted = descriptor.withSymbolicTraits(.traitItalic) { descriptor = slanted }
        let font = UIFont(descriptor: descriptor, size: size)
        return Font(UIFontMetrics(forTextStyle: .body).scaledFont(for: font))
    }
    static func label(_ size: CGFloat) -> Font {
        scaled(size, weight: .semibold, design: .default)
    }
    static func caption(_ size: CGFloat) -> Font {
        scaled(size, weight: .medium, design: .default)
    }

    static let rounded = ui(16)
}

/// Temporary bridge while call sites migrate.
typealias SF = Parla

// MARK: - Buttons

struct PrimaryButton: ButtonStyle {
    var filled: Bool = true
    var tint: Color = Parla.accent

    func makeBody(configuration: Configuration) -> some View {
        PrimaryButtonBody(configuration: configuration, filled: filled, tint: tint)
    }
}

/// A separate view so the style can read `isEnabled`. Disabled buttons fade instead of looking tappable.
private struct PrimaryButtonBody: View {
    @Environment(\.isEnabled) private var isEnabled
    let configuration: ButtonStyleConfiguration
    let filled: Bool
    let tint: Color

    var body: some View {
        configuration.label
            .font(Parla.uiBold(17))
            .foregroundStyle(filled ? Color.white : tint)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(filled ? tint : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(filled ? Color.clear : tint.opacity(0.28), lineWidth: 1.5)
            )
            .opacity(isEnabled ? (configuration.isPressed ? 0.82 : 1) : 0.45)
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Text or an icon on its own. The space around it takes taps too, so nobody has to aim.
struct QuietButton: ButtonStyle {
    var alignment: Alignment = .center

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(minWidth: 44, minHeight: 44, alignment: alignment)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

typealias StampButton = PrimaryButton

// MARK: - Shared pieces

struct StageChip: View {
    let text: String
    var tone: Tone = .neutral

    enum Tone { case neutral, accent, turn, success, danger }

    var body: some View {
        Text(text)
            .font(Parla.caption(13))
            .foregroundStyle(foreground)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(background)
            .clipShape(Capsule())
    }

    private var foreground: Color {
        switch tone {
        case .neutral: return Parla.muted
        case .accent: return Parla.accent
        case .turn: return Parla.turn
        case .success: return Parla.success
        case .danger: return Parla.danger
        }
    }

    private var background: Color {
        switch tone {
        case .neutral: return Parla.line.opacity(0.55)
        case .accent: return Parla.accentSoft
        case .turn: return Parla.turnSoft
        case .success: return Parla.successSoft
        case .danger: return Parla.danger.opacity(0.14)
        }
    }
}

struct ProgressMeter: View {
    let done: Int
    let total: Int
    var label: String? = nil

    private var fraction: CGFloat {
        guard total > 0 else { return 0 }
        return min(1, CGFloat(done) / CGFloat(total))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let label {
                Text(label)
                    .font(Parla.caption(13))
                    .foregroundStyle(Parla.muted)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Parla.track)
                    Capsule()
                        .fill(Parla.accent)
                        .frame(width: max(fraction > 0 ? 10 : 0, geo.size.width * fraction))
                        .animation(.easeOut(duration: 0.25), value: fraction)
                }
            }
            .frame(height: 8)
        }
        .accessibilityLabel(label ?? "\(done) of \(total)")
    }
}

struct RepTicks: View {
    let filled: Int
    var total: Int = SpeakPath.repsToPass

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<total, id: \.self) { index in
                Circle()
                    .fill(index < filled ? Parla.accent : Parla.track)
                    .frame(width: 8, height: 8)
            }
        }
        .accessibilityLabel("\(min(filled, total)) of \(total)")
    }
}

/// Character portrait: photo/art asset when happy and bundled, otherwise expressive illustrated bust (or warm monogram).
struct TutorMark: View {
    let name: String
    var active: Bool = false
    var size: CGFloat = 120
    var assetName: String? = nil
    var stage: CharacterStage = .stranger
    var expression: Expression = .happy

    private var guideSpec: CharacterSpec? {
        if let guide = TutorCharacter.all.first(where: {
            $0.name == name || (assetName?.hasPrefix($0.assetPrefix) == true)
        }) {
            return Cast.guide(for: guide.language, stage: stage)
        }
        return nil
    }

    var body: some View {
        Group {
            // Every character is drawn the same way, so the guide always matches the player.
            if let spec = guideSpec {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: stage.gradient,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    CharacterBust(spec: spec, expression: expression)
                }
            } else {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: stage.gradient,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Text(letter)
                        .font(Parla.display(size * 0.36))
                        .foregroundStyle(.white.opacity(0.92))
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay(
            Circle()
                .stroke(active ? Parla.accent : Color.white.opacity(0.85), lineWidth: active ? 3 : 2)
        )
        .shadow(color: Parla.accent.opacity(active ? 0.22 : 0.08), radius: active ? 12 : 6, y: 4)
        .accessibilityLabel(name)
    }

    private var letter: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return String(trimmed.prefix(1)).uppercased()
    }
}

struct SessionCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Parla.surface.opacity(0.96))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Parla.line.opacity(0.55), lineWidth: 1)
            )
    }
}

extension View {
    /// A text card for content that sits over a photo. Blur first, then a dark tint,
    /// so bright parts of the image never wash out the text.
    func photoCard(cornerRadius: CGFloat = 14, darkness: Double = 0.62) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return self.background(
            ZStack {
                shape.fill(.ultraThinMaterial)
                shape.fill(Color.black.opacity(darkness))
            }
        )
    }
}

/// Full-bleed story scene with optional keyword overlay.
struct SceneBackdrop: View {
    let sceneKey: String
    var overlayKey: String? = nil

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drifting = false

    @ViewBuilder private var rendered: some View {
        ZStack {
            sceneLayer(for: sceneKey)
            if let overlayKey, overlayKey != sceneKey {
                sceneLayer(for: overlayKey)
                    .transition(.opacity)
            }
            // Keep keyword overlays readable — heavy wash made sun/rain look like muddy UI chrome.
            let heavy = overlayKey == nil
            LinearGradient(
                colors: [
                    Color.black.opacity(heavy ? 0.28 : 0.12),
                    Color.black.opacity(heavy ? 0.34 : 0.18),
                    Color.black.opacity(heavy ? 0.58 : 0.42)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .animation(.easeInOut(duration: 0.55), value: overlayKey)
        .onAppear {
            guard !reduceMotion else { return }
            // A slow camera drift, so the place feels lived in rather than a still photo.
            withAnimation(.easeInOut(duration: 22).repeatForever(autoreverses: true)) { drifting = true }
        }
    }

    var body: some View {
        rendered.accessibilityHidden(true)
    }

    @ViewBuilder
    private func sceneLayer(for generic: String) -> some View {
        let key = Locations.resolve(generic)
        if UIImage(named: key) != nil {
            // Fill the screen by proposed size, never by image intrinsic size.
            // A scaledToFill image without a fixed frame widens the layout on small
            // phones and pushes the text off both edges.
            GeometryReader { geo in
                Image(key)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .scaleEffect(drifting ? 1.08 : 1.03)
                    .offset(x: drifting ? -geo.size.width * 0.015 : geo.size.width * 0.015)
                    .clipped()
            }
        } else {
            ScenePalette.gradient(for: key)
        }
    }
}

enum ScenePalette {
    static func gradient(for key: String) -> some View {
        let colors = colors(for: key)
        return ZStack {
            LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
            // Soft vignette + grain-like noise via overlapping ellipses
            Circle()
                .fill(colors.last?.opacity(0.35) ?? .clear)
                .frame(width: 420, height: 420)
                .blur(radius: 60)
                .offset(x: 80, y: 140)
            Circle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 280, height: 280)
                .blur(radius: 40)
                .offset(x: -90, y: -160)
        }
    }

    static func colors(for key: String) -> [Color] {
        switch key {
        case "scene_cafe", "kw_cafe":
            return [Color(red: 1.0, green: 0.90, blue: 0.84), Color(red: 0.95, green: 0.72, blue: 0.62), Color(red: 0.55, green: 0.72, blue: 0.74)]
        case "scene_terrace":
            return [Color(red: 1.0, green: 0.93, blue: 0.82), Color(red: 0.72, green: 0.82, blue: 0.78), Color(red: 0.45, green: 0.68, blue: 0.72)]
        case "scene_plaza", "kw_sol":
            return [Color(red: 0.72, green: 0.86, blue: 0.95), Color(red: 1.0, green: 0.88, blue: 0.62), Color(red: 0.62, green: 0.82, blue: 0.72)]
        case "scene_road", "kw_bus", "kw_izquierda", "kw_derecha":
            return [Color(red: 0.98, green: 0.90, blue: 0.84), Color(red: 0.85, green: 0.78, blue: 0.70), Color(red: 0.55, green: 0.70, blue: 0.74)]
        case "scene_cabin", "kw_casa":
            return [Color(red: 0.92, green: 0.86, blue: 0.78), Color(red: 0.70, green: 0.82, blue: 0.80), Color(red: 0.48, green: 0.62, blue: 0.64)]
        case "scene_stall", "kw_trabajo":
            return [Color(red: 1.0, green: 0.88, blue: 0.78), Color(red: 0.95, green: 0.70, blue: 0.55), Color(red: 0.55, green: 0.72, blue: 0.70)]
        case "scene_sunset":
            return [Color(red: 1.0, green: 0.78, blue: 0.62), Color(red: 0.95, green: 0.55, blue: 0.55), Color(red: 0.55, green: 0.48, blue: 0.68)]
        case "kw_playa", "kw_mar":
            return [Color(red: 0.62, green: 0.86, blue: 0.92), Color(red: 1.0, green: 0.94, blue: 0.82), Color(red: 0.35, green: 0.68, blue: 0.75)]
        case "kw_lluvia":
            return [Color(red: 0.72, green: 0.78, blue: 0.88), Color(red: 0.55, green: 0.62, blue: 0.74), Color(red: 0.92, green: 0.90, blue: 0.94)]
        case "kw_frio":
            return [Color(red: 0.78, green: 0.88, blue: 0.95), Color(red: 0.88, green: 0.93, blue: 0.98), Color(red: 0.55, green: 0.68, blue: 0.80)]
        case "kw_calor":
            return [Color(red: 1.0, green: 0.85, blue: 0.55), Color(red: 1.0, green: 0.62, blue: 0.42), Color(red: 0.95, green: 0.48, blue: 0.40)]
        default:
            return [Parla.canvas, Parla.accentSoft, Parla.accent]
        }
    }
}
