import CoreText
import SwiftUI
import UIKit

/// Colors come from the island itself: sea, grass, thatch. White page, deep-sea text,
/// green for the action that starts something, red only for warnings and the heart.
enum Logbook {
    // MARK: Palette

    static let paper = Color(hex: 0xFFFFFF)
    /// Bands, selected rows and pressed states.
    static let paperDeep = Color(hex: 0xE9F4F5)
    static let paperEdge = Color(hex: 0xC9E0E3)
    static let ink = Color(hex: 0x12303D)
    /// Secondary text. 6.4:1 on white.
    static let inkSoft = Color(hex: 0x4B626D)
    static let inkFaint = Color(hex: 0x12303D, opacity: 0.13)
    static let sea = Color(hex: 0x0B6E85)
    static let seaPale = Color(hex: 0xC5E5EA)
    static let rope = Color(hex: 0xF2B134)
    /// Thatch dark enough for text. 5:1 on white.
    static let ropeDeep = Color(hex: 0x8A5F00)
    /// The heart, warnings, and ending things. Never the button that starts a workout.
    static let signal = Color(hex: 0xC8372D)
    /// Go, live and positive. 5.3:1 on white, both ways round.
    static let seafoam = Color(hex: 0x1B7A43)
    static let seafoamPale = Color(hex: 0xD5EEDD)

    // MARK: Type

    /// Big numerals and hero headings.
    static func display(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        registerFonts
        return .custom("StokeRubik-Bold", size: size, relativeTo: style)
    }

    /// Section and screen headings.
    static func heading(_ size: CGFloat) -> Font {
        registerFonts
        return .custom("StokeRubik-SemiBold", size: size, relativeTo: textStyle(for: size))
    }

    /// Quiet captions.
    static func note(_ size: CGFloat) -> Font {
        registerFonts
        return .custom("StokeRubik-Regular", size: size, relativeTo: textStyle(for: size))
    }

    /// Plain text face for everything readable.
    static func text(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        registerFonts
        let name: String
        switch weight {
        case .bold, .heavy, .black: name = "StokeRubik-Bold"
        case .semibold: name = "StokeRubik-SemiBold"
        case .medium: name = "StokeRubik-Medium"
        default: name = "StokeRubik-Regular"
        }
        return .custom(name, size: size, relativeTo: textStyle(for: size))
    }

    /// Ledger figures: tabular so columns and counters don't wobble.
    static func figures(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        text(size, weight).monospacedDigit()
    }

    static func textStyle(for size: CGFloat) -> Font.TextStyle {
        switch size {
        case 30...: .largeTitle
        case 24..<30: .title
        case 21..<24: .title2
        case 19..<21: .title3
        case 17..<19: .body
        case 15..<17: .subheadline
        case 13..<15: .footnote
        case 12..<13: .caption
        default: .caption2
        }
    }

    private static let registerFonts: Void = {
        for url in Bundle.main.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? []
        where url.lastPathComponent.hasPrefix("Stoke") {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }()

    static func register() { registerFonts }
}

// MARK: - Page

/// The page every screen sits on.
struct PaperBackground: View {
    var tint: Color = Logbook.paper

    var body: some View {
        tint
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }
}

// MARK: - Rules, labels

struct InkRule: View {
    var color: Color = Logbook.inkFaint

    var body: some View {
        Rectangle().fill(color).frame(height: 1)
            .accessibilityHidden(true)
    }
}

/// A small line above or beside something bigger.
struct LogLabel: View {
    let text: String
    var color: Color = Logbook.inkSoft

    init(_ text: String, color: Color = Logbook.inkSoft) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text)
            .font(Logbook.text(15, .medium))
            .foregroundStyle(color)
    }
}

/// A titled block of the page. Space separates blocks, not boxes or rules.
struct LedgerSection<Content: View, Trailing: View>: View {
    let title: String
    @ViewBuilder var trailing: Trailing
    @ViewBuilder var content: Content

    init(_ title: String, @ViewBuilder trailing: () -> Trailing = { EmptyView() }, @ViewBuilder content: () -> Content) {
        self.title = title
        self.trailing = trailing()
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(Logbook.heading(20))
                    .foregroundStyle(Logbook.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                trailing
            }
            content
        }
    }
}

// MARK: - Progress

/// Progress so far, with a mark for where an even week would be by now.
struct InkGauge: View {
    var fraction: Double
    var pace: Double?
    var tint: Color = Logbook.ink
    var height: CGFloat = 14
    /// Small marks along the way, 0...1.
    var ticks: [Double] = []

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let f = min(max(fraction, 0), 1)
            ZStack(alignment: .leading) {
                Capsule().fill(Logbook.inkFaint)
                Capsule()
                    .fill(tint)
                    .frame(width: f > 0 ? max(w * f, height) : 0)
                ForEach(ticks, id: \.self) { tick in
                    Circle()
                        .fill(f > tick ? Logbook.paper : Logbook.inkSoft)
                        .frame(width: 5, height: 5)
                        .offset(x: w * tick - 2.5)
                }
                if let pace, pace > 0.02, pace < 0.98 {
                    Capsule()
                        .fill(f > pace ? Logbook.paper : Logbook.ink)
                        .frame(width: 3, height: height - 4)
                        .offset(x: w * pace - 1.5)
                }
            }
        }
        .frame(height: height)
        .animation(.easeOut(duration: 0.5), value: fraction)
        .accessibilityElement()
        .accessibilityValue("\(Int((min(max(fraction, 0), 1) * 100).rounded())) percent")
    }
}

