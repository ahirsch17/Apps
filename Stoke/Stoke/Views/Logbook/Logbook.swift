import CoreText
import SwiftUI
import UIKit

/// Colors come from the island itself: sand, sea, grass, thatch. A warm sand page with cream panels outlined in ink,
/// green for the action that starts something, red only for warnings and the heart.
enum Logbook {
    // MARK: Palette

    /// The sand every page sits on.
    static let paper = Color(hex: 0xF7E6C1)
    /// Panels and cards laid on the sand.
    static let card = Color(hex: 0xFFF8EA)
    /// Bands, selected rows and pressed states.
    static let paperDeep = Color(hex: 0xF0D6A2)
    static let paperEdge = Color(hex: 0xD9B878)
    static let ink = Color(hex: 0x1C2E38)
    /// Secondary text. 5.8:1 on sand.
    static let inkSoft = Color(hex: 0x4A5A60)
    static let inkFaint = Color(hex: 0x1C2E38, opacity: 0.16)
    static let sea = Color(hex: 0x0A6278)
    static let seaPale = Color(hex: 0xC5E5EA)
    static let rope = Color(hex: 0xF2B134)
    /// Thatch dark enough for text. 5.6:1 on sand.
    static let ropeDeep = Color(hex: 0x7A5200)
    /// The heart, warnings, and ending things. Never the button that starts a workout.
    static let signal = Color(hex: 0xB52E25)
    /// Go, live and positive. 5.3:1 on sand.
    static let seafoam = Color(hex: 0x176B3A)
    static let seafoamPale = Color(hex: 0xD5EEDD)
    /// The brighter green of buttons and bars.
    static let grass = Color(hex: 0x2E9A52)
    static let grassDeep = Color(hex: 0x1B6B37)

    static let outline: CGFloat = 2.5

    // MARK: Type

    static let displayFace = "LilitaOne"

    /// Big numerals and hero headings, in Lilita One.
    static func display(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        face(size, style)
    }

    /// Section and screen headings.
    static func heading(_ size: CGFloat) -> Font {
        face(size, textStyle(for: size))
    }

    /// A fixed size for badges drawn to a set shape.
    static func fixedDisplay(_ size: CGFloat) -> Font {
        registerFonts
        return .custom(displayFace, fixedSize: size)
    }

    /// The display face grows with the reader's text size, like the rest of the type.
    private static func face(_ size: CGFloat, _ style: Font.TextStyle) -> Font {
        registerFonts
        guard size >= 30, let base = UIFont(name: displayFace, size: size) else {
            return .custom(displayFace, size: size, relativeTo: style)
        }
        // Hero numerals stay in bounds so they don't push everything else off the screen.
        return Font(UIFontMetrics(forTextStyle: uiStyle(style)).scaledFont(for: base, maximumPointSize: size * 1.4))
    }

