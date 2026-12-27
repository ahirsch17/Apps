import SwiftUI

/// Colors and symbols shared by the watch and the phone. One color per athlete, so a glance says who's working.
enum RaceStyle {
    static let alex = Color(red: 1.0, green: 0.87, blue: 0.10)
    static let ty = Color(red: 0.36, green: 0.88, blue: 0.93)
    static let run = Color(white: 0.62)

    static func color(for athlete: String?) -> Color {
        switch athlete {
        case "Alex": return alex
        case "Ty": return ty
        default: return run
        }
    }

    static func symbol(for station: Station) -> String {
        switch station.shortName {
        case "Ski": return "figure.skiing.crosscountry"
        case "Push": return "arrow.right.to.line"
        case "Pull": return "arrow.left.to.line"
        case "BBJ": return "figure.jumprope"
        case "Row": return "figure.rower"
        case "Farmers": return "dumbbell.fill"
        case "Lunges": return "figure.strengthtraining.functional"
        case "Wall Balls": return "basketball.fill"
        default: return "figure.run"
        }
    }
}
