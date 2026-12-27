import Foundation

enum WorkUnit: Equatable {
    case meters, kilometers, reps, lengths
}

/// One person's go at a station. Racing solo, it's one set.
struct Turn: Codable, Equatable {
    var who: Int
    var amount: Double
}

enum Level: Int, Codable, CaseIterable {
    case weak, okay, strong

    var next: Level { Level(rawValue: (rawValue + 1) % 3)! }
}

struct Athlete: Codable, Equatable {
    var name: String
    var running: Level = .okay
    /// One level per station, in race order.
    var stations: [Level] = Array(repeating: .okay, count: StationKind.allCases.count)

    subscript(kind: StationKind) -> Level {
        get { stations[kind.rawValue] }
        set { stations[kind.rawValue] = newValue }
    }
}

struct StationPlan: Codable, Equatable {
    var seconds: Int
    var turns: [Turn]
    /// Set by hand, so a new goal or new strengths leave it alone.
    var timeIsMine = false
    var turnsAreMine = false
}

/// A whole race: who's in it, how long everything takes, and who does which part.
struct RacePlan: Codable, Equatable {
    var division: Division
    var athletes: [Athlete]
    var goal: Int
    var runs: [Int]
    var runsAreMine = false
    var stations: [StationPlan]
    /// All fifteen walks between runs and stations, added up.
    var transitions: Int
    var transitionsAreMine = false

    var finish: Int {
        runs.reduce(0, +) + stations.reduce(0) { $0 + $1.seconds } + transitions
    }

    subscript(kind: StationKind) -> StationPlan {
        get { stations[kind.rawValue] }
        set { stations[kind.rawValue] = newValue }
    }

    /// Getting off a run and into a station takes a little longer than leaving one.
    var afterRun: TimeInterval { Double(transitions) * 4 / 53 }
    var afterStation: TimeInterval { Double(transitions) * 3 / 53 }

    /// How much of a station the first athlete does, 0 to 1.
    func share(_ kind: StationKind) -> Double {
        self[kind].turns.filter { $0.who == 0 }.reduce(0) { $0 + $1.amount } / kind.total
    }

    /// Seconds of station work for one athlete.
    func workSeconds(_ who: Int) -> Int {
        let first = StationKind.allCases.reduce(0.0) { $0 + share($1) * Double(self[$1].seconds) }
        let all = stations.reduce(0) { $0 + $1.seconds }
        return who == 0 ? Int(first.rounded()) : all - Int(first.rounded())
    }

    /// The race in order: run, station, run, station.
    var legs: [Leg] {
        StationKind.allCases.flatMap { kind -> [Leg] in
            let i = kind.rawValue
            return [
                Leg(id: i * 2, kind: nil, seconds: runs[i], turns: []),
                Leg(id: i * 2 + 1, kind: kind, seconds: stations[i].seconds, turns: stations[i].turns),
            ]
        }
    }

    // MARK: - Saving

    private static let key = "plan.v1"

    static func saved(in defaults: UserDefaults = .standard) -> RacePlan? {
        defaults.data(forKey: key).flatMap(RacePlan.init(data:))
    }

    func save(in defaults: UserDefaults = .standard) {
        defaults.set(encoded, forKey: Self.key)
    }

    var encoded: Data { (try? JSONEncoder().encode(self)) ?? Data() }

    /// Refuses anything that isn't a complete race, so a bad message can't break the watch.
    init?(data: Data) {
        guard let plan = try? JSONDecoder().decode(RacePlan.self, from: data),
              plan.runs.count == 8, plan.stations.count == 8,
              plan.athletes.count == (plan.division.isPair ? 2 : 1),
              plan.athletes.allSatisfy({ $0.stations.count == 8 }),
              plan.runs.allSatisfy({ $0 > 0 }), plan.transitions > 0,
              zip(StationKind.allCases, plan.stations).allSatisfy({ kind, station in
                  station.seconds > 0 && !station.turns.isEmpty
                      && station.turns.allSatisfy { $0.amount > 0 && plan.athletes.indices.contains($0.who) }
                      && abs(station.turns.reduce(0) { $0 + $1.amount } - kind.total) < 0.001
              })
        else { return nil }
        self = plan
    }

