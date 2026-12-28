import SwiftUI

extension ShipwreckCamp.Step {
    var icon: InkIcon {
        switch self {
        case .campfire: .campfire
        case .salvage: .wreck
        case .leanTo: .shelter
        case .fishingSpot: .fish
        case .raft: .raft
        }
    }

    /// What it's called once done, for toasts and the camp log.
    var doneLine: String {
        switch self {
        case .campfire: "Fire's lit."
        case .salvage: "Wreck salvaged."
        case .leanTo: "A roof overhead."
        case .fishingSpot: "A line in the water."
        case .raft: "The raft's away."
        }
    }
}

extension ShipwreckCamp {
    /// The harbor master's one line on where the camp stands.
    func caption(weekPoints: Int, weekGoal: Int) -> String {
        guard let next = nextStep else { return "The raft's back with the catch. The village is yours to mend." }
        let toGo = pointsToGo(next) ?? max(weekGoal - weekPoints, 0)
        switch next {
        case .campfire:
            return points < 0.5 ? "Cold beach, one castaway. A few minutes of effort lights a fire." : "\(toGo) more to a fire."
        case .salvage: return "Fire's lit. Next: salvage the wreck. \(toGo) to go."
        case .leanTo: return "Timber's sorted. Next: a roof. \(toGo) to go."
        case .fishingSpot: return "Roof's up. Next: a line off the rocks. \(toGo) to go."
        case .raft: return "Camp's done. The weekly goal launches the raft: \(toGo) to go."
        }
    }
}

/// The camp's checklist as ledger rows: what's done, what's next, and that a miss costs nothing.
struct CampLogCard: View {
    var camp: ShipwreckCamp
    var weekPoints: Int
    var weekGoal: Int

    var body: some View {
        LedgerSection("The camp") {
            Text("week one · no sharks")
                .font(Logbook.note(15))
                .foregroundStyle(Logbook.inkSoft)
        } content: {
            VStack(spacing: 0) {
                ForEach(ShipwreckCamp.Step.allCases, id: \.rawValue) { step in
                    row(step)
                    if step != .raft { InkRule() }
                }
                Text("Washed up with \(ShipwreckCamp.startingKit(founder: camp.founder)). Finish the camp and the village opens, even mid-workout.")
                    .font(Logbook.note(15))
                    .foregroundStyle(Logbook.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
            }
        }
    }

    private func row(_ step: ShipwreckCamp.Step) -> some View {
        let done = camp.isBuilt(step)
        let isNext = camp.nextStep == step
        return HStack(spacing: 12) {
            InkIconView(step.icon, size: 22, color: done || isNext ? Logbook.ink : Logbook.inkFaint, weight: 1.6)
                .frame(width: 26)
            VStack(alignment: .leading, spacing: 2) {
                Text(camp.name(step))
                    .font(Logbook.text(15, .medium))
                    .foregroundStyle(done || isNext ? Logbook.ink : Logbook.inkSoft)
                    .strikethrough(done, color: Logbook.ink.opacity(0.5))
                Text(detail(step, done: done))
                    .font(Logbook.note(15))
                    .foregroundStyle(Logbook.inkSoft)
            }
            Spacer(minLength: 6)
            if done {
                InkIconView(.check, size: 16, color: Logbook.seafoam, weight: 2.2)
            } else if isNext {
                InkGauge(fraction: camp.stepFraction, tint: Logbook.ink, height: 8)
                    .frame(width: 64)
            }
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
        .accessibilityValue(done ? "Done" : isNext ? "Next" : "Later")
    }

    private func detail(_ step: ShipwreckCamp.Step, done: Bool) -> String {
        if done { return step.doneLine }
        if let need = ShipwreckCamp.thresholds[step] { return "\(Int(need)) points this week" }
        return "The weekly goal, \(weekGoal) points"
    }
}

/// What guards the coast: the newest defense standing, the next two, and how much less the sharks take.
struct DefensesRow: View {
    var defenses: HarborDefenses
    var sharks: Int
    var founder: HarborFounder? = nil

    @Environment(\.dynamicTypeSize) private var textSize

    /// Percent of the catch sharks take with no defenses.
    private var baseTake: Double { founder == .ranger ? 25 : 50 }

    /// Three at a time: eight won't fit, and the ones around what's next are what matters.
    private var shown: [HarborDefenses.Kind] {
        let all = HarborDefenses.Kind.allCases
        let first = min(max(defenses.tier - 1, 0), all.count - 3)
        return Array(all[first..<first + 3])
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text("Shark defenses")
                    .font(Logbook.heading(20))
                    .foregroundStyle(Logbook.ink)
                Spacer()
                Text(defenses.tier == 0 ? "none yet" : "\(defenses.tier) of \(HarborDefenses.Kind.allCases.count) standing")
                    .font(Logbook.note(15))
                    .foregroundStyle(Logbook.inkSoft)
                Chevron()
            }
            HStack(spacing: 0) {
                ForEach(shown, id: \.rawValue) { kind in
                    let built = defenses.built.contains(kind)
                    let next = defenses.next == kind
                    VStack(spacing: 4) {
                        InkIconView(icon(kind), size: 30, color: built ? Logbook.sea : next ? Logbook.inkSoft : Logbook.inkFaint, weight: 1.6)
                        Text(kind.name)
                            .font(Logbook.text(14, built ? .semibold : .regular))
                            .foregroundStyle(built ? Logbook.ink : Logbook.inkSoft)
                            .lineLimit(2, reservesSpace: textSize.isAccessibilitySize)
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.8)
                        HarborProgressBar(fraction: built ? 1 : next ? defenses.fractionToNext : 0, tint: built ? Logbook.sea : Logbook.rope, height: 6)
                            .padding(.horizontal, 10)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(kind.name), \(built ? "built" : next ? "next" : "later")")
                }
            }
            Text(caption)
                .font(Logbook.note(15))
                .foregroundStyle(Logbook.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func icon(_ kind: HarborDefenses.Kind) -> InkIcon {
        switch kind {
        case .lookout: .lookout
        case .nets: .nets
        case .seaDragon: .fish
        default: .tower
        }
    }

    private var caption: String {
        let taking = Int((baseTake * defenses.lossFactor).rounded())
        if let next = defenses.next, let toGo = defenses.pointsToNext {
            let nextTaking = Int((baseTake * HarborDefenses.lossFactor[defenses.tier + 1]).rounded())
            if sharks > 0 {
                return "Sharks are taking \(taking)% of the catch. \(next.name) in \(toGo) points cuts that to \(nextTaking)%."
            }
            return "\(next.name) in \(toGo) points. Sharks only come after a missed week."
        }
        return sharks > 0 ? "All standing. The sharks get \(taking)% of the catch." : "All standing. The coast is watched."
    }
}
