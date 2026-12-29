import CoreText
import SwiftUI
import UIKit

/// Parla visual system. A quiet storybook: warm paper, one teal for actions, coral for "your turn".
/// The painted scenes and characters carry the color. The interface around them stays plain.
enum Parla {
    static let canvas = Color(hex: 0xF8F5EF)
    static let surface = Color(hex: 0xFFFEFB)
    /// A soft fill for fields and grouped content that needs to stand apart.
    static let wash = Color(hex: 0xEFEAE1)
    static let ink = Color(hex: 0x1C2321)
    static let muted = Color(hex: 0x5E6561)
    static let faint = Color(hex: 0x72786F)
    static let line = Color(hex: 0xE6E0D6)
    static let track = Color(hex: 0xE6E0D6)

    static let accent = Color(hex: 0x0D6A6F)
    static let accentSoft = Color(hex: 0x0D6A6F).opacity(0.09)
    static let accentDeep = Color(hex: 0x0A5458)
    static let success = Color(hex: 0x23784C)
    static let successSoft = Color(hex: 0x23784C).opacity(0.11)
    static let turn = Color(hex: 0xBE442F) // coral, deepened so corrections read as text
    static let turnSoft = Color(hex: 0xBE442F).opacity(0.10)
    static let turnOnDark = Color(hex: 0xFFB8A8)
    static let successOnDark = Color(hex: 0x9BE3BC)
    static let danger = Color(hex: 0xBB2D2F)
    static let dangerSoft = Color(hex: 0xBB2D2F).opacity(0.09)

    static let gutter: CGFloat = 24
    static let radius: CGFloat = 22

    // Legacy aliases
    static let bg = canvas
    static let card = surface
    static let paper = canvas
    static let teal = accent
    static let tealDeep = accentDeep
    static let mint = success
    static let coral = turn
    static let clay = turn

    // MARK: Type

    enum Face: String, CaseIterable {
        case display = "DMSerifDisplay-Regular"
        case displayItalic = "DMSerifDisplay-Italic"
        case regular = "BeVietnamPro-Regular"
        case medium = "BeVietnamPro-Medium"
        case semibold = "BeVietnamPro-SemiBold"
    }

    /// Headings. DM Serif Display has a small x-height, so it is set a touch larger.
    static func display(_ size: CGFloat) -> Font { face(.display, (size * 1.1).rounded()) }
    static func displayItalic(_ size: CGFloat) -> Font { face(.displayItalic, (size * 1.1).rounded()) }
    static func ui(_ size: CGFloat) -> Font { face(.regular, size) }
    static func uiBold(_ size: CGFloat) -> Font { face(.semibold, size) }
    static func label(_ size: CGFloat) -> Font { face(.semibold, size) }
    static func caption(_ size: CGFloat) -> Font { face(.medium, size) }

    /// Target-language words in the display face. Scripts the face doesn't cover take a matching system face for the whole line.
    static func phrase(_ text: String, _ size: CGFloat) -> Font {
        covers(text, .display) ? display(size) : fallback(text, size, weight: .medium)
    }

    /// Body text that may be in any script.
    static func body(_ text: String, _ size: CGFloat, strong: Bool = false) -> Font {
        covers(text, strong ? .semibold : .regular)
            ? (strong ? uiBold(size) : ui(size))
            : fallback(text, size, weight: strong ? .semibold : .regular, serif: false)
    }

    static func face(_ face: Face, _ size: CGFloat) -> Font {
        Font.custom(face.rawValue, size: size, relativeTo: style(for: size))
    }

    private static func style(for size: CGFloat) -> Font.TextStyle {
        switch size {
        case 34...: return .largeTitle
        case 28..<34: return .title
        case 22..<28: return .title2
        case 19..<22: return .title3
        case 17..<19: return .body
        case 15..<17: return .subheadline
        case 13..<15: return .footnote
        default: return .caption
        }
    }

    private static let coverage: [Face: CharacterSet] = Dictionary(uniqueKeysWithValues: Face.allCases.map { face in
        let font = CTFontCreateWithName(face.rawValue as CFString, 16, nil)
        return (face, CTFontCopyCharacterSet(font) as CharacterSet)
    })

    /// True when every letter of `text` is drawn by `face`. Emoji and symbols don't count against it.
    static func covers(_ text: String, _ face: Face) -> Bool {
        guard let set = coverage[face] else { return false }
        for scalar in text.unicodeScalars where scalar.value > 0x7A {
            let p = scalar.properties
            if (p.isAlphabetic || p.numericType != nil), !set.contains(scalar) { return false }
        }
        return true
    }

    private static func fallback(_ text: String, _ size: CGFloat, weight: UIFont.Weight, serif: Bool = true) -> Font {
        // New York carries Cyrillic. Hangul, Han and Devanagari read best in their own system faces.
        let cyrillic = text.unicodeScalars.contains { (0x0400...0x04FF).contains($0.value) }
        let design: UIFontDescriptor.SystemDesign = serif && cyrillic ? .serif : .default
        let scale: CGFloat = serif && !cyrillic ? 0.92 : 1
        let points = (size * scale).rounded()
        let base = UIFont.systemFont(ofSize: points, weight: weight)
        let descriptor = base.fontDescriptor.withDesign(design) ?? base.fontDescriptor
        return Font(UIFontMetrics(forTextStyle: .body).scaledFont(for: UIFont(descriptor: descriptor, size: points)))
    }

