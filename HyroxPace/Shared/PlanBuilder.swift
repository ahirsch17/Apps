import Foundation

/// Turns a division, a goal and what each person is good at into a full plan that adds up to the goal.
enum PlanBuilder {
    // MARK: - What real finishers do

    /// Average splits of everyone who finished near one time, in seconds.
    struct Splits {
        var runs: Double
        var stations: [Double]
        var transitions: Double
        var finish: Double { runs + stations.reduce(0, +) + transitions }

        init(_ runs: Double, _ stations: [Double], _ transitions: Double) {
            self.runs = runs
            self.stations = stations
            self.transitions = transitions
        }

        func scaled(by k: Double) -> Splits { Splits(runs * k, stations.map { $0 * k }, transitions * k) }
    }

    /// Averages from 702,095 results in the 2025/26 season: userivo.app/guides/hyrox-splits and /hyrox-doubles.
    /// Each row is one finish-time bracket: eight runs, eight stations in order, time between stations.
    private static func table(_ division: Division) -> [Splits] {
        switch (division.isPair, division.field, division.isPro) {
        case (false, .men, false): return [
            Splits(1733, [245, 132, 187, 182, 251, 91, 185, 238], 277),
            Splits(1976, [256, 152, 226, 234, 267, 105, 234, 302], 328),
            Splits(2235, [266, 171, 264, 287, 281, 121, 280, 370], 391),
            Splits(2491, [276, 191, 303, 340, 295, 136, 325, 442], 463),
            Splits(2743, [285, 212, 342, 391, 308, 151, 371, 521], 537),
            Splits(2998, [293, 234, 380, 443, 321, 164, 414, 598], 612),
            Splits(3270, [300, 256, 414, 492, 333, 177, 460, 671], 682),
        ]
        case (false, .men, true): return [
            Splits(1704, [234, 160, 212, 164, 241, 90, 184, 245], 265),
            Splits(1904, [247, 197, 273, 206, 259, 108, 238, 324], 315),
            Splits(2129, [256, 228, 334, 253, 272, 129, 291, 401], 370),
            Splits(2356, [264, 260, 397, 298, 284, 150, 339, 475], 436),
        ]
        case (false, _, false): return [
            Splits(1878, [276, 120, 216, 226, 281, 98, 186, 232], 296),
            Splits(2157, [291, 140, 261, 271, 299, 113, 221, 280], 351),
            Splits(2432, [303, 156, 299, 327, 314, 127, 262, 336], 415),
            Splits(2709, [315, 173, 338, 387, 328, 140, 299, 395], 480),
            Splits(2837, [321, 181, 358, 417, 335, 147, 322, 428], 514),
            Splits(3095, [332, 199, 401, 480, 348, 159, 363, 501], 583),
            Splits(3366, [341, 217, 437, 545, 362, 170, 410, 568], 642),
        ]
        case (false, _, true): return [
            Splits(1833, [265, 168, 233, 203, 272, 105, 197, 238], 288),
            Splits(2073, [279, 202, 283, 245, 290, 127, 245, 297], 332),
            Splits(2314, [290, 233, 334, 294, 303, 151, 292, 360], 392),
            Splits(2545, [301, 267, 386, 345, 315, 175, 337, 430], 458),
        ]
        case (true, .men, false): return [
            Splits(2036, [232, 102, 172, 157, 253, 90, 177, 238], 322),
            Splits(2399, [242, 110, 195, 185, 267, 99, 208, 264], 393),
            Splits(2747, [252, 122, 221, 214, 282, 108, 237, 295], 477),
            Splits(3094, [262, 135, 245, 241, 296, 116, 266, 328], 575),
        ]
        case (true, .women, false): return [
            Splits(2400, [272, 101, 216, 204, 292, 99, 185, 234], 378),
            Splits(2757, [284, 109, 241, 239, 306, 109, 213, 256], 449),
            Splits(3095, [296, 120, 271, 278, 320, 118, 242, 286], 530),
            Splits(3453, [306, 130, 297, 317, 334, 125, 270, 318], 607),
        ]
        case (true, .mixed, _): return [
            Splits(2377, [251, 124, 214, 187, 274, 103, 210, 252], 380),
            Splits(2721, [262, 137, 243, 217, 288, 111, 244, 286], 452),
            Splits(3054, [273, 152, 273, 248, 302, 120, 278, 328], 532),
            Splits(3396, [282, 167, 300, 281, 315, 127, 311, 375], 609),
        ]
        // Nobody publishes pro doubles splits. These start from open doubles and move by as much as
        // pro singles differ from open singles at the same finish time.
        case (true, .men, true):
            return table(Division(pair: true, field: .men)).map {
                adjusted($0, runs: 0.946, stations: [0.957, 1.36, 1.31, 0.876, 0.963, 1.10, 1.04, 1.07], transitions: 0.942)
            }
        case (true, .women, true):
            return table(Division(pair: true, field: .women)).map {
                adjusted($0, runs: 0.951, stations: [0.957, 1.49, 1.12, 0.899, 0.965, 1.19, 1.11, 1.07], transitions: 0.945)
            }
        }
    }

