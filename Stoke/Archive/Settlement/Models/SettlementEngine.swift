import Foundation

/// **Progression engine** — the middle layer between fitness and SpriteKit.
///
/// ```
/// Fitness (ProgramStore / HealthKit)
///     → FitnessSnapshot
/// Progression (SettlementEngine + SettlementProgression)
///     → durable cove state + AmbientBeat discovery queue
/// Renderer (CampScene via CampLook / model push)
///     → animates whatever state changed
/// ```
///
/// Fitness math never touches SpriteKit. The renderer never decides milestones.
/// LiveKit / chat / social must stay out of this path entirely.
enum SettlementEngine {

    /// Read-only inputs the engine needs — no store / UI types.
    struct Inputs: Equatable {
        var dayKey: String
        var todayPoints: Double
        var stepWood: Double
        var stepStone: Double
        var weekWins: Int
        var hearthLit: Bool
        /// True when caller wants the Week-0 spark eligible (first real effort).
        var allowSpark: Bool
        var earnedMilestones: Set<String>
        var lastMicroDayKey: String?
        var plantStage: Int
        var districtPlantStage: Int
        var lampsLit: Bool
    }

    /// Pure decision output. `SettlementStore` applies this and persists.
    struct Decision: Equatable {
        var milestones: [SettlementProgression.Milestone] = []
        var microKind: AmbientBeat.Kind?
        var raisePlantStageTo: Int?
        var lightLamps: Bool = false
        /// Quiet discovery lines — for ambient beats / HUD, not unlock toast spam.
        var discoveryNotes: [String] = []
    }

    /// Decide what the cove earned from this fitness snapshot. Side-effect free.
    static func decide(_ inputs: Inputs) -> Decision {
        var decision = Decision()
        let effort = inputs.todayPoints + inputs.stepWood + inputs.stepStone

        // Micro dress — at most one ambient beat per calendar day.
        if effort >= 1, inputs.lastMicroDayKey != inputs.dayKey {
            let pulse = abs(inputs.dayKey.hashValue)
            let kind = SettlementProgression.microKind(
                dayKey: inputs.dayKey,
                weekWins: inputs.weekWins,
                pulse: pulse
            )
            decision.microKind = kind

            if inputs.plantStage < inputs.districtPlantStage {
                decision.raisePlantStageTo = inputs.districtPlantStage
            } else if kind == .plantSprout, inputs.plantStage < 3, inputs.stepWood + inputs.stepStone > 0 {
                decision.raisePlantStageTo = min(inputs.plantStage + 1, 3)
            }
            if kind == .lampWarm, inputs.weekWins >= 12 {
                decision.lightLamps = true
            }
            decision.discoveryNotes.append(
                SettlementBlueprint.microMessage(for: kind, weekWins: inputs.weekWins)
            )
        }

        // Long / weekly milestones from the year schedule.
        if effort >= 1 || inputs.allowSpark {
            let due = SettlementProgression.due(
                weeksMet: inputs.weekWins,
                hearthLit: inputs.hearthLit || inputs.allowSpark,
                alreadyEarned: inputs.earnedMilestones
            )
            for milestone in due {
                if milestone.weeksMet == 0, !inputs.allowSpark, !inputs.hearthLit { continue }
                if milestone.weeksMet == 0, inputs.hearthLit, inputs.earnedMilestones.contains(milestone.id) {
                    continue
                }
                decision.milestones.append(milestone)
                // Spark stays special in copy; later milestones are discovery notes, not reward banners.
                decision.discoveryNotes.append(milestone.detail)
            }
        }

        return decision
    }

    /// Era band for the year arc (HUD / district dress). Derived from weekWins only.
    static func era(weekWins: Int) -> SettlementBlueprint.District {
        SettlementBlueprint.District.of(weekWins: weekWins)
    }
}
