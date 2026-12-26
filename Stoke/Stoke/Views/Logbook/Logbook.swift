import CoreText
import SwiftUI
import UIKit

/// The harbor logbook: warm chart paper, navy ink, a red signal used once per screen.
enum Logbook {
    // MARK: Palette

    static let paper = Color(hex: 0xF3EAD7)
    /// Bands, slips and pressed states, a shade darker than the page.
    static let paperDeep = Color(hex: 0xE8DBBF)
    static let paperEdge = Color(hex: 0xD6C29C)
    static let ink = Color(hex: 0x1E2A3A)
    /// Secondary text. 5.6:1 on paper.
    static let inkSoft = Color(hex: 0x4F5B69)
    static let inkFaint = Color(hex: 0x1E2A3A, opacity: 0.18)
    static let sea = Color(hex: 0x2D6A88)
    static let seaPale = Color(hex: 0xC9DCDB)
    static let rope = Color(hex: 0xB48A57)
    /// Rope dark enough for text. 4.6:1 on paper.
    static let ropeDeep = Color(hex: 0x86602F)
    /// The one key action or alert on a screen.
    static let signal = Color(hex: 0xBF3B2B)
    /// Live and positive. 4.7:1 on paper.
    static let seafoam = Color(hex: 0x2A7A66)
    static let seafoamPale = Color(hex: 0xCFE5DA)

    // MARK: Type

    /// Big numerals and hero headings: soft, wide-optical Fraunces.
    static func display(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        registerFonts
        return .custom("StokeFraunces-Display", size: size, relativeTo: style)
    }

    /// Section and screen headings.
    static func heading(_ size: CGFloat) -> Font {
        registerFonts
        return .custom("StokeFraunces-Heading", size: size, relativeTo: textStyle(for: size))
    }

    /// Serif notes: log entries, quiet captions.
    static func note(_ size: CGFloat) -> Font {
        registerFonts
        return .custom("StokeFraunces-Text", size: size, relativeTo: textStyle(for: size))
    }

