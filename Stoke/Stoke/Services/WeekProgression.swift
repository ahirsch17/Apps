import Foundation

/// What happens when Health goes silent for whole weeks (a Watch that stopped recording or syncing, a break from
/// wearing it). Stoke can't tell that from a quiet week, so it never punishes it: the week is paused, not missed.
enum LapsePolicy {
    /// This many silent weeks in a row before the goal is eased.
    static let silentWeeksBeforeEasing = 2
    /// The goal is eased once per lapse, to this share of what it was. Normal progression then climbs back at
    /// a few percent per goal week, so it recovers in a few weeks.
    static let easeFactor = 0.85

    static func easedTarget(current: Int) -> Int {
        max(Int((Double(current) * easeFactor).rounded()), WeekProgression.minimumTarget)
    }
}

enum WeekProgression {
    static let minimumTarget = 30
    static var maximumTarget: Int { hardCap }
    private static let hardCap = 320
    /// After two missed weeks in a row the goal steps down so it stays winnable.
    private static let missEaseFactor = 0.92

    /// Nil keeps the current goal (first miss, or already at the floor).
    static func targetAfterMiss(current: Int, previousWeekMet: Bool?) -> Int? {
        guard previousWeekMet == false, current > minimumTarget else { return nil }
        let eased = Int((Double(current) * missEaseFactor).rounded())
        return max(eased, minimumTarget)
    }

    private static let plateauThreshold = 150
    private static let barelyThreshold = 1.05
    private static let solidThreshold = 1.25
    private static let easyWeeksThreshold = 1.30

    /// Next week's goal after a met week.
    ///
    /// A blowout week is a reward (camp resources, challenges), never a new expectation. The bar only
    /// creeps up a few percent so a good week never becomes a punishment the week after.
    static func nextTarget(
        current: Int,
        earned: Double,
        periodTarget: Int,
        dayCount: Int,
        weekNumber: Int,
        previousWeekEarned: Double?,
        previousWeekTarget: Int?,
        previousWeekMet: Bool?
    ) -> (target: Int, wasRecalibrated: Bool) {
        guard earned >= Double(periodTarget) else {
            return (current, false)
        }

        let ratio = earned / Double(periodTarget)

        // Two easy weeks in a row: a slightly bigger step, still a small percent — not a jump to what they earned.
        if let prevEarned = previousWeekEarned,
           let prevTarget = previousWeekTarget,
           let prevMet = previousWeekMet,
           prevMet,
           ratio >= easyWeeksThreshold,
           prevEarned >= Double(prevTarget) * easyWeeksThreshold
        {
            let step = current >= plateauThreshold ? 1.04 : 1.05
            return (min(Int((Double(current) * step).rounded()), hardCap), false)
        }

        // Week 1 starting bar was clearly too low: nudge once, still far below what they actually did.
        if weekNumber == 1, ratio >= 1.55 {
            let nudged = min(current + max(12, Int((Double(current) * 0.12).rounded())), hardCap)
            return (max(current, nudged), true)
        }

        let increment: Double
        if current >= plateauThreshold {
            increment = ratio < barelyThreshold ? 1.015 : 1.025
        } else if ratio < barelyThreshold {
            increment = 1.03
        } else if ratio < solidThreshold {
            increment = 1.04
        } else {
            // Blowout week: still only a small bump. The reward is the camp haul, not a higher bar.
            increment = 1.04
        }

        let next = Int((Double(current) * increment).rounded())
        return (min(max(next, current), hardCap), false)
    }
}
