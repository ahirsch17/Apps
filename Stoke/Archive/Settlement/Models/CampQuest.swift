import Foundation

/// One clear next action. Spectator cove: fitness develops the settlement — quests never ask you to tap Build.
enum CampQuest: Equatable {
    case sparkHearth
    case takeAWalk
    case keepGoing(pointsLeft: Int)
    case openCrate
    case gatherToward(title: String, woodLeft: Int, stoneLeft: Int)
    case claimDailySupplies
    case weekGoalMet(BuildingKind)
    case visitCamp
    case campRising(title: String)

    var title: String {
        switch self {
        case .sparkHearth: return "Wake the Shore Fire"
        case .takeAWalk: return "Move to wake the cove"
        case .keepGoing(let left): return "\(left) pts to the next unlock"
        case .openCrate: return "Open a crate"
        case .gatherToward(let title, _, _): return "Gather for \(title)"
        case .claimDailySupplies: return "Claim today’s haul"
        case .weekGoalMet(let kind): return "Week done — \(kind.title) unlocked"
        case .visitCamp: return "See your cove"
        case .campRising(let title): return "\(title) is rising"
        }
    }

    var detail: String {
        switch self {
        case .sparkHearth:
            return "Cold ash on a quiet cove. One workout lights the Shore Fire."
        case .takeAWalk:
            return "Keep moving. Consistency rebuilds the shore — you just watch it grow."
        case .keepGoing(let left):
            return "Keep moving. \(left) more points unlocks the next piece of the cove."
        case .openCrate:
            return "Something washed up. Tap the box on the shore."
        case .gatherToward(let title, let wood, let stone):
            var parts: [String] = []
            if wood > 0 { parts.append("\(wood) timber") }
            if stone > 0 { parts.append("\(stone) stone") }
            let need = parts.isEmpty ? "a bit more" : parts.joined(separator: " · ")
            return "Need \(need) for \(title). It rises on its own once materials land."
        case .claimDailySupplies:
            return "You moved today. Grab the small shore delivery waiting for you."
        case .weekGoalMet(let kind):
            return "Goal met. \(kind.title) rises from your week — no tapping Build."
        case .visitCamp:
            return "Pan the cove. Notice what changed. Watch roofs and the quay develop."
        case .campRising(let title):
            return "\(title) is underway. Keep moving and the bar fills."
        }
    }

    var symbol: String {
        switch self {
        case .sparkHearth: return "flame.fill"
        case .takeAWalk, .keepGoing, .gatherToward: return "figure.walk"
        case .openCrate: return "shippingbox.fill"
        case .claimDailySupplies: return "gift.fill"
        case .weekGoalMet, .campRising: return "water.waves"
        case .visitCamp: return "water.waves"
        }
    }

    var opensCamp: Bool {
        switch self {
        case .openCrate, .visitCamp, .weekGoalMet, .campRising, .sparkHearth:
            return true
        case .takeAWalk, .keepGoing, .gatherToward, .claimDailySupplies:
            return false
        }
    }

    @MainActor
    static func next(
        camp: SettlementStore,
        weekPoints: Double,
        periodTarget: Int,
        todayPoints: Double,
        dailyChoreAvailable: Bool = false
    ) -> CampQuest {
        if !camp.hearthLit {
            return .sparkHearth
        }
        if camp.weekMetNeedsCelebrate, !camp.plotsFull {
            return .weekGoalMet(camp.nextKind)
        }
        if !camp.unopenedSurprises.isEmpty {
            return .openCrate
        }
        if dailyChoreAvailable {
            return .claimDailySupplies
        }
        let project = camp.activeProject
        if project.progress > 0.05, project.progress < 1, project.showsBar {
            return .campRising(title: project.title)
        }
        if let next = camp.nextSpendTarget, !next.isReady, next.block == nil {
            let woodLeft = max(next.cost.wood - camp.woodOnHand, 0)
            let stoneLeft = max(next.cost.stone - camp.stoneOnHand, 0)
            if woodLeft + stoneLeft > 0 {
                return .gatherToward(title: next.title, woodLeft: woodLeft, stoneLeft: stoneLeft)
            }
        }
        if !camp.plotsFull, !camp.nextBuildIsLocked {
            let short = camp.shortfall
            if short.wood + short.stone > 0 {
                return .gatherToward(
                    title: camp.nextKind.title,
                    woodLeft: short.wood,
                    stoneLeft: short.stone
                )
            }
        }
        if periodTarget > 0, weekPoints < Double(periodTarget) {
            let left = max(periodTarget - Int(weekPoints.rounded()), 1)
            if todayPoints < 0.5 {
                return .takeAWalk
            }
            return .keepGoing(pointsLeft: left)
        }
        if camp.built.isEmpty {
            return .takeAWalk
        }
        return .visitCamp
    }
}

extension SettlementStore {
    @MainActor
    var nextSpendTarget: UpgradeOption? {
        if let ready = readyUpgrade { return ready }
        return upgradeOptions.first { $0.block == nil }
    }
}