    /// Plain text face for everything readable.
    static func text(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        registerFonts
        let name: String
        switch weight {
        case .bold, .heavy, .black: name = "StokePlex-Bold"
        case .semibold: name = "StokePlex-SemiBold"
        case .medium: name = "StokePlex-Medium"
        default: name = "StokePlex-Regular"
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

// MARK: - Paper

/// Seeded speckle and fibre texture, drawn once and tiled.
enum PaperGrain {
    static let tile: UIImage = {
        let size = CGSize(width: 220, height: 220)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = false
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            var random = HarborRandom(seed: "paper-grain")
            let cg = context.cgContext
            for _ in 0..<2600 {
                let x = CGFloat(random.unit()) * size.width
                let y = CGFloat(random.unit()) * size.height
                let r = 0.25 + CGFloat(random.unit()) * 0.6
                let dark = random.unit() < 0.7
                let alpha = CGFloat(0.025 + random.unit() * 0.05)
                cg.setFillColor(dark ? UIColor(red: 0.30, green: 0.22, blue: 0.12, alpha: alpha).cgColor : UIColor(white: 1, alpha: alpha * 1.6).cgColor)
                cg.fillEllipse(in: CGRect(x: x, y: y, width: r, height: r))
            }
            cg.setLineCap(.round)
            for _ in 0..<70 {
                let x = CGFloat(random.unit()) * size.width
                let y = CGFloat(random.unit()) * size.height
                let angle = CGFloat(random.unit()) * .pi
                let length = 3 + CGFloat(random.unit()) * 9
                cg.setStrokeColor(UIColor(red: 0.42, green: 0.32, blue: 0.18, alpha: 0.05).cgColor)
                cg.setLineWidth(0.4)
                cg.move(to: CGPoint(x: x, y: y))
                cg.addLine(to: CGPoint(x: x + cos(angle) * length, y: y + sin(angle) * length))
                cg.strokePath()
            }
        }
    }()
}

/// The page every logbook screen sits on.
struct PaperBackground: View {
    var tint: Color = Logbook.paper
    /// Faint chart linework behind the content.
    var chart = false

    var body: some View {
        ZStack {
            tint
            Image(uiImage: PaperGrain.tile)
                .resizable(resizingMode: .tile)
            RadialGradient(colors: [.clear, Logbook.paperEdge.opacity(0.35)], center: .center, startRadius: 200, endRadius: 700)
            if chart {
                GeometryReader { proxy in
                    DepthContours()
                        .stroke(Logbook.sea.opacity(0.10), lineWidth: 0.8)
                        .frame(width: proxy.size.width * 1.3, height: 360)
                        .offset(x: -proxy.size.width * 0.15, y: proxy.size.height * 0.62)
                    CompassRose()
                        .stroke(Logbook.ink.opacity(0.08), lineWidth: 0.8)
                        .frame(width: 220, height: 220)
                        .offset(x: proxy.size.width - 120, y: -40)
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

// MARK: - Rules, labels

struct InkRule: View {
    var color: Color = Logbook.inkFaint
    var double = false

    var body: some View {
        VStack(spacing: 2) {
            Rectangle().fill(color).frame(height: double ? 1.2 : 0.8)
            if double { Rectangle().fill(color).frame(height: 0.6) }
        }
        .accessibilityHidden(true)
    }
}

/// Small-caps label above a section: "SHIP'S LOG", "SIDE QUESTS".
struct LogLabel: View {
    let text: String
    var color: Color = Logbook.inkSoft

    init(_ text: String, color: Color = Logbook.inkSoft) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text.uppercased())
            .font(Logbook.text(11, .semibold))
            .tracking(1.8)
            .foregroundStyle(color)
            .accessibilityAddTraits(.isHeader)
    }
}

/// A ruled ledger section: label, double rule, content. Replaces rounded cards.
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
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                LogLabel(title)
                Spacer(minLength: 8)
                trailing
            }
            InkRule(color: Logbook.ink.opacity(0.55), double: true)
            content
        }
    }
}

// MARK: - Progress

/// A chart-scale gauge: a hairline with ticks, an inked run up to `fraction`, and an optional pace mark.
struct InkGauge: View {
    var fraction: Double
    var pace: Double?
    var tint: Color = Logbook.ink
    var ticks = 10
    var height: CGFloat = 14

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let f = min(max(fraction, 0), 1)
            ZStack(alignment: .leading) {
                Path { p in
                    p.move(to: CGPoint(x: 0, y: height * 0.7))
                    p.addLine(to: CGPoint(x: w, y: height * 0.7))
                    for i in 0...ticks {
                        let x = w * CGFloat(i) / CGFloat(ticks)
                        let major = i % 5 == 0
                        p.move(to: CGPoint(x: x, y: height * 0.7))
                        p.addLine(to: CGPoint(x: x, y: major ? 0 : height * 0.35))
                    }
                }
                .stroke(Logbook.inkFaint.opacity(1.6), lineWidth: 0.8)
                Rectangle()
                    .fill(tint)
                    .frame(width: max(w * f, f > 0 ? 3 : 0), height: 4)
                    .offset(y: height * 0.7 - height / 2)
                if let pace {
                    let x = w * min(max(pace, 0), 1)
                    Path { p in
                        p.move(to: CGPoint(x: x - 4, y: height + 3))
                        p.addLine(to: CGPoint(x: x + 4, y: height + 3))
                        p.addLine(to: CGPoint(x: x, y: height * 0.7 + 2))
                        p.closeSubpath()
                    }
                    .fill(Logbook.ropeDeep)
                }
            }
        }
        .frame(height: height + 4)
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

/// An inked seal: double ring, a word or two, a slight tilt. For chests, goals and achievements.
struct Stamp: View {
    var top: String
    var main: String
    var bottom: String? = nil
    var color: Color = Logbook.signal
    var size: CGFloat = 96
    var tilt: Double = -9

    var body: some View {
        ZStack {
            Circle().strokeBorder(color, lineWidth: size * 0.035)
            Circle().inset(by: size * 0.085).strokeBorder(color, lineWidth: size * 0.012)
            VStack(spacing: size * 0.02) {
                Text(top.uppercased())
                    .font(.custom("StokePlex-Bold", size: size * 0.1))
                    .tracking(size * 0.015)
                Text(main.uppercased())
                    .font(.custom("StokeFraunces-Display", size: size * 0.24))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                if let bottom {
                    Text(bottom.uppercased())
                        .font(.custom("StokePlex-Bold", size: size * 0.085))
                        .tracking(size * 0.012)
                }
            }
            .padding(.horizontal, size * 0.16)
            .foregroundStyle(color)
        }
        .frame(width: size, height: size)
        // Speckled, slightly uneven ink, like a real rubber stamp.
        .overlay { Image(uiImage: PaperGrain.tile).resizable(resizingMode: .tile).blendMode(.destinationOut) }
        .overlay { Image(uiImage: PaperGrain.tile).resizable(resizingMode: .tile).scaleEffect(1.7).blendMode(.destinationOut) }
        .compositingGroup()
        .opacity(0.9)
        .rotationEffect(.degrees(tilt))
        .accessibilityElement()
        .accessibilityLabel([top, main, bottom].compactMap { $0 }.joined(separator: " "))
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}

// MARK: - Torn paper

/// A rectangle whose top and/or bottom edges are torn, with seeded jitter so it never repeats evenly.
struct TornEdge: Shape {
    var top = false
    var bottom = true
    var depth: CGFloat = 4
    var seed = "slip"

