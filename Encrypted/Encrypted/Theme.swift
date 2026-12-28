import CoreText
import SwiftUI

/// Undercover agents in terrible disguises: a deep blue room, bright cards, and people hiding in plain sight.
enum Theme {
    static let night = Color(hex: 0x10253E)
    static let desk = Color(hex: 0x1E3B5C)
    static let line = Color(hex: 0x3D5B7C)
    static let lamp = Color(hex: 0xFFC53D)
    static let paper = Color(hex: 0xFBF5E9)
    static let ink = Color(hex: 0x0F1C2E)
    static let dim = Color(hex: 0xB4C6D9)
    static let green = Color(hex: 0x0B8A47)
    static let purple = Color(hex: 0x7A35B8)
    static let civilian = Color(hex: 0xC3CAD6)
    static let mole = Color(hex: 0x05070A)

    static let bold = "BarlowCondensed-Bold"
    static let semibold = "BarlowCondensed-SemiBold"

    // Barlow Condensed is narrow, so it runs a little larger for the same reading size.
    static func type(_ size: CGFloat) -> Font { .custom(bold, size: size * 1.15, relativeTo: .body) }
    static func fixed(_ size: CGFloat) -> Font { .custom(bold, fixedSize: size) }

    static func loadFonts() {
        for name in [bold, semibold] {
            guard let url = Bundle.main.url(forResource: name, withExtension: "ttf") else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}

extension TeamColor {
    var color: Color { self == .green ? Theme.green : Theme.purple }
}

extension CardType {
    var color: Color {
        switch self {
        case .green: return Theme.green
        case .purple: return Theme.purple
        case .neutral: return Theme.civilian
        case .mole: return Theme.mole
        }
    }

    /// A word as well as a color, for anyone who can't tell green from purple.
    var label: String? {
        switch self {
        case .green: return "Green"
        case .purple: return "Purple"
        case .neutral: return nil
        case .mole: return "Mole"
        }
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}

/// A word on a card. The size comes from the card's width and never from the word, so a whole board matches.
struct CardWord: View {
    let word: String
    var inset: CGFloat = 5

    var body: some View {
        GeometryReader { space in
            Text(word.uppercased())
                .font(Theme.fixed(max(1, min((space.size.width - inset) / WordBank.widest, space.size.height * 0.72))))
                .lineLimit(1)
                .minimumScaleFactor(0.5) // Only for a saved game with a word that has since been removed.
                .frame(width: space.size.width, height: space.size.height)
        }
    }
}

struct LampButton: ButtonStyle {
    var face = Theme.lamp
    var text = Theme.ink
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let down = configuration.isPressed
        configuration.label
            .font(Theme.type(20))
            .foregroundStyle(isEnabled ? text : Theme.dim)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 58)
            .contentShape(Rectangle())
            .background(RoundedRectangle(cornerRadius: 6).fill(isEnabled ? face : Theme.desk))
            .scaleEffect(down ? 0.97 : 1)
            .animation(.snappy(duration: 0.15), value: down)
            .sensoryFeedback(.impact(weight: .medium), trigger: down) { _, new in new }
    }

    static let paper = LampButton(face: Theme.paper)
    static let dark = LampButton(face: Theme.desk, text: Theme.paper)
}

/// The name on the game's own nine cards, three of them already turned over.
struct Wordmark: View {
    private let agents = [1: "green1", 5: "purple0", 6: "green0"]

    var body: some View {
        let letters = Array("ENCRYPTED")
        Grid(horizontalSpacing: 6, verticalSpacing: 6) {
            ForEach(0..<3, id: \.self) { row in
                GridRow {
                    ForEach(0..<3, id: \.self) { column in
                        let index = row * 3 + column
                        Color.clear
                            .aspectRatio(1, contentMode: .fit)
                            .overlay {
                                if let agent = agents[index] { Image(agent).resizable().scaledToFill() } else { Theme.paper }
                            }
                            .overlay {
                                GeometryReader { space in
                                    Text(String(letters[index]))
                                        .font(Theme.fixed(space.size.width * (agents[index] == nil ? 0.86 : 0.36)))
                                        .foregroundStyle(agents[index] == nil ? Theme.ink : .white)
                                        .padding(.leading, agents[index] == nil ? 0 : space.size.width * 0.07)
                                        .frame(width: space.size.width, height: space.size.height, alignment: agents[index] == nil ? .center : .bottomLeading)
                                }
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 5))
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Encrypted")
        .accessibilityAddTraits(.isHeader)
    }
}
