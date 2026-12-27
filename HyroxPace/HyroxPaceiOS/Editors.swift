import SwiftUI

/// One station: how long it takes and who does which part.
struct StationEditor: View {
    @Binding var plan: RacePlan
    let kind: StationKind
    @State private var picked = 0
    /// The handoff being dragged, as the index of the turn before it.
    @State private var dragging: Int?

    private var station: StationPlan { plan[kind] }
    private var turns: [Turn] { station.turns }
    private var isPair: Bool { plan.division.isPair }
    private var usual: Int { Int(PlanBuilder.typical(plan.division, finish: plan.goal).stations[kind.rawValue].rounded()) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                HStack(spacing: 14) {
                    Image(systemName: kind.symbol).font(.system(size: 28, weight: .semibold)).accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(kind.name).font(.race(36)).lineLimit(1).minimumScaleFactor(0.7)
                            .accessibilityAddTraits(.isHeader)
                        Text([kind.work, plan.division.load(kind), plan.division.loadInPounds(kind)].compactMap { $0 }.joined(separator: ", "))
                            .font(.subheadline.weight(.medium)).foregroundStyle(.white.opacity(0.7))
                    }
                }
                time
                if isPair { share }
                order
                if isPair {
                    Label(kind.pairRule, systemImage: "info.circle")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.7))
                }
                if station.timeIsMine || station.turnsAreMine {
                    TextButton(title: "Back to suggested", action: reset)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 30)
            .padding(.bottom, 24)
        }
        .sensoryFeedback(.selection, trigger: turns)
    }

    // MARK: - Time

    private var time: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(ProgressFormatting.clock(station.seconds))
                .font(.race(76)).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.5)
                .contentTransition(.numericText())
            TimeSlider(
                seconds: Binding(get: { station.seconds }, set: {
                    plan[kind].seconds = $0
                    plan[kind].timeIsMine = true
                }),
                fastest: plan.division.fastest(kind),
                slowest: max(usual * 2, station.seconds),
                usual: usual
            )
        }
    }

    // MARK: - Who does how much

    private var share: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                total(0)
                Spacer()
                total(1)
            }
            GeometryReader { geo in
                let split = plan.share(kind)
                HStack(spacing: 0) {
                    RaceStyle.first.frame(width: geo.size.width * split)
                    RaceStyle.second
                }
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(alignment: .leading) {
                    Capsule().fill(.black).frame(width: 6, height: 30)
                        .offset(x: min(max(geo.size.width * split - 3, 8), geo.size.width - 14))
                }
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 2).onChanged { setShare($0.location.x / geo.size.width) })
            }
            .frame(height: 52)
            .accessibilityElement()
            .accessibilityLabel("\(plan.athletes[0].name)'s share")
            .accessibilityValue("\(Int((plan.share(kind) * 100).rounded())) percent")
            .accessibilityAdjustableAction { setShare(plan.share(kind) + ($0 == .increment ? 0.05 : -0.05)) }
        }
    }

    private func total(_ who: Int) -> some View {
        let part = who == 0 ? plan.share(kind) : 1 - plan.share(kind)
        return VStack(alignment: who == 0 ? .leading : .trailing, spacing: 0) {
            Text(plan.athletes[who].name).font(.subheadline.weight(.semibold))
            Text(part == 0 ? "Rests" : kind.spokenAmount(part * kind.total))
                .font(.race(28)).monospacedDigit()
                .contentTransition(.numericText())
        }
        .foregroundStyle(RaceStyle.color(for: who))
        .accessibilityElement(children: .combine)
    }

    private func setShare(_ share: Double) {
        let share = min(max(share, 0), 1)
        // All the way to one side means one person does the whole thing.
        if share < 0.03 || share > 0.97 {
            set([Turn(who: share > 0.5 ? 0 : 1, amount: kind.total)])
        } else {
            set(PlanBuilder.turns(kind, share: share, count: max(2, turns.count), starter: turns[0].who))
        }
    }

    // MARK: - Order

    private var order: some View {
        VStack(alignment: .leading, spacing: 14) {
            orderBar
            Nudge(
                label: turnName, value: kind.amount(turns[current].amount),
                canLower: canMove(-1), canRaise: canMove(1), change: resize
            )
            Nudge(
                label: isPair ? "Switches" : "Breaks", value: "\(turns.count - 1)",
                canLower: turns.count > 1, canRaise: turns.count < kind.maxTurns, change: changeCount
            )
            if isPair {
                HStack(spacing: 14) {
                    Text(turns.count == 1 ? "Does it" : "Starts").font(.body.weight(.semibold))
                    Choice(
                        options: plan.athletes.indices.map { ($0, plan.athletes[$0].name, RaceStyle.color(for: $0)) },
                        selection: Binding(get: { turns[0].who }, set: changeStarter)
                    )
                }
            }
        }
    }

    private var current: Int { min(picked, turns.count - 1) }

    private var turnName: String {
        guard isPair else { return turns.count == 1 ? "All in one" : "Set \(current + 1)" }
        let name = plan.athletes[turns[current].who].name
        let mine = turns[...current].filter { $0.who == turns[current].who }.count
        return turns.count <= 2 ? name : "\(name), turn \(mine)"
    }

    /// Tap a turn to pick it, or drag the line between two turns.
    private var orderBar: some View {
        GeometryReader { geo in
            let width = geo.size.width
            HStack(spacing: 0) {
                ForEach(turns.indices, id: \.self) { i in
                    let w = width * turns[i].amount / kind.total
                    RaceStyle.color(for: turns[i].who)
                        .overlay {
                            if w > 26 {
                                Text(kind.amount(turns[i].amount))
                                    .font(.race(20)).foregroundStyle(.black)
                                    .lineLimit(1).minimumScaleFactor(0.5).padding(.horizontal, 3)
                            }
                        }
                        .overlay(alignment: .bottom) {
                            if i == current, turns.count > 1 {
                                Capsule().fill(.black).frame(height: 5)
                                    .padding(.horizontal, min(8, w / 5)).padding(.bottom, 7)
                            }
                        }
                        .overlay(alignment: .leading) {
                            if i > 0 { Rectangle().fill(.black).frame(width: 2) }
                        }
                        .frame(width: w)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .contentShape(Rectangle())
            .onTapGesture { picked = turn(at: $0.x / width) }
            .gesture(
                DragGesture(minimumDistance: 4)
                    .onChanged { drag in
                        if dragging == nil { dragging = nearestHandoff(to: drag.startLocation.x / width) }
                        if let dragging { move(handoff: dragging, to: drag.location.x / width) }
                    }
                    .onEnded { _ in dragging = nil }
            )
        }
        .frame(height: 84)
        .accessibilityHidden(true)
    }

    private func turn(at fraction: Double) -> Int {
        var end = 0.0
        return turns.firstIndex { end += $0.amount; return fraction * kind.total < end } ?? turns.count - 1
    }

    private func nearestHandoff(to fraction: Double) -> Int? {
        var end = 0.0
        let ends = turns.dropLast().map { turn -> Double in end += turn.amount; return end / kind.total }
        return ends.indices.min { abs(ends[$0] - fraction) < abs(ends[$1] - fraction) }
    }

    private func move(handoff i: Int, to fraction: Double) {
        guard turns.indices.contains(i + 1) else { return }
        let start = turns[..<i].reduce(0) { $0 + $1.amount }
        let both = turns[i].amount + turns[i + 1].amount
        let wanted = ((fraction * kind.total - start) / kind.step).rounded() * kind.step
        let amount = min(max(wanted, kind.step), both - kind.step)
        guard amount > 0, amount != turns[i].amount else { return }
        var new = turns
        new[i].amount = amount
        new[i + 1].amount = both - amount
        picked = i
        set(new)
    }

    /// What one turn gains, the turn after it gives up. The last one trades with the turn before.
    private var partner: Int { current + 1 < turns.count ? current + 1 : current - 1 }

    private func canMove(_ direction: Int) -> Bool {
        guard turns.count > 1 else { return false }
        return turns[direction > 0 ? partner : current].amount > kind.step
    }

    private func resize(_ direction: Int) {
        guard canMove(direction) else { return }
        var new = turns
        new[current].amount += Double(direction) * kind.step
        new[partner].amount -= Double(direction) * kind.step
        set(new)
    }

    private func changeCount(_ by: Int) {
        let count = turns.count + by
        // Coming back from one person doing it all, start from the suggested share.
        let share = turns.count == 1 ? PlanBuilder.suggestedShare(kind, plan.athletes) : plan.share(kind)
        set(PlanBuilder.turns(kind, share: share, count: count, starter: turns[0].who, pair: isPair))
    }

    private func changeStarter(_ who: Int) {
        guard who != turns[0].who else { return }
        if turns.count == 1 { return set([Turn(who: who, amount: kind.total)]) }
        set(PlanBuilder.turns(kind, share: plan.share(kind), count: turns.count, starter: who))
    }

    private func set(_ new: [Turn]) {
        guard new != turns else { return }
        plan[kind].turns = new
        plan[kind].turnsAreMine = true
    }

    private func reset() {
        withAnimation {
            plan[kind].timeIsMine = false
            plan[kind].turnsAreMine = false
            plan[kind].turns = PlanBuilder.suggestedTurns(kind, plan: plan)
            // Only this station's time goes back. The rest of the plan stays where it is.
            plan[kind].seconds = PlanBuilder.plan(plan.division, athletes: plan.athletes, goal: plan.goal)[kind].seconds
        }
    }
}

/// All eight runs as bars. Change them together or tap one.
struct RunsEditor: View {
    @Binding var plan: RacePlan
    /// Nil means all of them.
    @State var selected: Int?

    private var average: Int { Int((Double(plan.runs.reduce(0, +)) / 8).rounded()) }
    private var shown: Int { selected.map { plan.runs[$0] } ?? average }
    private var usual: Int {
        let runs = PlanBuilder.typical(plan.division, finish: plan.goal).runs / 8
        return Int(runs.rounded())
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                HStack {
                    Text(selected.map { "Run \($0 + 1)" } ?? "All 8 runs").font(.race(36))
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    Button { selected = nil } label: {
                        Text("All")
                            .font(.race(21))
                            .frame(width: 64, height: 44)
                            .background(selected == nil ? RaceStyle.first : .raised, in: RoundedRectangle(cornerRadius: 12))
                            .foregroundStyle(selected == nil ? .black : .white)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected == nil ? .isSelected : [])
                }
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(ProgressFormatting.clock(shown)).font(.race(76)).contentTransition(.numericText())
                            .lineLimit(1).fixedSize()
                        Text("\(ProgressFormatting.perMile(shown)) a mile").font(.title3.weight(.semibold))
                    }
                    .monospacedDigit()
                    TimeSlider(
                        seconds: Binding(get: { shown }, set: change),
                        fastest: plan.division.fastestRun, slowest: max(usual * 2, plan.runs.max() ?? 0), usual: usual, step: 1
                    )
                }
                bars
                if plan.division.isPair {
                    Label("You have to run every 1K together.", systemImage: "info.circle")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.7))
                }
                if plan.runsAreMine {
                    TextButton(title: "Back to suggested") {
                        withAnimation {
                            plan.runs = PlanBuilder.plan(plan.division, athletes: plan.athletes, goal: plan.goal).runs
                            plan.runsAreMine = false
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 30)
            .padding(.bottom, 24)
        }
    }

    private var bars: some View {
        // Bars start at the fastest run ever, so small differences still show.
        let floor = Double(plan.division.fastestRun) * 0.8
        let top = Double(plan.runs.max() ?? 1) - floor
        return HStack(alignment: .bottom, spacing: 6) {
            ForEach(plan.runs.indices, id: \.self) { i in
                let on = selected == nil || selected == i
                Button { selected = i } label: {
                    VStack(spacing: 6) {
                        Text(ProgressFormatting.clock(plan.runs[i]))
                            .font(.system(size: 13, weight: .bold)).monospacedDigit()
                            .lineLimit(1).minimumScaleFactor(0.7)
                        RoundedRectangle(cornerRadius: 6)
                            .fill(on ? RaceStyle.first : .raised)
                            .frame(height: 120 * (Double(plan.runs[i]) - floor) / top)
                        Text("\(i + 1)").font(.footnote.weight(.semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Run \(i + 1), \(ProgressFormatting.clock(plan.runs[i]))")
                .accessibilityAddTraits(selected == i ? .isSelected : [])
            }
        }
        .frame(height: 170, alignment: .bottom)
    }

    private func change(_ seconds: Int) {
        if let selected {
            plan.runs[selected] = seconds
        } else {
            let by = seconds - average
            plan.runs = plan.runs.map { max(plan.division.fastestRun, $0 + by) }
        }
        plan.runsAreMine = true
    }
}

/// The time that isn't running or a station.
struct TransitionsEditor: View {
    @Binding var plan: RacePlan

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Getting in and out").font(.race(36)).accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(ProgressFormatting.clock(plan.transitions)).font(.race(76)).contentTransition(.numericText())
                        .lineLimit(1).fixedSize()
                    Text("\(Int((Double(plan.transitions) / 15).rounded())) s each time").font(.title3.weight(.semibold))
                }
                .monospacedDigit()
                TimeSlider(
                    seconds: Binding(get: { plan.transitions }, set: {
                        plan.transitions = $0
                        plan.transitionsAreMine = true
                    }),
                    fastest: plan.division.fastestTransitions, slowest: 20 * 60,
                    usual: Int(PlanBuilder.typical(plan.division, finish: plan.goal).transitions.rounded())
                )
            }
            Text("Your Watch counts down each one, then starts the next part.")
                .font(.subheadline).foregroundStyle(.white.opacity(0.7))
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.top, 30)
    }
}