    func path(in rect: CGRect) -> Path {
        var random = HarborRandom(seed: seed)
        func edge(_ y: CGFloat, from x0: CGFloat, to x1: CGFloat, into p: inout Path, sign: CGFloat) {
            var x = x0
            let dir: CGFloat = x1 > x0 ? 1 : -1
            while (x1 - x) * dir > 0 {
                let step = CGFloat(5 + random.unit() * 7)
                x = dir > 0 ? min(x + step, x1) : max(x - step, x1)
                p.addLine(to: CGPoint(x: x, y: y + sign * CGFloat(random.unit()) * depth))
            }
        }
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY + (top ? depth : 0)))
        if top { edge(rect.minY, from: rect.minX, to: rect.maxX, into: &p, sign: 1) } else { p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY)) }
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - (bottom ? depth : 0)))
        if bottom { edge(rect.maxY, from: rect.maxX, to: rect.minX, into: &p, sign: -1) } else { p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY)) }
        p.closeSubpath()
        return p
    }
}

/// A slip of paper laid on top of something: torn edge, grain, a soft drop shadow.
struct PaperSlip: ViewModifier {
    var top = false
    var bottom = true
    var seed = "slip"
    var tint: Color = Logbook.paper

    func body(content: Content) -> some View {
        content
            .background {
                TornEdge(top: top, bottom: bottom, seed: seed)
                    .fill(tint)
                    .overlay {
                        Image(uiImage: PaperGrain.tile).resizable(resizingMode: .tile)
                            .clipShape(TornEdge(top: top, bottom: bottom, seed: seed))
                    }
                    .shadow(color: Logbook.ink.opacity(0.18), radius: 6, x: 0, y: 3)
            }
    }
}

extension View {
    func paperSlip(top: Bool = false, bottom: Bool = true, seed: String = "slip", tint: Color = Logbook.paper) -> some View {
        modifier(PaperSlip(top: top, bottom: bottom, seed: seed, tint: tint))
    }
}

// MARK: - Buttons

struct LogbookButtonStyle: ButtonStyle {
    enum Kind {
        /// The one key action on the screen: signal red.
        case signal
        /// Solid ink.
        case ink
        /// Outlined in ink.
        case outline
        /// Plain underlined text.
        case text
    }
    var kind: Kind

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Logbook.text(16, .semibold))
            .foregroundStyle(foreground)
            .padding(.horizontal, kind == .text ? 0 : 16)
            .background(background(pressed: configuration.isPressed))
            .overlay {
                if kind == .outline {
                    RoundedRectangle(cornerRadius: 4, style: .continuous).strokeBorder(Logbook.ink, lineWidth: 1.4)
                }
            }
            .offset(y: configuration.isPressed && kind != .text ? 1.5 : 0)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }

    private var foreground: Color {
        switch kind {
        case .signal, .ink: Logbook.paper
        case .outline: Logbook.ink
        case .text: Logbook.sea
        }
    }

    @ViewBuilder private func background(pressed: Bool) -> some View {
        switch kind {
        case .signal:
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Logbook.signal.opacity(pressed ? 0.85 : 1))
                .shadow(color: Logbook.ink.opacity(pressed ? 0 : 0.25), radius: 0, x: 0, y: 2)
        case .ink:
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Logbook.ink.opacity(pressed ? 0.85 : 1))
                .shadow(color: Logbook.ink.opacity(pressed ? 0 : 0.25), radius: 0, x: 0, y: 2)
        case .outline:
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(pressed ? Logbook.paperDeep : Color.clear)
        case .text:
            Color.clear
        }
    }
}

// MARK: - Tabular display numerals

/// Fraunces has no tabular figures, so each digit gets a fixed cell. Keeps a live BPM from jittering.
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
