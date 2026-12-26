import SwiftUI
import UIKit

/// Older token names for the harbor screens, now pointing at the logbook palette and type.
/// New code should use `Logbook` directly.
enum HarborTheme {
    static let seaDeep = Logbook.ink
    static let seaMid = Logbook.paperDeep
    static let seaLight = Logbook.sea
    static let glass = Logbook.ink.opacity(0.04)
    static let glassStroke = Logbook.inkFaint
    static let ember = Logbook.sea
    static let emberSoft = Logbook.ropeDeep
    static let win = Logbook.seafoam
    static let warn = Logbook.ropeDeep
    static let danger = Logbook.signal
    static let textPrimary = Logbook.ink
    static let textSecondary = Logbook.inkSoft

    static let background = LinearGradient(colors: [Logbook.paper, Logbook.paper], startPoint: .top, endPoint: .bottom)

    static func font(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        Logbook.text(size, weight)
    }

    static func number(_ size: CGFloat, _ weight: Font.Weight = .bold) -> Font {
        Logbook.figures(size, weight)
    }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

/// A ruled block on the page: a hairline above, no box.
struct GlassCard<Content: View>: View {
    var padding: CGFloat = 18
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            InkRule(color: Logbook.ink.opacity(0.35))
            content
                .padding(.vertical, padding * 0.75)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct HarborProgressBar: View {
    var fraction: Double
    var tint: Color = Logbook.ink
    var height: CGFloat = 6

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Rectangle().fill(Logbook.inkFaint).frame(height: 1).frame(maxHeight: .infinity)
                Rectangle()
                    .fill(tint)
                    .frame(width: max(height, proxy.size.width * min(max(fraction, 0), 1)))
                    .opacity(fraction > 0 ? 1 : 0)
            }
        }
        .frame(height: height)
        .animation(.easeOut(duration: 0.5), value: fraction)
        .accessibilityElement()
        .accessibilityValue("\(Int((min(max(fraction, 0), 1) * 100).rounded())) percent")
    }
}