    private static func uiStyle(_ style: Font.TextStyle) -> UIFont.TextStyle {
        switch style {
        case .largeTitle: .largeTitle
        case .title: .title1
        case .title2: .title2
        case .title3: .title3
        case .headline: .headline
        case .callout: .callout
        case .subheadline: .subheadline
        case .footnote: .footnote
        case .caption: .caption1
        case .caption2: .caption2
        default: .body
        }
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
        size >= 17 ? heading(size + 1) : text(size, weight).monospacedDigit()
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
        where url.lastPathComponent.hasPrefix("Stoke") || url.lastPathComponent.hasPrefix("LilitaOne") {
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
        Rectangle().fill(color).frame(height: 1.5)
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

/// A titled block of the page, on a panel of its own.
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
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .floatingPanel()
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
        let tall = max(height + 4, 13)
        let edge: CGFloat = tall >= 16 ? 2.5 : 2
        GeometryReader { proxy in
            let w = proxy.size.width
            let f = min(max(fraction, 0), 1)
            ZStack(alignment: .leading) {
                Capsule().fill(Logbook.paperDeep)
                if f > 0 {
                    Capsule()
                        .fill(tint == Logbook.seafoam ? Logbook.grass : tint)
                        .overlay(alignment: .top) {
                            Capsule().fill(.white.opacity(0.35))
                                .frame(height: max(tall * 0.2, 2))
                                .padding(.horizontal, tall * 0.4)
                                .padding(.top, edge + 1.5)
                        }
                        .overlay { Capsule().strokeBorder(Logbook.ink, lineWidth: edge) }
                        .frame(width: min(max(w * f, tall), w))
                }
                ForEach(ticks, id: \.self) { tick in
                    Circle()
                        .fill(f > tick ? Logbook.card : Logbook.ink.opacity(0.55))
                        .frame(width: 5, height: 5)
                        .offset(x: w * tick - 2.5)
                }
                if let pace, pace > 0.02, pace < 0.98 {
                    Capsule()
                        .fill(f > pace ? Logbook.card : Logbook.ink)
                        .frame(width: 3, height: tall - edge * 2 - 3)
                        .offset(x: w * pace - 1.5)
                }
                Capsule().strokeBorder(Logbook.ink, lineWidth: edge)
            }
        }
        .frame(height: tall)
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
        HStack(spacing: 4) {
            ForEach(0..<max(goal, 1), id: \.self) { i in
                Circle()
                    .fill(i < count ? color : Logbook.paperDeep)
                    .overlay { Circle().strokeBorder(Logbook.ink, lineWidth: 2) }
                    .frame(width: 14, height: 14)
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
            Circle().strokeBorder(Logbook.ink, lineWidth: 2.5)
            VStack(spacing: 0) {
                Text(top).font(Logbook.fixedDisplay(size * 0.16))
                Text(main)
                    .font(Logbook.fixedDisplay(size * 0.3))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                if let bottom {
                    Text(bottom).font(Logbook.fixedDisplay(size * 0.13))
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

/// A panel with an ink outline and a hard offset shadow. Square at the bottom when it meets the edge of the screen.
struct FloatingPanel: ViewModifier {
    var meetsBottomEdge = false
    var fill: Color = Logbook.card
    var radius: CGFloat = 20
    var depth: CGFloat = 4

    func body(content: Content) -> some View {
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: radius,
            bottomLeadingRadius: meetsBottomEdge ? 0 : radius,
            bottomTrailingRadius: meetsBottomEdge ? 0 : radius,
            topTrailingRadius: radius,
            style: .continuous
        )
        content
            .background {
                ZStack {
                    if !meetsBottomEdge {
                        shape.fill(Logbook.ink).offset(x: depth * 0.5, y: depth)
                    }
                    shape.fill(fill)
                }
            }
            .overlay { shape.strokeBorder(Logbook.ink, lineWidth: Logbook.outline).allowsHitTesting(false) }
            .padding(.bottom, meetsBottomEdge ? 0 : depth)
    }
}

extension View {
    func floatingPanel(meetsBottomEdge: Bool = false, fill: Color = Logbook.card, radius: CGFloat = 20, depth: CGFloat = 4) -> some View {
        modifier(FloatingPanel(meetsBottomEdge: meetsBottomEdge, fill: fill, radius: radius, depth: depth))
    }

    /// A small outlined chip over the island.
    func islandChip<S: InsettableShape>(_ shape: S, fill: Color = Logbook.card) -> some View {
        background {
            ZStack {
                shape.fill(Logbook.ink).offset(y: 3)
                shape.fill(fill)
            }
        }
        .overlay { shape.strokeBorder(Logbook.ink, lineWidth: Logbook.outline).allowsHitTesting(false) }
    }

    /// A row of the page set on its own panel.
    func cardPanel(fill: Color = Logbook.card) -> some View {
        padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .floatingPanel(fill: fill)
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

    private let depth: CGFloat = 5

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        if kind == .text {
            configuration.label
                .font(Logbook.text(17, .semibold))
                .foregroundStyle(Logbook.sea)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
                .opacity(pressed ? 0.6 : 1)
        } else {
            configuration.label
                .font(Logbook.heading(19))
                .foregroundStyle(foreground)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
                .frame(minHeight: 44)
                .background {
                    shape.fill(fill)
                        .overlay(alignment: .top) {
                            if kind != .outline {
                                Capsule().fill(.white.opacity(0.22))
                                    .frame(height: 4)
                                    .padding(.horizontal, 16)
                                    .padding(.top, 7)
                            }
                        }
                }
                .overlay { shape.strokeBorder(Logbook.ink, lineWidth: Logbook.outline) }
                .offset(y: pressed ? depth - 1 : 0)
                .background { shape.fill(Logbook.ink).offset(y: depth) }
                .padding(.bottom, depth)
                .contentShape(Rectangle())
                .animation(.easeOut(duration: 0.08), value: pressed)
        }
    }

    private var foreground: Color {
        switch kind {
        case .signal, .ink: .white
        case .outline: Logbook.ink
        case .text: Logbook.sea
        }
    }

    private var fill: Color {
        switch kind {
        case .signal: Logbook.seafoam
        case .ink: Color(hex: 0x34505E)
        case .outline: Logbook.card
        case .text: .clear
        }
    }
}

// MARK: - Lists

/// A section title in Profile and Settings.
struct ListHeading: View {
    let title: String
    init(_ title: String) { self.title = title }

    var body: some View {
        Text(title)
            .font(Logbook.heading(20))
            .foregroundStyle(Logbook.ink)
            .textCase(nil)
            .accessibilityAddTraits(.isHeader)
    }
}

extension View {
    /// Native lists on sand, with cream rows and the island's type.
    func islandList(_ title: String) -> some View {
        scrollContentBackground(.hidden)
            .background(PaperBackground())
            .font(Logbook.text(17))
            .tint(Logbook.sea)
            .islandTitle(title)
    }

    func islandTitle(_ title: String) -> some View {
        navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(title)
                        .font(Logbook.heading(20))
                        .foregroundStyle(Logbook.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .dynamicTypeSize(...DynamicTypeSize.xLarge)
                        .accessibilityAddTraits(.isHeader)
                }
            }
    }

    func islandRows() -> some View {
        listRowBackground(Logbook.card)
            .listRowSeparatorTint(Logbook.inkFaint)
    }
}

// MARK: - Tabular display numerals

/// Each digit gets a fixed cell. Keeps a live BPM from jittering.
struct TabularNumerals: View {
    let text: String
    var size: CGFloat
    var color: Color = Logbook.ink

    /// Lilita One's widest digit, 0, is 0.639 em.
    static let digitWidth: CGFloat = 0.62

    var body: some View {
        let scaled = UIFontMetrics(forTextStyle: .largeTitle).scaledValue(for: size)
        let cell = min(scaled, size * 1.4) * Self.digitWidth
        HStack(spacing: 0) {
            ForEach(Array(text.enumerated()), id: \.offset) { _, char in
                Text(String(char))
                    .font(Logbook.display(size))
                    .foregroundStyle(color)
                    .fixedSize()
                    .frame(width: char.isNumber ? cell : nil)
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
