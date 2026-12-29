import CoreText
import SwiftUI
import UIKit

enum Theme {
    static let room = Color(red: 0.23, green: 0.08, blue: 0.12)
    static let panel = Color(red: 0.35, green: 0.14, blue: 0.19)
    static let paper = Color(red: 0.96, green: 0.94, blue: 0.89)
    static let ink = Color(red: 0.14, green: 0.08, blue: 0.09)
    static let gold = Color(red: 0.89, green: 0.69, blue: 0.35)
    static let open = Color(red: 0.12, green: 0.42, blue: 0.29)
    static let closed = Color(red: 0.55, green: 0.18, blue: 0.22)
    static let dim = Color(red: 0.78, green: 0.68, blue: 0.64)

    static func title(_ size: CGFloat) -> Font {
        face("LibreBaskerville-Regular", size: size, weight: 700, style: size >= 32 ? .largeTitle : .title2)
    }

    static func body(_ size: CGFloat = 17) -> Font {
        face("SourceSans3-Roman", size: size, weight: 400, style: textStyle(for: size))
    }

    static func strong(_ size: CGFloat = 17) -> Font {
        face("SourceSans3-Roman", size: size, weight: 650, style: textStyle(for: size))
    }

    static func note(_ size: CGFloat = 15) -> Font {
        face("SourceSans3-Roman", size: size, weight: 400, style: textStyle(for: size))
    }

    static func loadFonts() { registerFonts }

    private static let registerFonts: Void = {
        for name in ["LibreBaskerville", "SourceSans3"] {
            guard let url = Bundle.main.url(forResource: name, withExtension: "ttf") else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }()

    private static func face(_ postScript: String, size: CGFloat, weight: CGFloat, style: Font.TextStyle) -> Font {
        registerFonts
        let base = UIFont(name: postScript, size: size) ?? .systemFont(ofSize: size)
        let varied = UIFont(
            descriptor: base.fontDescriptor.addingAttributes([
                UIFontDescriptor.AttributeName(rawValue: kCTFontVariationAttribute as String): [
                    axis("wght"): weight
                ]
            ]),
            size: size
        )
        let scaled = UIFontMetrics(forTextStyle: uiStyle(style)).scaledFont(for: varied, maximumPointSize: size * 1.35)
        return Font(scaled)
    }

    private static func axis(_ tag: String) -> Int {
        tag.utf8.reduce(0) { ($0 << 8) + Int($1) }
    }

    private static func textStyle(for size: CGFloat) -> Font.TextStyle {
        switch size {
        case 28...: .title
        case 20..<28: .title3
        case 17..<20: .body
        case 15..<17: .subheadline
        default: .footnote
        }
    }

    private static func uiStyle(_ style: Font.TextStyle) -> UIFont.TextStyle {
        switch style {
        case .largeTitle: .largeTitle
        case .title: .title1
        case .title2: .title2
        case .title3: .title3
        default: .body
        }
    }
}

struct Chamber: View {
    var body: some View {
        ZStack {
            Theme.room
            RadialGradient(
                colors: [Theme.gold.opacity(0.12), .clear],
                center: .top,
                startRadius: 10,
                endRadius: 420
            )
            VStack {
                Spacer()
                Ellipse()
                    .fill(Color.black.opacity(0.18))
                    .frame(height: 180)
                    .offset(y: 70)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

struct CouncilButton: ButtonStyle {
    var fill = Theme.gold
    var text = Theme.ink
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.strong(18))
            .foregroundStyle(enabled ? text : Theme.dim)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(RoundedRectangle(cornerRadius: 14).fill(enabled ? fill : Theme.panel))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

struct QuietLink: View {
    let title: String
    let action: () -> Void
    init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }
    var body: some View {
        Button(title, action: action)
            .font(Theme.body(17))
            .foregroundStyle(Theme.paper)
            .frame(minHeight: 44)
    }
}
