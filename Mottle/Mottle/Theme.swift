import SwiftUI

enum Theme {
    static let yard = Color(red: 0.95, green: 0.91, blue: 0.80)
    static let card = Color(red: 0.99, green: 0.97, blue: 0.92)
    static let slot = Color(red: 0.90, green: 0.84, blue: 0.70)
    static let ink = Color(red: 0.28, green: 0.20, blue: 0.15)
    static let mute = Color(red: 0.50, green: 0.41, blue: 0.32)
    static let line = Color(red: 0.70, green: 0.60, blue: 0.46)
    static let accent = Color(red: 0.76, green: 0.31, blue: 0.27)
    static let patch = Color(red: 0.86, green: 0.82, blue: 0.66)

    /// Dark ink, kept for animal outlines and marks.
    static let night = ink
    static let cloth = slot
    static let paper = card
    static let dim = mute
    static let lamp = accent

    static func paint(_ color: Character) -> Color {
        switch color {
        case "a": return Color(red: 0.95, green: 0.74, blue: 0.28)
        case "b": return Color(red: 0.86, green: 0.38, blue: 0.32)
        case "c": return Color(red: 0.28, green: 0.62, blue: 0.58)
        case "d": return Color(red: 0.40, green: 0.46, blue: 0.74)
        default: return slot
        }
    }

    static func name(_ color: Character) -> String {
        switch color {
        case "a": return "Gold"
        case "b": return "Clay"
        case "c": return "Tide"
        case "d": return "Ink"
        default: return "Thread"
        }
    }
}

struct YardBackdrop: View {
    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Theme.yard))
            var seed: UInt64 = 0xC0FFEE
            func next() -> CGFloat {
                seed = seed &* 6364136223846793005 &+ 1
                return CGFloat(seed % 10_000) / 10_000
            }
            for _ in 0..<220 {
                let x = next() * size.width
                let y = next() * size.height
                let w = 2 + next() * 5
                let h = 2 + next() * 4
                let tone = next() > 0.5 ? Theme.patch.opacity(0.7) : Theme.line.opacity(0.18)
                context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: w, height: h)), with: .color(tone))
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}