/// Count as tally strokes, the way a harbor master would mark it: |||| with a slash every five.
struct TallyMarks: View {
    let count: Int
    let goal: Int
    var color: Color = Logbook.ink

    var body: some View {
        HStack(spacing: 7) {
            ForEach(0..<max(goal, 1), id: \.self) { i in
                Capsule()
                    .fill(i < count ? color : Logbook.ink.opacity(0.3))
                    .frame(width: 2.2, height: 16)
                    .rotationEffect(.degrees(Double((i * 37) % 9) - 4))
            }
        }
        .accessibilityElement()
        .accessibilityLabel("\(min(count, goal)) of \(goal)")
    }
}

// MARK: - Stamps

/// A badge for chests, goals and landmarks.
struct Stamp: View {
    var top: String
    var main: String
    var bottom: String? = nil
    var color: Color = Logbook.sea
    var size: CGFloat = 96
    var tilt: Double = -9

    var body: some View {
        ZStack {
            Circle().fill(color)
            VStack(spacing: 0) {
                Text(top).font(.custom("StokeRubik-Medium", size: size * 0.15))
                Text(main)
                    .font(.custom("StokeRubik-Bold", size: size * 0.28))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                if let bottom {
                    Text(bottom).font(.custom("StokeRubik-Medium", size: size * 0.12))
                }
            }
            .padding(.horizontal, size * 0.1)
            .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .rotationEffect(.degrees(tilt))
        .accessibilityElement()
        .accessibilityLabel([top, main, bottom].compactMap { $0 }.joined(separator: " "))
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}

// MARK: - Floating panel

/// A panel laid over the island. Square at the bottom when it meets the edge of the screen.
struct FloatingPanel: ViewModifier {
    var meetsBottomEdge = false

    func body(content: Content) -> some View {
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: 22,
            bottomLeadingRadius: meetsBottomEdge ? 0 : 22,
            bottomTrailingRadius: meetsBottomEdge ? 0 : 22,
            topTrailingRadius: 22,
            style: .continuous
        )
        content.background {
            shape.fill(Logbook.paper)
                .shadow(color: Logbook.ink.opacity(0.16), radius: 14, x: 0, y: 4)
        }
    }
}

extension View {
    func floatingPanel(meetsBottomEdge: Bool = false) -> some View {
        modifier(FloatingPanel(meetsBottomEdge: meetsBottomEdge))
    }
}

// MARK: - Buttons

/// The arrow on anything that opens something.
struct Chevron: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.footnote.weight(.bold))
            .foregroundStyle(Logbook.inkSoft)
            .accessibilityHidden(true)
    }
}

extension View {
    /// A whole row that opens something.
    func opens(_ action: @escaping () -> Void) -> some View {
        Button(action: action) { contentShape(Rectangle()) }
            .buttonStyle(.plain)
    }
}

struct LogbookButtonStyle: ButtonStyle {
    enum Kind {
        /// Starts something or moves on: green.
        case signal
        /// Solid ink.
        case ink
        /// Outlined in ink.
        case outline
        /// Plain text.
        case text
    }
    var kind: Kind

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Logbook.text(17, .semibold))
            .foregroundStyle(foreground)
            .padding(.horizontal, kind == .text ? 0 : 16)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .background(background(pressed: configuration.isPressed))
            .overlay {
                if kind == .outline {
                    RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Logbook.inkFaint, lineWidth: 1.5)
                }
            }
            .scaleEffect(configuration.isPressed && kind != .text ? 0.98 : 1)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }

    private var foreground: Color {
        switch kind {
        case .signal, .ink: .white
        case .outline: Logbook.ink
        case .text: Logbook.sea
        }
    }

    @ViewBuilder private func background(pressed: Bool) -> some View {
        switch kind {
        case .signal:
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Logbook.seafoam.opacity(pressed ? 0.85 : 1))
        case .ink:
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Logbook.ink.opacity(pressed ? 0.85 : 1))
        case .outline:
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(pressed ? Logbook.paperDeep : Color.clear)
        case .text:
            Color.clear
        }
    }
}

// MARK: - Tabular display numerals

/// Each digit gets a fixed cell. Keeps a live BPM from jittering.
struct TabularNumerals: View {
    let text: String
    var size: CGFloat
    var color: Color = Logbook.ink

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(text.enumerated()), id: \.offset) { _, char in
                Text(String(char))
                    .font(Logbook.display(size))
                    .foregroundStyle(color)
                    .frame(width: char.isNumber ? size * 0.6 : nil)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(text)
    }
}

// MARK: - Haptics

enum LogHaptics {
    static func tick() { UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.6) }
    static func thunk() { UIImpactFeedbackGenerator(style: .rigid).impactOccurred() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}