    private static func adjusted(_ s: Splits, runs: Double, stations: [Double], transitions: Double) -> Splits {
        let moved = Splits(s.runs * runs, zip(s.stations, stations).map(*), s.transitions * transitions)
        return moved.scaled(by: s.finish / moved.finish)
    }

    /// What people who finish at this time usually do. Between brackets it blends; past the ends it scales.
    static func typical(_ division: Division, finish: Int) -> Splits {
        let rows = table(division)
        let goal = Double(finish)
        guard let upper = rows.firstIndex(where: { $0.finish >= goal }) else {
            return rows.last!.scaled(by: goal / rows.last!.finish)
        }
        guard upper > 0 else { return rows[0].scaled(by: goal / rows[0].finish) }
        let (a, b) = (rows[upper - 1], rows[upper])
        let t = (goal - a.finish) / (b.finish - a.finish)
        return Splits(
            a.runs + (b.runs - a.runs) * t,
            zip(a.stations, b.stations).map { $0 + ($1 - $0) * t },
            a.transitions + (b.transitions - a.transitions) * t
        )
    }

    // MARK: - Building

    static let slowestGoal = 150 * 60

    /// In mixed the weights are the men's open ones, so he starts out taking more of the heavy stations.
    static func startingAthletes(_ division: Division, names: [String] = []) -> [Athlete] {
        let fallback = division.isPair ? (division.field == .mixed ? ["Her", "Him"] : ["You", "Partner"]) : ["You"]
        var people = fallback.enumerated().map { i, name in
            Athlete(name: names.indices.contains(i) ? names[i] : name)
        }
        if division.field == .mixed {
            for kind in [StationKind.push, .pull, .farmers, .lunges] { people[1][kind] = .strong }
        }
        return people
    }

    /// Keeps what they typed and rated when they switch races, and fills in the rest.
    static func carryOver(_ people: [Athlete], from old: Division, to new: Division) -> [Athlete] {
        let before = startingAthletes(old)
        var after = startingAthletes(new)
        for i in after.indices where people.indices.contains(i) {
            if people[i].name != before[i].name, !people[i].name.isEmpty { after[i].name = people[i].name }
            if people[i].running != before[i].running || people[i].stations != before[i].stations {
                after[i].running = people[i].running
                after[i].stations = people[i].stations
            }
        }
        return after
    }

    static func plan(_ division: Division, athletes: [Athlete], goal: Int) -> RacePlan {
        var plan = RacePlan(
            division: division, athletes: athletes, goal: goal,
            runs: Array(repeating: 300, count: 8),
            stations: StationKind.allCases.map { StationPlan(seconds: 60, turns: [Turn(who: 0, amount: $0.total)]) },
            transitions: 300
        )
        suggestTurns(&plan)
        fit(&plan)
        return plan
    }

