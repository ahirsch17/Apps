import SwiftUI

enum Theme {
    static let night = Color(red: 0.10, green: 0.09, blue: 0.08)
    static let cloth = Color(red: 0.18, green: 0.16, blue: 0.14)
    static let paper = Color(red: 0.96, green: 0.93, blue: 0.86)
    static let dim = Color(red: 0.72, green: 0.66, blue: 0.58)
    static let lamp = Color(red: 0.93, green: 0.74, blue: 0.38)

    static func paint(_ color: Character) -> Color {
        switch color {
        case "a": return Color(red: 0.93, green: 0.78, blue: 0.42)
        case "b": return Color(red: 0.78, green: 0.36, blue: 0.32)
        case "c": return Color(red: 0.36, green: 0.62, blue: 0.58)
        case "d": return Color(red: 0.42, green: 0.48, blue: 0.72)
        default: return cloth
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
