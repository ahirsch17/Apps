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

    /// 75 minutes of vigorous effort, the least health guidelines ask of an adult in a week. Stoke's Easy zone is where
    /// vigorous starts and pays a point a minute. Misses never ease a goal below this unless it started lower.
    static let healthyMinimum = 75
    /// The goal sits just under what someone really does: high enough to mean something, low enough that an ordinary
    /// week makes it. Going further is what the stretch goal and its chests are for.
    private static let typicalShare = 0.9
    /// Full weeks needed before there's a "typical" to go by, and how many are looked at.
    private static let weeksToJudge = 2
    static let weeksRemembered = 4
    /// The most one week can take off the goal.
    private static let biggestEase = 0.85

    /// The goal that fits the last few full weeks. The middle week, so neither one huge week nor one sick week moves it.
    static func typicalTarget(recentWeeks: [Double]) -> Int? {
        let weeks = recentWeeks.suffix(weeksRemembered)
        guard weeks.count >= weeksToJudge, let middle = HeartRateScoring.median(Array(weeks)) else { return nil }
        return Int((middle * typicalShare).rounded(.down))
    }

    /// Nil keeps the current goal: it already fits, there's too little to go by, or it's at the floor.
    static func targetAfterMiss(current: Int, previousWeekMet: Bool?, recentWeeks: [Double] = [], floor: Int = minimumTarget) -> Int? {
        var eased = current
        // With only two weeks, the one bad week would be half the picture.
        if recentWeeks.count > weeksToJudge, let typical = typicalTarget(recentWeeks: recentWeeks) {
            eased = min(eased, max(typical, Int((Double(current) * biggestEase).rounded())))
        }
        if previousWeekMet == false { eased = min(eased, Int((Double(current) * missEaseFactor).rounded())) }
        eased = max(eased, floor, minimumTarget)
        return eased < current ? eased : nil
    }

    private static let plateauThreshold = 150
    private static let barelyThreshold = 1.05
    private static let solidThreshold = 1.25
    private static let easyWeeksThreshold = 1.30
    private static let catchUpStep = 1.15

    /// Next week's goal after a met week.
    ///
    /// A blowout week is a reward (camp resources, challenges), never a new expectation. The bar only
    /// creeps up a few percent so a good week never becomes a punishment the week after. It also stops at what the
    /// last few weeks support: climbing forever meant steady people were bound to miss.
    static func nextTarget(
        current: Int,
        earned: Double,
        periodTarget: Int,
        dayCount: Int,
        weekNumber: Int,
        previousWeekEarned: Double?,
        previousWeekTarget: Int?,
        previousWeekMet: Bool?,
        recentWeeks: [Double] = []
    ) -> (target: Int, wasRecalibrated: Bool) {
        let step = nextStep(current: current, earned: earned, periodTarget: periodTarget, weekNumber: weekNumber,
                            previousWeekEarned: previousWeekEarned, previousWeekTarget: previousWeekTarget, previousWeekMet: previousWeekMet)
        guard let typical = typicalTarget(recentWeeks: recentWeeks) else { return step }
        return (min(step.target, max(current, typical)), step.wasRecalibrated)
    }

    private static func nextStep(
        current: Int,
        earned: Double,
        periodTarget: Int,
        weekNumber: Int,
        previousWeekEarned: Double?,
        previousWeekTarget: Int?,
        previousWeekMet: Bool?
    ) -> (target: Int, wasRecalibrated: Bool) {
        guard earned >= Double(periodTarget) else {
            return (current, false)
        }

        let ratio = earned / Double(periodTarget)

        // Two easy weeks in a row: the goal is too low, not the week unusual. Catch up over a few weeks, so nobody
        // fit spends months with a goal they pass on Tuesday.
        if let prevEarned = previousWeekEarned,
           let prevTarget = previousWeekTarget,
           let prevMet = previousWeekMet,
           prevMet,
           ratio >= easyWeeksThreshold,
           prevEarned >= Double(prevTarget) * easyWeeksThreshold
        {
            return (min(Int((Double(current) * catchUpStep).rounded()), hardCap), false)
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