    /// A new race, new strengths or a new goal. Whatever was set by hand stays, unless it no longer makes sense.
    static func rebuilt(_ old: RacePlan, division: Division, athletes: [Athlete], goal: Int) -> RacePlan {
        var plan = old
        if division != old.division {
            plan.runsAreMine = false
            plan.transitionsAreMine = false
            for i in plan.stations.indices {
                plan.stations[i].timeIsMine = false
                if division.isPair != old.division.isPair { plan.stations[i].turnsAreMine = false }
            }
        }
        plan.division = division
        plan.athletes = athletes
        plan.goal = goal
        suggestTurns(&plan)
        fit(&plan)
        return plan
    }

    // MARK: - Times

    /// Sets every time that wasn't set by hand so the race adds up to the goal.
    /// A strength makes its station quicker than usual and a weak spot slower; the goal never moves.
    static func fit(_ plan: inout RacePlan) {
        let division = plan.division
        let usual = typical(division, finish: plan.goal)
        let kinds = StationKind.allCases

        var parts: [(usual: Double, floor: Double)] = []
        if !plan.runsAreMine {
            // Partners have to run together, so the slower runner sets the pace.
            let pace = plan.athletes.map(\.running.rawValue).min().flatMap(Level.init) ?? .okay
            parts.append((usual.runs * [1.04, 1, 0.96][pace.rawValue], Double(division.fastestRun * 8)))
        }
        for kind in kinds where !plan[kind].timeIsMine {
            let share = plan.share(kind)
            let effect = plan.athletes.enumerated().reduce(0.0) { sum, person in
                let part = person.offset == 0 ? share : 1 - share
                return sum + part * [1.07, 1, 0.93][person.element[kind].rawValue]
            }
            parts.append((usual.stations[kind.rawValue] * effect, Double(division.fastest(kind))))
        }
        if !plan.transitionsAreMine {
            parts.append((usual.transitions, Double(division.fastestTransitions)))
        }

        let mine = (plan.runsAreMine ? plan.runs.reduce(0, +) : 0)
            + plan.stations.filter(\.timeIsMine).reduce(0) { $0 + $1.seconds }
            + (plan.transitionsAreMine ? plan.transitions : 0)
        let target = Double(plan.goal - mine)
        var (low, high) = (0.0, 20.0)
        for _ in 0..<60 {
            let k = (low + high) / 2
            if parts.reduce(0, { $0 + max($1.floor, $1.usual * k) }) > target { high = k } else { low = k }
        }
        var times = parts.map { max($0.floor, $0.usual * low) }[...]

        let runTotal = plan.runsAreMine ? nil : times.popFirst()
        for kind in kinds where !plan[kind].timeIsMine {
            // Rounded to 5 seconds. Whatever that leaves over goes to the runs.
            let exact = times.popFirst()!
            plan[kind].seconds = max(division.fastest(kind), Int((exact / 5).rounded()) * 5)
        }
        if let rest = times.popFirst() { plan.transitions = Int(rest.rounded()) }

        if runTotal != nil {
            let left = plan.goal - plan.transitions - plan.stations.reduce(0) { $0 + $1.seconds }
            setRuns(&plan, total: max(left, division.fastestRun * 8))
        } else if !plan.transitionsAreMine {
            plan.transitions = max(division.fastestTransitions, plan.transitions + plan.goal - plan.finish)
        } else if let kind = kinds.last(where: { !plan[$0].timeIsMine }) {
            plan[kind].seconds = max(division.fastest(kind), plan[kind].seconds + plan.goal - plan.finish)
        }
    }

    /// Seven level runs, then a slower one: run 8 comes after the lunges, and it's slower for almost everyone.
    private static func setRuns(_ plan: inout RacePlan, total: Int) {
        let level = max(plan.division.fastestRun, Int(Double(total) / 8.08))
        plan.runs = Array(repeating: level, count: 7) + [max(plan.division.fastestRun, total - level * 7)]
    }

