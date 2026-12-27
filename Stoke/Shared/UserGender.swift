import Foundation

enum UserGender: String, Codable, CaseIterable, Identifiable {
    case woman
    case man

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .woman: return "Woman"
        case .man: return "Man"
        }
    }
}

enum ActivityLevel: String, Codable, CaseIterable, Identifiable {
    case veryLow
    case sedentary
    case light
    case moderate
    /// Trains hard most days. Without this, a very fit person with an empty Health app starts far too low.
    case athletic

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .veryLow: return "Just getting started"
        case .sedentary: return "Coming back after a break"
        case .light: return "Mostly lift"
        case .moderate: return "Lift and some cardio"
        case .athletic: return "Cardio most days"
        }
    }

    /// One line under the title so real mixed routines feel covered.
    var detail: String {
        switch self {
        case .veryLow: return "Barely moving lately. That's fine, we start light."
        case .sedentary: return "Used to train, got rusty, ready to rebuild."
        case .light: return "Weights a few times a week, little or no running."
        case .moderate: return "Some lifts, some runs or machines when you can."
        case .athletic: return "Running, classes, or hard sessions most weeks."
        }
    }

    /// Points in a normal week at this level: easy effort is 1 a minute, tempo 2, hard 3, and a lift counts up to 45.
    /// Two or three workouts, so one good session gets you partway there and never finishes the week.
    var suggestedWeeklyTarget: Int {
        switch self {
        case .veryLow: return 50
        case .sedentary: return 80
        case .light: return 130
        case .moderate: return 160
        case .athletic: return 200
        }
    }
}
