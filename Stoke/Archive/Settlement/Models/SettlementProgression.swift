import Foundation

/// Year-curve milestone table for the progression engine.
/// Fitness scoring stays in ProgramStore; this only maps earned weeks → cove state.
///
/// **Counters:** Long-term milestones key off `weeksMet` (total weekly goals completed).
/// That matches a ~52-week year without punishing rest days or a single missed week
/// (earned milestones are never revoked). Tune `schedule` freely — it is not frozen business logic.
enum SettlementProgression {

    /// What a milestone does to the cove. Additive only — never removes buildings or villagers.
    enum Effect: Equatable, Codable {
        case igniteFire
        case arriveVillagers(Int)
        case unlockBuilding(BuildingKind)
        case raiseBuilding(BuildingKind, toAtLeast: Int)
        case plantStage(Int)
        case lightLamps
        case fortifyBreakwater(toAtLeast: Int)
        case grantPermit
        case dressNote(String)
    }

    struct Milestone: Identifiable, Equatable {
        let id: String
        /// 0 = first spark / early consistency (not a week goal).
        /// 1…52 = after that many weekly goals have been met (cumulative).
        let weeksMet: Int
        let title: String
        let detail: String
        let effects: [Effect]
        /// Layer for analytics / HUD tone.
        let layer: Layer

        enum Layer: String, Codable {
            case micro
            case weekly
            case longTerm
        }

        /// Product era for the year arc (discovery copy — never a reward checklist).
        var arcPhase: ArcPhase {
            switch weeksMet {
            case 0: return .spark
            case 1...4: return .earlyGrowth
            case 5...12: return .establishment
            case 13...26: return .expansion
            default: return .civilization
            }
        }
    }

    /// How the year should feel — mirrors the product arc, not a reward catalog.
    enum ArcPhase: String {
        case spark
        case earlyGrowth
        case establishment
        case expansion
        case civilization
    }

    /// Product-tunable year curve. Reorder / retune without rewriting SettlementStore.
    static var schedule: [Milestone] = defaultSchedule