    /// True when something the app is allowed to move could bring the plan back to the goal.
    static func canFit(_ plan: RacePlan) -> Bool {
        var fitted = plan
        fit(&fitted)
        return abs(fitted.finish - plan.goal) < abs(plan.finish - plan.goal)
    }

    // MARK: - Who does what

    private static func suggestTurns(_ plan: inout RacePlan) {
        var starter = 0
        for kind in StationKind.allCases {
            if !plan[kind].turnsAreMine {
                plan[kind].turns = suggestedTurns(kind, plan: plan, starter: starter)
            }
            // Whoever finished the last station rests first at the next one.
            if plan.division.isPair, let last = plan[kind].turns.last { starter = 1 - last.who }
        }
    }

    static func suggestedShare(_ kind: StationKind, _ athletes: [Athlete]) -> Double {
        guard athletes.count == 2 else { return 1 }
        let lead = athletes[0][kind].rawValue - athletes[1][kind].rawValue
        return 0.5 + (lead == 0 ? 0 : abs(lead) == 1 ? 0.1 : 0.22) * (lead > 0 ? 1 : -1)
    }

    static func suggestedTurns(_ kind: StationKind, plan: RacePlan, starter: Int? = nil) -> [Turn] {
        let people = plan.athletes
        guard plan.division.isPair, people.count == 2 else {
            let sets: Int
            switch kind {
            case .push, .pull: sets = 4
            case .wallBalls: sets = [6, 4, 2][people[0][kind].rawValue]
            default: sets = 1
            }
            return turns(kind, share: 1, count: sets, starter: 0, pair: false)
        }
        let share = suggestedShare(kind, people)
        var count: Int
        switch kind {
        case .farmers: count = 2
        case .burpees: count = 8
        default: count = 4
        }
        // Shorter turns when it's a weak spot for someone.
        if people.contains(where: { $0[kind] == .weak }) { count += 2 }
        let first = share > 0.5 ? 0 : share < 0.5 ? 1 : (starter ?? plan[kind].turns.first?.who ?? 0)
        return turns(kind, share: share, count: count, starter: first)
    }

    /// `count` turns that swap back and forth and add up to the whole station.
    static func turns(_ kind: StationKind, share: Double, count: Int, starter: Int, pair: Bool = true) -> [Turn] {
        let count = min(max(1, count), kind.maxTurns)
        guard pair else { return even(kind.total, count, kind).map { Turn(who: 0, amount: $0) } }
        guard count > 1 else { return [Turn(who: starter, amount: kind.total)] }

        let turnsOfFirst = (0..<count).filter { ($0 + starter) % 2 == 0 }.count
        let turnsOfSecond = count - turnsOfFirst
        // Round numbers if everyone still gets a turn that way, finer ones if not.
        let step = [kind.roundStep, kind.step].first {
            Int((kind.total / $0).rounded()) >= count
        } ?? kind.step
        let units = Int((kind.total / step).rounded())
        let first = min(max(Int((share * Double(units)).rounded()), turnsOfFirst), units - turnsOfSecond)
        var piles = [
            spread(first, turnsOfFirst).map { Double($0) * step },
            spread(units - first, turnsOfSecond).map { Double($0) * step },
        ]
        return (0..<count).map { i in
            let who = (i + starter) % 2
            return Turn(who: who, amount: piles[who].removeFirst())
        }
    }

    private static func even(_ total: Double, _ count: Int, _ kind: StationKind) -> [Double] {
        let step = Int((total / kind.roundStep).rounded()) >= count ? kind.roundStep : kind.step
        return spread(Int((total / step).rounded()), count).map { Double($0) * step }
    }

    /// 10 over 4 turns is 3, 3, 2, 2: the bigger ones while you're fresh.
    private static func spread(_ units: Int, _ count: Int) -> [Int] {
        (0..<count).map { units / count + ($0 < units % count ? 1 : 0) }
    }
}
