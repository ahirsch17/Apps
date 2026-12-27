import SwiftUI

/// Colors shared by the watch and the phone. One color per athlete, so a glance says who's working.
enum RaceStyle {
    static let first = Color(red: 1.0, green: 0.87, blue: 0.10)
    static let second = Color(red: 0.36, green: 0.88, blue: 0.93)
    static let run = Color(white: 0.62)

    static func color(for who: Int?) -> Color {
        switch who {
        case 0: return first
        case 1: return second
        default: return run
        }
    }
}
