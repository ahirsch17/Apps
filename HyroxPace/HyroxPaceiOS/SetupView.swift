import SwiftUI

enum SetupStep: Int, CaseIterable, Identifiable {
    case race, people, goal
    var id: Int { rawValue }
}

/// Which race, who's in it, what time. All three the first time, or one at a time from the plan.
struct SetupView: View {
    let steps: [SetupStep]
    @EnvironmentObject private var store: PlanStore
    @Environment(\.dismiss) private var dismiss
    @State private var index = 0
    @State private var division = Division(pair: true, field: .mixed)
    @State private var athletes = PlanBuilder.startingAthletes(Division(pair: true, field: .mixed))
    @State private var goal = Division(pair: true, field: .mixed).middleFinish
    @State private var goalTouched = false
    @State private var showLegal = false
    @FocusState private var typing: Int?
    @Environment(\.dynamicTypeSize) private var textSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var step: SetupStep { steps[index] }
    private var isLast: Bool { index == steps.count - 1 }

    var body: some View {
        VStack(spacing: 0) {
            if steps.count > 1 { progress }
            ScrollView {
                Group {
                    switch step {
                    case .race: race
                    case .people: people
                    case .goal: goalStep
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, steps.count > 1 ? 12 : 28)
                .padding(.bottom, 36)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)

            BigButton(title: !isLast ? "Next" : steps.count > 1 ? "Build my plan" : "Done", action: forward)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
        }
        .foregroundStyle(.white)
        .background(Color.black.ignoresSafeArea())
        .onAppear(perform: load)
        .sheet(isPresented: $showLegal) { PaceLegalView() }
    }

    private var progress: some View {
        HStack(spacing: 12) {
            if index > 0 {
                Button { withAnimation { index -= 1 } } label: {
                    Image(systemName: "chevron.left").font(.headline).frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Back")
            }
            ForEach(steps.indices, id: \.self) { i in
                RoundedRectangle(cornerRadius: 3)
                    .fill(i <= index ? RaceStyle.first : .raised)
                    .frame(height: 6)
            }
            .accessibilityHidden(true)
        }
        .frame(height: 44)
        .padding(.horizontal, 20)
    }

    private func title(_ text: String) -> some View {
        Text(text).font(.race(44)).accessibilityAddTraits(.isHeader)
    }

    // MARK: - Race

    private var race: some View {
        VStack(alignment: .leading, spacing: 10) {
            if steps.count > 1 { Wordmark(height: 32).padding(.bottom, 14) }
            title("Which race?").padding(.bottom, 6)
            Text(PaceLegal.independence).font(.subheadline).foregroundStyle(.white.opacity(0.72)).fixedSize(horizontal: false, vertical: true)
            Button("Terms & Privacy") { showLegal = true }.font(.subheadline.weight(.semibold))
            Choice(options: [(false, "Solo", RaceStyle.first), (true, "Doubles", RaceStyle.first)],
                   selection: Binding(get: { division.isPair }, set: { change(pair: $0) }))
            Choice(options: fields.map { ($0, name($0), RaceStyle.first) },
                   selection: Binding(get: { division.field }, set: { change(field: $0) }))
            if division.field != .mixed {
                Choice(options: [(false, "Open", RaceStyle.first), (true, "Pro", RaceStyle.first)],
                       selection: Binding(get: { division.isPro }, set: { change(pro: $0) }))
            }
            VStack(spacing: 0) {
                ForEach(StationKind.allCases) { kind in
                    HStack(spacing: 12) {
                        Image(systemName: kind.symbol).dynamicTypeSize(...DynamicTypeSize.xxLarge).frame(width: 30).accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(kind.name).font(.body.weight(.semibold))
                            Text(kind == .wallBalls ? "\(kind.work), \(division.wallBallTarget)" : kind.work)
                                .font(.footnote).foregroundStyle(.white.opacity(0.65))
                                .lineLimit(1).minimumScaleFactor(0.8)
                        }
                        Spacer(minLength: 4)
                        if let kilos = division.load(kind), let pounds = division.loadInPounds(kind) {
                            VStack(alignment: .trailing, spacing: 0) {
                                Text(kilos).font(.race(24)).foregroundStyle(RaceStyle.first)
                                    .contentTransition(.numericText())
                                Text(pounds).font(.footnote).foregroundStyle(.white.opacity(0.65))
                            }
                            .monospacedDigit()
                        }
                    }
                    .frame(minHeight: 52)
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.top, 10)
            Text("1K run before each one. Sled weights include the sled.")
                .font(.footnote).foregroundStyle(.white.opacity(0.65))
            if steps.count > 1 {
                TextButton(title: "Look at an example plan") { store.plan = .example }
            }
        }
        .animation(reduceMotion ? nil : .snappy, value: division)
    }

    private var fields: [Field] { division.isPair ? [.women, .men, .mixed] : [.women, .men] }

    private func name(_ field: Field) -> String {
        switch field {
        case .women: return "Women"
        case .men: return "Men"
        case .mixed: return "Mixed"
        }
    }

    private func change(pair: Bool? = nil, field: Field? = nil, pro: Bool? = nil) {
        let new = Division(pair: pair ?? division.isPair, field: field ?? division.field, pro: pro ?? division.isPro)
        athletes = PlanBuilder.carryOver(athletes, from: division, to: new)
        division = new
        goal = goalTouched ? max(goal, new.fastestFinish) : new.middleFinish
    }

    // MARK: - People

    private var people: some View {
        VStack(alignment: .leading, spacing: 18) {
            title(division.isPair ? "Who's racing?" : "What are you good at?")
            nameFields
            legend
            VStack(spacing: 4) {
                strengthRow("Running", "figure.run", \.running)
                ForEach(StationKind.allCases) { kind in
                    strengthRow(kind.name, kind.symbol, \.[kind])
                }
            }
        }
    }

    @ViewBuilder private var nameFields: some View {
        let fields = ForEach(athletes.indices, id: \.self) { i in
            nameField(i)
        }
        if textSize.isAccessibilitySize {
            VStack(spacing: 10) { fields }
        } else {
            HStack(spacing: 10) { fields }
        }
    }

    private func nameField(_ i: Int) -> some View {
        let fallback = PlanBuilder.startingAthletes(division)[i].name
        return TextField("Name", text: $athletes[i].name, prompt: Text(fallback).foregroundStyle(.black.opacity(0.5)))
            .font(.race(26))
            .foregroundStyle(.black)
            .tint(.black)
            .multilineTextAlignment(textSize.isAccessibilitySize || i == 0 ? .leading : .trailing)
            .textInputAutocapitalization(.words)
            .autocorrectionDisabled()
            .submitLabel(.done)
            .focused($typing, equals: i)
            .padding(.horizontal, 14)
            .frame(minHeight: 54)
            .background(RaceStyle.color(for: i), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .onChange(of: typing) { _, now in
                // Nobody wants to delete "You" before typing a name.
                if now == i, athletes[i].name == fallback { athletes[i].name = "" }
                if now != i, athletes[i].name.isEmpty { athletes[i].name = fallback }
            }
            .onChange(of: athletes[i].name) { _, new in
                if new.count > 12 { athletes[i].name = String(new.prefix(12)) }
            }
    }

    private var legend: some View {
        let items = ForEach([Level.weak, .okay, .strong], id: \.self) { level in
            HStack(spacing: 7) {
                LevelBars(level: level, color: .white)
                Text(level.word).fixedSize(horizontal: false, vertical: true)
            }
        }
        return Group {
            if textSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8) { items }
            } else {
                HStack(spacing: 18) { items }
            }
        }
        .font(.footnote.weight(.semibold))
        .frame(maxWidth: .infinity, alignment: textSize.isAccessibilitySize ? .leading : .center)
        .accessibilityHidden(true)
    }

    private func strengthRow(_ name: String, _ symbol: String, _ level: WritableKeyPath<Athlete, Level>) -> some View {
        HStack(spacing: 8) {
            if division.isPair { levelButton(0, name, level) }
            HStack(spacing: 10) {
                Image(systemName: symbol).dynamicTypeSize(...DynamicTypeSize.xxLarge).frame(width: 26).accessibilityHidden(true)
                Text(name).lineLimit(textSize.isAccessibilitySize ? 3 : 1).minimumScaleFactor(0.8)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(.body.weight(.semibold))
            .frame(maxWidth: .infinity, alignment: division.isPair ? .center : .leading)
            levelButton(division.isPair ? 1 : 0, name, level)
        }
        .frame(minHeight: 50)
    }

    private func levelButton(_ i: Int, _ name: String, _ level: WritableKeyPath<Athlete, Level>) -> some View {
        Button { athletes[i][keyPath: level] = athletes[i][keyPath: level].next } label: {
            LevelBars(level: athletes[i][keyPath: level], color: RaceStyle.color(for: i))
                .frame(width: 58, height: 46)
                .background(Color.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: athletes[i][keyPath: level])
        .accessibilityLabel("\(athletes[i].name), \(name)")
        .accessibilityValue(athletes[i][keyPath: level].word)
    }

    // MARK: - Goal

    private var goalStep: some View {
        let plan = PlanBuilder.plan(division, athletes: athletes, goal: goal)
        return VStack(alignment: .leading, spacing: 18) {
            title("Goal time")
            Text(ProgressFormatting.clock(goal))
                .font(.race(104)).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.6)
                .foregroundStyle(RaceStyle.first)
                .contentTransition(.numericText())
            TimeSlider(
                seconds: Binding(get: { goal }, set: { goal = $0; goalTouched = true }),
                fastest: division.fastestFinish, slowest: PlanBuilder.slowestGoal, step: 60
            )
            Nudge(label: "Fine tune", value: "10 s", canLower: goal > division.fastestFinish, canRaise: goal < PlanBuilder.slowestGoal) {
                goal = min(max(goal + $0 * 10, division.fastestFinish), PlanBuilder.slowestGoal)
                goalTouched = true
            }
            CourseStrip(plan: plan).padding(.top, 6)
            HStack(alignment: .top) {
                fact("Each 1K", ProgressFormatting.clock(plan.runs[0]), "\(ProgressFormatting.perMile(plan.runs[0])) a mile")
                fact("Stations", ProgressFormatting.clock(plan.stations.reduce(0) { $0 + $1.seconds }), "all eight")
                fact("Between", ProgressFormatting.clock(plan.transitions), "getting in and out")
            }
        }
    }

    private func fact(_ label: String, _ value: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label).font(.footnote.weight(.semibold))
            Text(value).font(.race(32)).monospacedDigit().contentTransition(.numericText())
                .lineLimit(1).minimumScaleFactor(0.6)
            Text(detail).font(.footnote).foregroundStyle(.white.opacity(0.65))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Moving along

    private func load() {
        #if DEBUG
        if let i = ProcessInfo.processInfo.environment["HYROX_STEP"].flatMap(Int.init), steps.indices.contains(i) { index = i }
        #endif
        guard let plan = store.plan else { return }
        division = plan.division
        athletes = plan.athletes
        goal = plan.goal
        goalTouched = true
    }

    private func forward() {
        typing = nil
        let defaults = PlanBuilder.startingAthletes(division)
        for i in athletes.indices {
            let name = athletes[i].name.trimmingCharacters(in: .whitespaces)
            athletes[i].name = name.isEmpty ? defaults[i].name : name
        }
        guard isLast else { return withAnimation { index += 1 } }
        if let old = store.plan {
            store.plan = PlanBuilder.rebuilt(old, division: division, athletes: athletes, goal: goal)
            dismiss()
        } else {
            store.plan = PlanBuilder.plan(division, athletes: athletes, goal: goal)
        }
    }
}

extension Level {
    var word: String {
        switch self {
        case .weak: return "Weak spot"
        case .okay: return "Okay"
        case .strong: return "Strong"
        }
    }
}

/// One, two or three bars, like signal strength.
struct LevelBars: View {
    let level: Level
    let color: Color

    var body: some View {
        HStack(alignment: .bottom, spacing: 3) {
            ForEach(0..<3, id: \.self) { i in
                RoundedRectangle(cornerRadius: 2)
                    .fill(i <= level.rawValue ? color : .raised)
                    .frame(width: 7, height: 9 + CGFloat(i) * 6)
            }
        }
    }
}
