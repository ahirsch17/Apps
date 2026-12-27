import SwiftUI

/// What's open for editing.
enum Editing: Identifiable, Hashable {
    case run(Int), station(StationKind), transitions, setup(SetupStep), install

    var id: Self { self }
}

/// The whole race on one page. Tap anything to change it.
struct PlanView: View {
    @EnvironmentObject private var store: PlanStore
    @State private var editing: Editing?
    @State private var startingOver = false

    var body: some View {
        if let plan = store.plan { page(plan) }
    }

    private func page(_ plan: RacePlan) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header(plan).padding(.bottom, 24)
                ForEach(plan.legs) { leg in
                    if let kind = leg.kind {
                        Button { editing = .station(kind) } label: { StationRow(plan: plan, kind: kind) }
                            .buttonStyle(.plain)
                    } else {
                        Button { editing = .run(leg.id / 2) } label: {
                            PlainRow(symbol: "figure.run", name: "Run 1K", seconds: leg.seconds)
                        }
                        .buttonStyle(.plain)
                    }
                }
                Button { editing = .transitions } label: {
                    PlainRow(symbol: "arrow.left.arrow.right", name: "Getting in and out", seconds: plan.transitions)
                }
                .buttonStyle(.plain)
                .padding(.top, 6)
                Button("Start over") { startingOver = true }
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .padding(.top, 12)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .background(Color.black.ignoresSafeArea())
        .overlay(alignment: .top) {
            // Keeps the list from sliding under the clock.
            Color.clear.frame(height: 0).background(Color.black.ignoresSafeArea(edges: .top))
        }
        .safeAreaInset(edge: .bottom) { bottomButton(plan) }
        .sheet(item: $editing) { sheet($0) }
        .confirmationDialog("Start over?", isPresented: $startingOver, titleVisibility: .visible) {
            Button("Erase this plan", role: .destructive) { store.plan = nil }
        }
        #if DEBUG
        .onAppear(perform: openForScreenshots)
        #endif
    }

    // MARK: - Header

    private func header(_ plan: RacePlan) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                pill(plan.division.name, .race)
                pill(plan.athletes.map(\.name).joined(separator: " + "), .people)
            }
            Button { editing = .setup(.goal) } label: {
                Text(ProgressFormatting.clock(plan.finish))
                    .font(.race(92))
                    .monospacedDigit()
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .foregroundStyle(RaceStyle.first)
                    .contentTransition(.numericText())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Finish \(ProgressFormatting.clock(plan.finish))")
            .accessibilityHint("Changes your goal")
            CourseStrip(plan: plan)
            if plan.division.isPair {
                HStack(spacing: 18) {
                    ForEach(plan.athletes.indices, id: \.self) { i in
                        key("\(plan.athletes[i].name) \(ProgressFormatting.clock(plan.workSeconds(i)))", RaceStyle.color(for: i))
                    }
                    key("Both run", RaceStyle.run)
                }
            }
        }
        .animation(.snappy, value: plan.finish)
    }

    private func pill(_ text: String, _ step: SetupStep) -> some View {
        Button { editing = .setup(step) } label: {
            Text(text)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .padding(.horizontal, 14)
                .frame(height: 38)
                .background(Color.raised, in: Capsule())
                .frame(minHeight: 44)
        }
        .buttonStyle(.plain)
        .accessibilityHint("Changes it")
    }

    private func key(_ text: String, _ color: Color) -> some View {
        HStack(spacing: 7) {
            RoundedRectangle(cornerRadius: 3).fill(color).frame(width: 14, height: 14)
            Text(text).font(.subheadline.weight(.semibold)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.7)
        }
    }

    // MARK: - Bottom

    /// Off the goal comes first. Getting it on the watch comes after that.
    @ViewBuilder private func bottomButton(_ plan: RacePlan) -> some View {
        let off = plan.finish - plan.goal
        if off != 0 {
            VStack(alignment: .leading, spacing: 10) {
                Text("\(ProgressFormatting.clock(abs(off))) \(off > 0 ? "over" : "under") your \(ProgressFormatting.clock(plan.goal)) goal")
                    .font(.headline).monospacedDigit()
                HStack(spacing: 10) {
                    if PlanBuilder.canFit(plan) {
                        BigButton(title: "Adjust the rest") { withAnimation { change { PlanBuilder.fit(&$0) } } }
                    }
                    Button { withAnimation { change { $0.goal = $0.finish } } } label: {
                        Text("Make it my goal")
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: 56)
                            .background(Color.raised, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .bottomBar()
        } else if store.watchKnown, !store.watchHasApp {
            BigButton(title: "Put it on your Watch", symbol: "applewatch") { editing = .install }.bottomBar()
        }
    }

    private func change(_ edit: (inout RacePlan) -> Void) {
        guard var plan = store.plan else { return }
        edit(&plan)
        store.plan = plan
    }

    // MARK: - Sheets

    @ViewBuilder private func sheet(_ item: Editing) -> some View {
        let plan = Binding(get: { store.plan ?? .example }, set: { store.plan = $0 })
        Group {
            switch item {
            case .run(let i): RunsEditor(plan: plan, selected: i)
            case .station(let kind): StationEditor(plan: plan, kind: kind)
            case .transitions: TransitionsEditor(plan: plan).presentationDetents([.medium])
            case .setup(let step): SetupView(steps: [step])
            case .install: InstallSheet().presentationDetents([.height(380)])
            }
        }
        .environmentObject(store)
        .foregroundStyle(.white)
        .tint(RaceStyle.first)
        .presentationDragIndicator(.visible)
        .presentationBackground(.black)
    }

    #if DEBUG
    /// HYROX_OPEN=row, run or between opens that editor.
    private func openForScreenshots() {
        guard let name = ProcessInfo.processInfo.environment["HYROX_OPEN"] else { return }
        if name == "run" { editing = .run(0) }
        if name == "between" { editing = .transitions }
        if let kind = StationKind.allCases.first(where: { "\($0)" == name }) { editing = .station(kind) }
    }
    #endif
}

private extension View {
    func bottomBar() -> some View {
        padding(.horizontal, 20).padding(.vertical, 10).frame(maxWidth: .infinity).background(Color.black)
    }
}

private struct PlainRow: View {
    let symbol: String
    let name: String
    let seconds: Int

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: symbol).frame(width: 36)
            Text(name)
            Spacer()
            Text(ProgressFormatting.clock(seconds)).monospacedDigit()
        }
        .font(.body.weight(.medium))
        .foregroundStyle(RaceStyle.run)
        .padding(.horizontal, 16)
        .frame(minHeight: 46)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

private struct StationRow: View {
    let plan: RacePlan
    let kind: StationKind

    private var turns: [Turn] { plan[kind].turns }

    /// "Alex 5 m, Ty 5 m, repeat" when the pieces are too small to label on the bar.
    private var pattern: String? {
        guard plan.division.isPair, turns.count > 6 else { return nil }
        let body = turns.dropLast()
        let alternates = body.indices.dropFirst(2).allSatisfy {
            turns[$0].who == turns[$0 - 2].who && turns[$0].amount == turns[$0 - 2].amount
        }
        guard alternates else { return nil }
        return turns.prefix(2).map(phrase).joined(separator: ", ") + ", repeat"
    }

    private func phrase(_ turn: Turn) -> String {
        let amount = kind.spokenAmount(turn.amount)
        return plan.division.isPair ? "\(plan.athletes[turn.who].name) \(amount)" : amount
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 14) {
                Image(systemName: kind.symbol)
                    .font(.system(size: 22, weight: .semibold))
                    .frame(width: 36)
                VStack(alignment: .leading, spacing: 0) {
                    Text(kind.name)
                        .font(.race(28))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text([kind.work, plan.division.load(kind)].compactMap { $0 }.joined(separator: ", "))
                        .font(.subheadline).foregroundStyle(.white.opacity(0.7))
                }
                Spacer(minLength: 4)
                Text(ProgressFormatting.clock(plan[kind].seconds))
                    .font(.title3.weight(.bold))
                    .monospacedDigit()
            }
            SplitBar(turns: turns, kind: kind)
                .frame(height: 34)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            if let pattern {
                Text(pattern)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.75))
            }
        }
        .padding(16)
        .background(Color.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(kind.name), \(ProgressFormatting.clock(plan[kind].seconds)). \(pattern ?? turns.map(phrase).joined(separator: ", "))")
        .accessibilityAddTraits(.isButton)
    }
}

private struct InstallSheet: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text("On your iPhone").font(.race(34))
            step("applewatch", "Open the Watch app")
            step("arrow.down", "Scroll to Available Apps")
            step("plus", "Tap Install by HyroxPace")
            Spacer(minLength: 0)
        }
        .padding(28)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func step(_ symbol: String, _ text: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.black)
                .frame(width: 48, height: 48)
                .background(RaceStyle.first, in: Circle())
            Text(text).font(.title3.weight(.semibold))
        }
    }
}
