import Foundation

enum OnboardingCalibrator {
    private static let minimumTarget = 40
    private static let maximumInitialTarget = 240

    /// Where someone starts when Health has nothing to go on.
    static func startingTarget(age: Int, activityLevel: ActivityLevel) -> Int {
        clamp(activityLevel.suggestedWeeklyTarget + ageAdjustment(age: age))
    }

    static func suggestedWeeklyTarget(
        age: Int,
        activityLevel: ActivityLevel,
        healthDailyAverages: [Double],
        healthDataReliable: Bool
    ) -> Int {
        let questionnaireBase = activityLevel.suggestedWeeklyTarget + ageAdjustment(age: age)

        guard healthDataReliable else {
            return clamp(questionnaireBase)
        }

        let nonZeroDays = healthDailyAverages.filter { $0 > 0.5 }
        guard nonZeroDays.count >= HealthDataAssessment.minimumReliableDays else {
            return clamp(questionnaireBase)
        }

        // Every day counts here, rest days too: averaging only active days turned three workouts a week into seven.
        let realWeek = healthDailyAverages.reduce(0, +) / Double(healthDailyAverages.count) * 7
        // What someone does says more than what they picked from a list. Slightly under it, so week one is winnable.
        let blended = Int((Double(questionnaireBase) * 0.3 + realWeek * 0.9 * 0.7).rounded())
        return clamp(max(blended, min(questionnaireBase, WeekProgression.healthyMinimum)))
    }

    static func clamp(_ value: Int) -> Int {
        min(max(value, minimumTarget), maximumInitialTarget)
    }

    private static func ageAdjustment(age: Int) -> Int {
        switch age {
        case ..<30: return 4
        case 30..<45: return 0
        case 45..<60: return -4
        case 60..<70: return -7
        default: return -10
        }
    }
}
