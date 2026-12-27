import SwiftUI

/// A spy's desk at night: lamp light, typed paper, two colors of ink.
enum Theme {
    static let night = Color(hex: 0x0B1520)
    static let desk = Color(hex: 0x16232F)
    static let line = Color(hex: 0x33475A)
    static let lamp = Color(hex: 0xF2B544)
    static let lampEdge = Color(hex: 0xA8721A)
    static let paper = Color(hex: 0xF4EBD6)
    static let paperEdge = Color(hex: 0xCDBE9C)
    static let ink = Color(hex: 0x231D16)
    static let dim = Color(hex: 0xA9B7C2)
    static let red = Color(hex: 0xC23B2A)
    static let blue = Color(hex: 0x1F6E9C)
    static let bystander = Color(hex: 0xB9A783)
    static let assassin = Color(hex: 0x14110E)

    static func type(_ size: CGFloat) -> Font { .custom("AmericanTypewriter-Bold", size: size, relativeTo: .body) }
    static func card(_ size: CGFloat) -> Font { .custom("AmericanTypewriter-CondensedBold", fixedSize: size) }
}

extension TeamColor {
    var color: Color { self == .red ? Theme.red : Theme.blue }
}

extension CardType {
    var color: Color {
        switch self {
        case .red: return Theme.red
        case .blue: return Theme.blue
        case .neutral: return Theme.bystander
        case .assassin: return Theme.assassin
        }
    }

    /// A shape as well as a color, for anyone who can't tell red from blue.
    var symbol: String? {
        switch self {
        case .red: return "triangle.fill"
        case .blue: return "circle.fill"
        case .neutral: return nil
        case .assassin: return "xmark"
        }
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}

struct LampButton: ButtonStyle {
    var face = Theme.lamp
    var edge = Theme.lampEdge
    var text = Theme.ink
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let down = configuration.isPressed
        configuration.label
            .font(Theme.type(20))
            .foregroundStyle(isEnabled ? text : Theme.dim)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(RoundedRectangle(cornerRadius: 8).fill(isEnabled ? face : Theme.line))
            .offset(y: down ? 4 : 0)
            .background(RoundedRectangle(cornerRadius: 8).fill(isEnabled ? edge : Theme.desk).offset(y: 4))
            .padding(.bottom, 4)
            .sensoryFeedback(.impact(weight: .medium), trigger: down) { _, new in new }
    }

    static let paper = LampButton(face: Theme.paper, edge: Theme.paperEdge)
    static let dark = LampButton(face: Theme.desk, edge: Color(hex: 0x070E15), text: Theme.paper)
}

/// Ink-stamped lettering, slightly crooked.
struct Stamp: View {
    let text: String
    var color = Theme.red
    var size: CGFloat = 34

    var body: some View {
        Text(text)
            .font(.custom("AmericanTypewriter-CondensedBold", fixedSize: size))
            .tracking(size * 0.06)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .foregroundStyle(color)
            .padding(.horizontal, size * 0.4)
            .padding(.vertical, size * 0.14)
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(color, lineWidth: max(2, size * 0.09)))
            .rotationEffect(.degrees(-4))
    }
}
