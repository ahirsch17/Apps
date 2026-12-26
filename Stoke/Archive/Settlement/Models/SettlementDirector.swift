import Foundation

// Layer contracts (keep these separate):
// 1) Fitness — ProgramStore / HealthKit scoring → FitnessSnapshot
// 2) Progression — SettlementEngine + SettlementProgression → durable cove state + AmbientBeats
// 3) Renderer — CampScene model push (never called from fitness code)
// LiveKit / chat must not draw or mutate the settlement.

/// Snapshot of fitness state passed into the settlement after scoring (formulas stay in ProgramStore).
struct FitnessSnapshot: Equatable {
    var todayPoints: Double
    var weekPoints: Double
    var periodTarget: Int
    var zoneMinutes: [String: Double]
    var weekMet: Bool
    var streak: Int
    var stepWood: Double
    var stepStone: Double
}

/// Tiny visual event from a workout — queued so camp can replay “since last visit.”
struct AmbientBeat: Equatable, Identifiable, Codable {
    enum Kind: String, Codable {
        case hearthFlicker
        case smokePuff
        case villagerArrive
        case scaffoldDust
        case plantSprout
        case lampWarm
        case dockRepair
        case weekSettled
        case sagaUnlock
    }

    var id: String
    var kind: Kind
    var message: String
    var createdAt: Date
}

/// Scripted coastal growth — fitness fuels it; the player does not place buildings.
enum SettlementBlueprint {
    /// ~52-week saga: which district flavor unlocks as consecutive week wins accumulate.
    enum District: String, Codable, CaseIterable {
        case ruinedCove
        case campfireShore
        case fishingHamlet
        case harborVillage
        case seasideTown

        var title: String {
            switch self {
            case .ruinedCove: return "Ruined Cove"
            case .campfireShore: return "Campfire Shore"
            case .fishingHamlet: return "Fishing Hamlet"
            case .harborVillage: return "Harbor Village"
            case .seasideTown: return "Seaside Town"
            }
        }

        var blurb: String {
            switch self {
            case .ruinedCove: return "Cold ash, cracked quay, tipped boats. Move and the cove notices."
            case .campfireShore: return "Fire lit. Neighbors walk in. The dock gets its first planks."
            case .fishingHamlet: return "Nets, smoke, and more walkers. The quay starts to feel busy."
            case .harborVillage: return "Plaza lamps, fuller docks, a real evening rhythm."
            case .seasideTown: return "Walls, towers, lighthouse — a fortified Mediterranean shore."
            }
        }

        /// Map from total weekly goals met (~52-week year). Aligned to the product year arc.
        /// Lit hearth is never still “Ruined Cove” — that label is cold-ash only.
        static func of(weekWins: Int, hearthLit: Bool = true) -> District {
            if !hearthLit { return .ruinedCove }
            switch weekWins {
            case ..<1: return .campfireShore       // fire lit, first neighbors
            case 1..<5: return .campfireShore      // early growth
            case 5..<13: return .fishingHamlet     // establishment (~months 2–3)
            case 13..<27: return .harborVillage    // expansion (~months 4–6)
            default: return .seasideTown           // civilization (~months 7–12)
            }
        }

        /// Suggested plant growth 0…3 for the district.
        var plantStage: Int {
            switch self {
            case .ruinedCove: return 0
            case .campfireShore: return 1
            case .fishingHamlet: return 2
            case .harborVillage, .seasideTown: return 3
            }
        }

        var lampsLit: Bool {
            self >= .harborVillage
        }

        private var rank: Int {
            switch self {
            case .ruinedCove: return 0
            case .campfireShore: return 1
            case .fishingHamlet: return 2
            case .harborVillage: return 3
            case .seasideTown: return 4
            }
        }

        static func >= (lhs: District, rhs: District) -> Bool { lhs.rank >= rhs.rank }
    }

    /// Micro copy for live effort ticks — varies so weeks 2–10 never feel empty.
    static func microMessage(for kind: AmbientBeat.Kind, weekWins: Int) -> String {
        let district = District.of(weekWins: weekWins)
        switch kind {
        case .hearthFlicker: return "The Shore Fire catches the breeze."
        case .smokePuff: return "Smoke lifts from the cove."
        case .villagerArrive: return "Someone new walks the path."
        case .scaffoldDust: return "Dust rises — something is being repaired."
        case .plantSprout: return district.plantStage >= 2 ? "Cypress and scrub thicken." : "A green shoot finds the sand."
        case .lampWarm: return "Lamps warm along the quay."
        case .dockRepair: return "A dock plank seats itself."
        case .weekSettled: return "The week settles into \(district.title)."
        case .sagaUnlock: return "\(district.title) opens further."
        }
    }

    /// Dense year curve: ambient flavor by week-win band (discovery, not reward spam).
    static func preferredMicroKinds(weekWins: Int) -> [AmbientBeat.Kind] {
        switch weekWins {
        case ..<1: return [.hearthFlicker, .dockRepair]
        case 1..<5: return [.hearthFlicker, .dockRepair, .villagerArrive, .scaffoldDust]
        case 5..<13: return [.scaffoldDust, .plantSprout, .smokePuff, .dockRepair, .villagerArrive]
        case 13..<27: return [.lampWarm, .smokePuff, .scaffoldDust, .dockRepair]
        default: return [.lampWarm, .smokePuff, .dockRepair, .sagaUnlock]
        }
    }
}

extension CampStage {
    /// Coastal era title (Mediterranean cove fantasy).
    var coastalTitle: String {
        switch self {
        case .ruins: return "Ruined Cove"
        case .camp: return "Campfire Shore"
        case .outpost: return "Fishing Hamlet"
        case .village: return "Harbor Village"
        case .empire: return "Seaside Town"
        }
    }

    var coastalBlurb: String {
        switch self {
        case .ruins: return "Cold ash on cracked quay. Move and turquoise water remembers."
        case .camp: return "Fire lit. First neighbors. Patched wooden docks."
        case .outpost: return "Nets and smoke. The fishing hamlet wakes."
        case .village: return "Plaza lamps, fuller quay, evening rhythm."
        case .empire: return "Breakwater, towers, lighthouse — a fortified seaside town."
        }
    }
}