    /// Beginning → civilization (~52 week wins). Buildings follow `BuildingKind.plan` order.
    static let defaultSchedule: [Milestone] = [
        // MARK: Beginning — The spark (Week 0)
        Milestone(
            id: "spark.hearth",
            weeksMet: 0,
            title: "Shore Fire",
            detail: "First movement lights the fire. The abandoned cove notices.",
            effects: [.igniteFire, .arriveVillagers(3)],
            layer: .micro
        ),

        // MARK: Early growth — Weeks 1–4
        Milestone(
            id: "week.1.shelter",
            weeksMet: 1,
            title: "First Roof",
            detail: "A broken shelter stands again.",
            effects: [.unlockBuilding(.shelter), .arriveVillagers(3), .plantStage(1)],
            layer: .weekly
        ),
        Milestone(
            id: "week.2.fishing",
            weeksMet: 2,
            title: "Fishing Hut",
            detail: "A small fishing dock takes shape on the water.",
            effects: [.unlockBuilding(.lodge), .raiseBuilding(.lodge, toAtLeast: 1)],
            layer: .weekly
        ),
        Milestone(
            id: "week.3.garden",
            weeksMet: 3,
            title: "First Garden",
            detail: "Green finds the sand. Someone started a plot.",
            effects: [.unlockBuilding(.garden), .arriveVillagers(4), .plantStage(1)],
            layer: .weekly
        ),
        Milestone(
            id: "week.4.homes",
            weeksMet: 4,
            title: "Repaired Shore",
            detail: "Shelters look lived-in. More feet near the fire.",
            effects: [
                .raiseBuilding(.shelter, toAtLeast: 2),
                .unlockBuilding(.kitchen),
                .arriveVillagers(4),
                .plantStage(2),
            ],
            layer: .longTerm
        ),

        // MARK: Establishment — Months 2–3 (~weeks 8–12)
        Milestone(
            id: "week.8.harbor",
            weeksMet: 8,
            title: "Harbor Grows",
            detail: "The pier stretches. Harbor work sounds carry.",
            effects: [
                .raiseBuilding(.lodge, toAtLeast: 2),
                .raiseBuilding(.kitchen, toAtLeast: 2),
                .arriveVillagers(5),
            ],
            layer: .longTerm
        ),
        Milestone(
            id: "week.10.homes",
            weeksMet: 10,
            title: "Residential Shore",
            detail: "Cottages gather along the sand.",
            effects: [.unlockBuilding(.cabin), .raiseBuilding(.garden, toAtLeast: 2)],
            layer: .longTerm
        ),
        Milestone(
            id: "week.12.training",
            weeksMet: 12,
            title: "Training Grounds",
            detail: "An open yard for practice — the settlement trains.",
            effects: [.unlockBuilding(.workshop), .arriveVillagers(5), .lightLamps],
            layer: .longTerm
        ),

        // MARK: Expansion — Months 4–6 (~weeks 16–26)
        Milestone(
            id: "week.16.market",
            weeksMet: 16,
            title: "Market Square",
            detail: "A hall rises. Stalls gather outside.",
            effects: [
                .unlockBuilding(.farm),
                .plantStage(3),
                .lightLamps,
            ],
            layer: .longTerm
        ),
        Milestone(
            id: "week.20.pathways",
            weeksMet: 20,
            title: "Stone Paths",
            detail: "Stone pathways knit the plots together.",
            effects: [.fortifyBreakwater(toAtLeast: 1), .grantPermit],
            layer: .longTerm
        ),
        Milestone(
            id: "week.26.walls",
            weeksMet: 26,
            title: "Defenses",
            detail: "Breakwater and walls — the cove holds its ground.",
            effects: [
                .fortifyBreakwater(toAtLeast: 2),
                .raiseBuilding(.cabin, toAtLeast: 2),
                .arriveVillagers(6),
            ],
            layer: .longTerm
        ),

        // MARK: Civilization — Months 7–12 (~weeks 32–52)
        Milestone(
            id: "week.32.lighthouse",
            weeksMet: 32,
            title: "Lighthouse",
            detail: "A white tower marks the harbor mouth.",
            effects: [
                .unlockBuilding(.well),
                .raiseBuilding(.lodge, toAtLeast: 3),
                .lightLamps,
            ],
            layer: .longTerm
        ),
        Milestone(
            id: "week.39.harbor",
            weeksMet: 39,
            title: "Full Harbor",
            detail: "The harbor feels finished — busy, solid, ours.",
            effects: [
                .raiseBuilding(.well, toAtLeast: 2),
                .fortifyBreakwater(toAtLeast: 3),
                .raiseBuilding(.farm, toAtLeast: 2),
            ],
            layer: .longTerm
        ),
        Milestone(
            id: "week.52.civilization",
            weeksMet: 52,
            title: "Coastal Kingdom",
            detail: "Neighborhoods, harbor, hall — a major coastal settlement.",
            effects: [
                .raiseBuilding(.farm, toAtLeast: 3),
                .raiseBuilding(.workshop, toAtLeast: 2),
                .arriveVillagers(8),
                .dressNote("The cove stands as a coastal kingdom."),
            ],
            layer: .longTerm
        ),
    ]

    /// Milestones that should fire given current `weeksMet` and whether the hearth is lit.
    static func due(
        weeksMet: Int,
        hearthLit: Bool,
        alreadyEarned: Set<String>
    ) -> [Milestone] {
        schedule.filter { milestone in
            guard !alreadyEarned.contains(milestone.id) else { return false }
            if milestone.weeksMet == 0 {
                return true
            }
            return weeksMet >= milestone.weeksMet && hearthLit
        }
        .sorted { $0.weeksMet < $1.weeksMet }
    }

    /// Next unearned milestone for HUD peek — one step ahead, never the full year schedule.
    static func nextPeek(
        weeksMet: Int,
        hearthLit: Bool,
        alreadyEarned: Set<String>
    ) -> Milestone? {
        schedule
            .filter { !alreadyEarned.contains($0.id) }
            .filter { milestone in
                if !hearthLit { return milestone.weeksMet == 0 }
                return milestone.weeksMet > 0
            }
            .sorted { $0.weeksMet < $1.weeksMet }
            .first
    }

    /// Deterministic micro beat for a day — same day + effort band → same kind (no RNG).
    static func microKind(dayKey: String, weekWins: Int, pulse: Int) -> AmbientBeat.Kind {
        let kinds = SettlementBlueprint.preferredMicroKinds(weekWins: weekWins)
        var hash: UInt64 = 5381
        for b in dayKey.utf8 { hash = ((hash << 5) &+ hash) &+ UInt64(b) }
        hash = hash &+ UInt64(pulse)
        return kinds[Int(hash % UInt64(kinds.count))]
    }
}