    init(division: Division, athletes: [Athlete], goal: Int, runs: [Int], stations: [StationPlan], transitions: Int) {
        self.division = division
        self.athletes = athletes
        self.goal = goal
        self.runs = runs
        self.stations = stations
        self.transitions = transitions
    }
}

/// One run or one station, the way the race screen steps through them.
struct Leg: Equatable, Identifiable {
    let id: Int
    /// Nil for a run.
    let kind: StationKind?
    let seconds: Int
    let turns: [Turn]

    var isRun: Bool { kind == nil }
    var name: String { kind?.name ?? "Run 1K" }
    var shortName: String { kind?.shortName ?? "Run 1K" }
    var unit: WorkUnit { kind?.unit ?? .kilometers }
    var total: Double { kind?.total ?? 1 }

    func turnIndex(at progress: Double) -> Int {
        var end = 0.0
        for (i, turn) in turns.enumerated() {
            end += turn.amount
            if progress + 0.0001 < end { return i }
        }
        return max(0, turns.count - 1)
    }
}

extension RacePlan {
    /// Alex and Ty's mixed doubles race, the plan this app was first built around.
    static let example: RacePlan = {
        func turns(_ amounts: [Double], first: Int) -> [Turn] {
            amounts.enumerated().map { Turn(who: ($0.offset + first) % 2, amount: $0.element) }
        }
        func station(_ seconds: Int, _ amounts: [Double], first: Int) -> StationPlan {
            StationPlan(seconds: seconds, turns: turns(amounts, first: first), turnsAreMine: true)
        }
        var ty = Athlete(name: "Ty", stations: Array(repeating: .strong, count: 8))
        ty[.burpees] = .okay
        return RacePlan(
            division: Division(pair: true, field: .mixed),
            athletes: [Athlete(name: "Alex"), ty],
            goal: 4771,
            runs: Array(repeating: 317, count: 8),
            stations: [
                station(305, [275, 450, 275], first: 1),
                station(170, [0.5, 1, 0.75, 1.25, 0.5], first: 0),
                station(240, [0.75, 0.25, 0.75, 0.25, 0.75, 0.25, 0.75, 0.25], first: 1),
                station(290, Array(repeating: 5, count: 16), first: 0),
                station(270, [200, 400, 200, 200], first: 0),
                station(170, [70, 130], first: 0),
                station(285, [7, 10, 7, 10, 7, 10, 7, 10, 7, 10, 7, 8], first: 0),
                station(240, [20, 20, 20, 20, 20], first: 1),
            ],
            transitions: 265
        )
    }()
}

enum ProgressFormatting {
    /// A running count, for the watch.
    static func format(_ value: Double, unit: WorkUnit) -> String {
        switch unit {
        case .kilometers: return String(format: "%.2fK", value)
        case .meters: return "\(Int(value.rounded(.down)))m"
        case .reps: return "\(Int(value.rounded(.down)))"
        case .lengths: return String(format: "%.2fL", value)
        }
    }

    /// One turn, for the watch.
    static func amount(_ value: Double, unit: WorkUnit) -> String {
        switch unit {
        case .kilometers: return String(format: "%.2fK", value)
        case .meters: return "\(Int(value))m"
        case .reps: return "\(Int(value))"
        case .lengths: return String(format: "%gL", value)
        }
    }

    static func clock(_ seconds: Int) -> String {
        let total = max(0, seconds)
        let (h, m, s) = (total / 3600, (total % 3600) / 60, total % 60)
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
    }

    static func perMile(_ secondsPerKilometer: Int) -> String {
        clock(Int((Double(secondsPerKilometer) * 1.609344).rounded()))
    }
}
