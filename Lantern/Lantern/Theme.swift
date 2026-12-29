import CoreText
import SwiftUI
import UIKit

enum Theme {
    static let night = Color(red: 0.08, green: 0.09, blue: 0.16)
    static let panel = Color(red: 0.14, green: 0.16, blue: 0.26)
    static let paper = Color(red: 0.97, green: 0.95, blue: 0.89)
    static let ink = Color(red: 0.10, green: 0.11, blue: 0.16)
    static let lamp = Color(red: 0.94, green: 0.71, blue: 0.16)
    static let hunter = Color(red: 0.56, green: 0.18, blue: 0.23)
    static let village = Color(red: 0.18, green: 0.44, blue: 0.56)
    static let dim = Color(red: 0.70, green: 0.73, blue: 0.80)

    static func title(_ size: CGFloat) -> Font {
        face("Fraunces-9ptBlack", size: size, weight: 620, optical: 72, style: size >= 32 ? .largeTitle : .title2)
    }

    static func body(_ size: CGFloat = 17) -> Font {
        registerFonts
        return .custom("AtkinsonHyperlegible-Regular", size: size, relativeTo: textStyle(for: size))
    }

    static func strong(_ size: CGFloat = 17) -> Font {
        registerFonts
        return .custom("AtkinsonHyperlegible-Bold", size: size, relativeTo: textStyle(for: size))
    }

    static func note(_ size: CGFloat = 15) -> Font {
        registerFonts
        return .custom("AtkinsonHyperlegible-Regular", size: size, relativeTo: textStyle(for: size))
    }

    static func loadFonts() { registerFonts }

    private static let registerFonts: Void = {
        for name in ["Fraunces", "AtkinsonHyperlegible-Regular", "AtkinsonHyperlegible-Bold"] {
            guard let url = Bundle.main.url(forResource: name, withExtension: "ttf") else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }()

    private static func face(_ postScript: String, size: CGFloat, weight: CGFloat, optical: CGFloat, style: Font.TextStyle) -> Font {
        registerFonts
        let base = UIFont(name: postScript, size: size) ?? UIFont(name: "Fraunces", size: size) ?? .systemFont(ofSize: size, weight: .semibold)
        let varied = UIFont(
            descriptor: base.fontDescriptor.addingAttributes([
                UIFontDescriptor.AttributeName(rawValue: kCTFontVariationAttribute as String): [
                    axis("wght"): weight,
                    axis("opsz"): optical,
                    axis("SOFT"): 20,
                    axis("WONK"): 0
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

struct NightSky: View {
    var body: some View {
        ZStack {
            Theme.night
            RadialGradient(
                colors: [Theme.lamp.opacity(0.16), .clear],
                center: .center,
                startRadius: 20,
                endRadius: 340
            )
            Canvas { context, size in
                let stars: [(CGFloat, CGFloat, CGFloat)] = [
                    (0.10, 0.08, 2.2), (0.24, 0.14, 1.6), (0.78, 0.09, 2.0),
                    (0.88, 0.20, 1.5), (0.16, 0.28, 1.4), (0.62, 0.18, 1.6),
                    (0.40, 0.07, 1.4), (0.92, 0.32, 1.5), (0.08, 0.46, 1.3)
                ]
                for star in stars {
                    let rect = CGRect(
                        x: star.0 * size.width,
                        y: star.1 * size.height,
                        width: star.2,
                        height: star.2
                    )
                    context.fill(Path(ellipseIn: rect), with: .color(Theme.paper.opacity(0.7)))
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

struct LampButton: ButtonStyle {
    var fill = Theme.lamp
    var text = Theme.ink

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.strong(18))
            .foregroundStyle(text)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(RoundedRectangle(cornerRadius: 16).fill(fill))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}