    static let rounded = ui(16)
}

/// A target-language line, with room for scripts that are taller than Latin.
struct LineText: View {
    let text: String
    let size: CGFloat

    init(_ text: String, size: CGFloat) {
        self.text = text
        self.size = size
    }

    var body: some View {
        let latin = Parla.covers(text, .display)
        Text(text)
            .font(Parla.phrase(text, size))
            .lineSpacing(latin ? 0 : 4)
            .padding(.vertical, latin ? 0 : 2)
            .fixedSize(horizontal: false, vertical: true)
    }
}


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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let configuration: ButtonStyleConfiguration
    let filled: Bool
    let tint: Color

    var body: some View {
        let shape = Capsule(style: .continuous)
        configuration.label
            .font(Parla.uiBold(17))
            .multilineTextAlignment(.center)
            .foregroundStyle(isEnabled ? (filled ? Color.white : tint) : Parla.faint)
            .padding(.horizontal, 22)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background {
                if !isEnabled { shape.fill(Parla.wash) }
                else { shape.fill(filled ? tint : tint == .white ? Color.white.opacity(0.16) : tint.opacity(0.10)) }
            }
            .contentShape(shape)
            .opacity(configuration.isPressed ? 0.88 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// A small secondary action: an icon and a word, with no box around them.
struct ChipButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Parla.caption(15))
            .foregroundStyle(Parla.muted)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.5 : 1)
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

/// A soft round icon for a single helping action.
struct SoftIcon: View {
    let symbol: String
    var tint: Color = Parla.accent
    var size: CGFloat = 44

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: size * 0.38, weight: .medium))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background(tint.opacity(0.09), in: Circle())
            .contentShape(Circle())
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
    var onArt = false

    private var fraction: CGFloat {
        guard total > 0 else { return 0 }
        return min(1, CGFloat(done) / CGFloat(total))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let label {
                Text(label)
                    .font(Parla.caption(13))
                    .foregroundStyle(Parla.muted)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(onArt ? Color.white.opacity(0.4) : Parla.track)
                    Capsule()
                        .fill(onArt ? Color.white : Parla.accent)
                        .frame(width: max(fraction > 0 ? 8 : 0, geo.size.width * fraction))
                        .animation(.easeOut(duration: 0.25), value: fraction)
                }
            }
            .frame(height: 4)
        }
        .accessibilityElement(children: .ignore)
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
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .parlaCard()
    }
}

/// The light sheet that holds prompts and controls under a scene.
struct BottomPanel<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 20) { content }
            .padding(.horizontal, Parla.gutter)
            .padding(.top, 26)
            .padding(.bottom, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32, style: .continuous)
                    .fill(Parla.surface)
                    .ignoresSafeArea(edges: .bottom)
            )
    }
}

/// An icon for a list row, drawn on its own with no tile behind it.
struct IconTile: View {
    let symbol: String
    var tint: Color = Parla.accent

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 18, weight: .regular))
            .foregroundStyle(tint)
            .frame(width: 28, height: 28)
            .accessibilityHidden(true)
    }
}

/// A round control that sits over a scene.
struct RoundIcon: View {
    let symbol: String

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(Parla.ink)
            .frame(width: 44, height: 44)
            .background(Parla.surface.opacity(0.94), in: Circle())
            .contentShape(Circle())
    }
}

/// A hairline between rows of a plain list.
struct Hairline: View {
    var body: some View { Parla.line.frame(height: 1).accessibilityHidden(true) }
}

/// One row of a plain list: a title, an optional value, and a quiet arrow.
struct PlainRow: View {
    let title: String
    var value: String? = nil
    var symbol: String? = nil
    var trailing = "chevron.right"

    var body: some View {
        HStack(spacing: 14) {
            if let symbol { IconTile(symbol: symbol) }
            Text(title)
                .font(Parla.caption(16))
                .foregroundStyle(Parla.ink)
                .multilineTextAlignment(.leading)
            Spacer(minLength: 8)
            if let value {
                Text(value)
                    .font(Parla.ui(15))
                    .foregroundStyle(Parla.muted)
                    .lineLimit(1)
            }
            Image(systemName: trailing)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Parla.faint.opacity(0.7))
                .accessibilityHidden(true)
        }
        .padding(.vertical, 16)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }
}

extension View {
    /// A soft surface on the canvas, with no outline.
    func parlaCard(radius: CGFloat = Parla.radius) -> some View {
        background(Parla.surface, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
    }

    /// A selectable row: soft fill only when chosen.
    func choice(_ on: Bool) -> some View {
        background(on ? Parla.accentSoft : Parla.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    /// A text card for content that sits over a photo. Blur first, then a dark tint,
    /// so bright parts of the image never wash out the text.
    func photoCard(cornerRadius: CGFloat = 20, darkness: Double = 0.62) -> some View {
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

    /// Off where the scene sits in its own frame and carries no text.
    var washed = true

    @ViewBuilder private var rendered: some View {
        ZStack {
            sceneLayer(for: sceneKey)
            if let overlayKey, overlayKey != sceneKey {
                sceneLayer(for: overlayKey)
                    .transition(.opacity)
            }
            if washed {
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
        }
        .animation(.easeInOut(duration: 0.55), value: overlayKey)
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
