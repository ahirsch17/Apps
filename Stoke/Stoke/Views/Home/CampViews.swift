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
        guard let next = nextStep else { return "The raft's back with the catch. Next week you start mending the village." }
        let toGo = pointsToGo(next) ?? max(weekGoal - weekPoints, 0)
        switch next {
        case .campfire:
            return points < 0.5 ? "Cold beach, one castaway. A few minutes of effort lights a fire." : "\(toGo) more to a fire."
        case .salvage: return "Fire's lit. Next: salvage the wreck. \(toGo) to go."
        case .leanTo: return "Timber's sorted. Next: a roof. \(toGo) to go."
        case .fishingSpot: return "Roof's up. Next: a line off the rocks. \(toGo) to go."
        case .raft: return "Camp's set. The weekly goal launches the raft: \(toGo) to go."
        }
    }
}

/// The first week's checklist as ledger rows: what's done, what's next, and that a miss costs nothing.
struct CampLogCard: View {
    var camp: ShipwreckCamp
    var weekPoints: Int
    var weekGoal: Int

    var body: some View {
        LedgerSection("The camp") {
            Text("week one · no sharks")
                .font(Logbook.note(13))
                .foregroundStyle(Logbook.inkSoft)
        } content: {
            VStack(spacing: 0) {
                ForEach(ShipwreckCamp.Step.allCases, id: \.rawValue) { step in
                    row(step)
                    if step != .raft { InkRule() }
                }
                Text("Washed up with \(ShipwreckCamp.startingKit(founder: camp.founder)). Miss the goal this week and nothing's lost; the harbor still opens.")
                    .font(Logbook.note(13))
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
                    .font(Logbook.note(13))
                    .foregroundStyle(Logbook.inkSoft)
            }
            Spacer(minLength: 6)
            if done {
                InkIconView(.check, size: 16, color: Logbook.seafoam, weight: 2.2)
            } else if isNext {
                InkGauge(fraction: camp.stepFraction, tint: Logbook.ink, ticks: 4, height: 8)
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

/// Lookout, nets and tower: what stands, what's next, and how much less the sharks take.
struct DefensesRow: View {
    var defenses: HarborDefenses
    var sharks: Int
    var founder: HarborFounder? = nil

    /// Percent of the catch sharks take with no defenses.
    private var baseTake: Double { founder == .ranger ? 25 : 50 }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                LogLabel("Defenses")
                Spacer()
                Text(defenses.tier == 0 ? "none yet" : "\(defenses.tier) of 3 standing")
                    .font(Logbook.note(13))
                    .foregroundStyle(Logbook.inkSoft)
            }
            HStack(spacing: 0) {
                ForEach(HarborDefenses.Kind.allCases, id: \.rawValue) { kind in
                    let built = defenses.built.contains(kind)
                    let next = defenses.next == kind
                    VStack(spacing: 4) {
                        InkIconView(icon(kind), size: 26, color: built ? Logbook.ink : next ? Logbook.inkSoft : Logbook.inkFaint, weight: 1.6)
                        Text(kind.name)
                            .font(Logbook.text(11, built ? .semibold : .regular))
                            .foregroundStyle(built ? Logbook.ink : Logbook.inkSoft)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        Rectangle()
                            .fill(built ? Logbook.ink : Color.clear)
                            .frame(height: 2)
                            .overlay(alignment: .leading) {
                                if next {
                                    GeometryReader { proxy in
                                        Rectangle().fill(Logbook.inkSoft).frame(width: proxy.size.width * defenses.fractionToNext)
                                    }
                                }
                            }
                            .background(Logbook.inkFaint.frame(height: 1))
                            .padding(.horizontal, 10)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(kind.name), \(built ? "built" : next ? "next" : "later")")
                }
            }
            Text(caption)
                .font(Logbook.note(14))
                .foregroundStyle(Logbook.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func icon(_ kind: HarborDefenses.Kind) -> InkIcon {
        switch kind {
        case .lookout: .lookout
        case .nets: .nets
        case .signalTower: .tower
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
        return sharks > 0 ? "All three standing. The sharks get \(taking)% of the catch." : "All three standing. The coast is watched."
    }
}
