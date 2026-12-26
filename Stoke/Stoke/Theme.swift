import SwiftUI
import UIKit

/// Legacy theme tokens, now mapped onto the Logbook palette and type.
enum StokeTheme {
    // MARK: Surfaces (shore light → deep water, not parchment document)
    static let cream = Logbook.paper
    static let parchment = Logbook.paperDeep
    static let skyWash = Color(red: 0.55, green: 0.74, blue: 0.86)
    static let lakeDeep = Color(red: 0.08, green: 0.28, blue: 0.38)
    static let lakeMid = Color(red: 0.14, green: 0.48, blue: 0.58)
    static let lakeLight = Color(red: 0.42, green: 0.72, blue: 0.78)
    static let shoreSand = Color(red: 0.82, green: 0.74, blue: 0.58)

    // MARK: Brand
    static let terracotta = Logbook.signal
    static let terracottaDeep = Logbook.ropeDeep
    static let sage = Logbook.seafoam
    static let sageDeep = Logbook.seafoam
    static let ink = Logbook.ink
    static let inkMuted = Logbook.inkSoft

    // MARK: Rings / progress
    static let paceTrack = Logbook.inkFaint
    static let progressFill = lakeMid
    static let paceFill = lakeLight.opacity(0.9)

    /// Filled buttons with white text.
    static let buttonFill = Logbook.ink

    static let emberTop = Logbook.sea
    static let emberBottom = Logbook.ink

    // MARK: Economy HUD
    static let hudFill = Color(red: 0.06, green: 0.16, blue: 0.22).opacity(0.82)
    static let hudStroke = Color(red: 0.55, green: 0.85, blue: 0.90).opacity(0.4)
    static let wood = Color(red: 0.55, green: 0.42, blue: 0.28)
    static let stone = Color(red: 0.58, green: 0.62, blue: 0.66)
    static let permit = Color(red: 0.35, green: 0.78, blue: 0.82)

    /// Player-facing resource names (internals stay wood/stone/permits).
    static let timberName = "Driftwood"
    static let oreName = "Stone"
    static let sparkName = "Flow"

    // MARK: Spacing
    static let spaceXS: CGFloat = 6
    static let spaceS: CGFloat = 10
    static let spaceM: CGFloat = 14
    static let spaceL: CGFloat = 20
    static let radiusCard: CGFloat = 4
    static let radiusChip: CGFloat = 4
    static let tapMin: CGFloat = 44

    // MARK: Type
    static func display(_ size: CGFloat) -> Font { Logbook.heading(size) }
    static func uiBold(_ size: CGFloat) -> Font { Logbook.text(size, .semibold) }
    static func ui(_ size: CGFloat) -> Font { Logbook.text(size, .medium) }
    static func numeral(_ size: CGFloat) -> Font { Logbook.figures(size, .bold) }
}

/// Compact resource / points chip for camp HUD overlays — ink glass, never a white card.
struct StokeHUDChip: View {
    var glyph: StokeGlyphKind? = nil
    var symbol: String? = nil
    let value: String
    var tint: Color = .white

    var body: some View {
        HStack(spacing: 5) {
            if let glyph {
                StokeGlyph(kind: glyph, size: 14, color: tint)
            } else if let symbol {
                Image(systemName: symbol)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(tint)
            }
            Text(value)
                .font(StokeTheme.numeral(14))
                .monospacedDigit()
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 7)
        .frame(minHeight: 32)
        .background(Capsule().fill(StokeTheme.hudFill))
        .overlay(Capsule().stroke(StokeTheme.hudStroke, lineWidth: 1))
    }
}

/// Round camp tool — seal + custom glyph, no white card plate.
struct StokeCampTool: View {
    var glyph: StokeGlyphKind
    let title: String
    var accent: Color
    var badge: String? = nil
    var shape: ShapeKind = .round
    let action: () -> Void

    enum ShapeKind { case round, shield, block }

    private var fill: LinearGradient {
        LinearGradient(colors: [accent, accent.opacity(0.72)], startPoint: .top, endPoint: .bottom)
    }

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .topTrailing) {
                VStack(spacing: 4) {
                    ZStack {
                        sealBackground
                            .frame(width: 42, height: 42)
                            .shadow(color: Color.black.opacity(0.35), radius: 4, y: 2)
                        StokeGlyph(kind: glyph, size: 20, color: .white)
                    }
                    Text(title)
                        .font(StokeTheme.uiBold(10))
                        .foregroundStyle(.white)
                        .shadow(color: Color.black.opacity(0.55), radius: 2, y: 1)
                }
                if let badge {
                    Text(badge)
                        .font(StokeTheme.uiBold(9))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(Capsule().fill(Color.red.opacity(0.92)))
                        .offset(x: 4, y: -2)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }

    @ViewBuilder
    private var sealBackground: some View {
        switch shape {
        case .round:
            Circle().fill(fill)
                .overlay(Circle().stroke(Color.white.opacity(0.22), lineWidth: 1))
        case .shield:
            RoundedRectangle(cornerRadius: 10, style: .continuous).fill(fill)
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Color.white.opacity(0.22), lineWidth: 1))
        case .block:
            RoundedRectangle(cornerRadius: 6, style: .continuous).fill(fill)
                .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(Color.white.opacity(0.22), lineWidth: 1))
        }
    }
}

/// Compact circular week progress for camp HUD (satisfying ring, not a flat bar).
struct StokeWeekRing: View {
    let fraction: Double
    let weekNumber: Int
    var size: CGFloat = 40

    var body: some View {
        let t = min(max(fraction, 0), 1)
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.18), lineWidth: 4)
            Circle()
                .trim(from: 0, to: t)
                .stroke(
                    AngularGradient(
                        colors: [StokeTheme.emberTop, StokeTheme.emberBottom],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 4, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
            Text("\(weekNumber)")
                .font(StokeTheme.numeral(13))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .accessibilityLabel("Week \(weekNumber), \(Int(t * 100)) percent")
    }
}

/// Primary game CTA — filled terracotta, consistent across Home / Camp / sheets.
struct StokePrimaryButton: View {
    let title: String
    var enabled: Bool = true
    var fill: Color = StokeTheme.buttonFill
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(StokeTheme.uiBold(17))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(minHeight: StokeTheme.tapMin)
                .background(
                    RoundedRectangle(cornerRadius: StokeTheme.radiusChip, style: .continuous)
                        .fill(enabled ? fill : Color.gray.opacity(0.45))
                )
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
    }
}

struct StokeCard: ViewModifier {
    var padding: CGFloat = 18

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .stokeSurface()
    }
}

struct StokeSurface: ViewModifier {
    var cornerRadius: CGFloat = StokeTheme.radiusCard

    func body(content: Content) -> some View {
        content
            .background(Logbook.paper.opacity(0.7), in: Rectangle())
            .overlay(alignment: .top) { InkRule(color: Logbook.ink.opacity(0.55), double: true) }
            .overlay(alignment: .bottom) { InkRule() }
    }
}

extension View {
    func stokeCard(padding: CGFloat = 18) -> some View {
        modifier(StokeCard(padding: padding))
    }

    func stokeSurface(cornerRadius: CGFloat = StokeTheme.radiusCard) -> some View {
        modifier(StokeSurface(cornerRadius: cornerRadius))
    }
}
