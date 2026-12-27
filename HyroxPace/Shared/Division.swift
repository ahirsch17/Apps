import Foundation

/// The eight stations, in race order. The work is the same in every division; only the weights change.
enum StationKind: Int, CaseIterable, Codable, Identifiable {
    case ski, push, pull, burpees, row, farmers, lunges, wallBalls

    var id: Int { rawValue }

    var name: String {
        switch self {
        case .ski: return "Ski Erg"
        case .push: return "Sled Push"
        case .pull: return "Sled Pull"
        case .burpees: return "Burpee Broad Jumps"
        case .row: return "Row"
        case .farmers: return "Farmers Carry"
        case .lunges: return "Lunges"
        case .wallBalls: return "Wall Balls"
        }
    }

    /// Short enough for a watch.
    var shortName: String {
        switch self {
        case .ski: return "Ski"
        case .push: return "Push"
        case .pull: return "Pull"
        case .burpees: return "BBJ"
        case .farmers: return "Farmers"
        default: return name
        }
    }

    var symbol: String {
        switch self {
        case .ski: return "figure.skiing.crosscountry"
        case .push: return "arrow.right.to.line"
        case .pull: return "arrow.left.to.line"
        case .burpees: return "figure.jumprope"
        case .row: return "figure.rower"
        case .farmers: return "dumbbell.fill"
        case .lunges: return "figure.strengthtraining.functional"
        case .wallBalls: return "basketball.fill"
        }
    }

    /// Sleds are counted in 12.5 m lengths, because that's where they turn around.
    var unit: WorkUnit {
        switch self {
        case .push, .pull: return .lengths
        case .wallBalls: return .reps
        default: return .meters
        }
    }

    var total: Double {
        switch self {
        case .ski, .row: return 1000
        case .push, .pull: return 4
        case .burpees: return 80
        case .farmers: return 200
        case .lunges, .wallBalls: return 100
        }
    }

    /// The smallest amount a handoff can move by.
    var step: Double {
        switch self {
        case .ski, .row: return 25
        case .push, .pull: return 0.25
        case .burpees, .farmers: return 5
        case .lunges, .wallBalls: return 1
        }
    }

    /// The rounder number suggested turns use when they can.
    var roundStep: Double {
        switch self {
        case .ski, .row: return 50
        case .farmers: return 10
        case .lunges, .wallBalls: return 5
        default: return step
        }
    }

    var maxTurns: Int {
        switch self {
        case .push, .pull: return 12
        case .burpees: return 16
        default: return 20
        }
    }

    /// The one rule worth knowing before you plan a handoff here. From the 2026/27 doubles rulebook.
    var pairRule: String {
        switch self {
        case .ski, .row: return "Switch as often as you like. One works, one rests."
        case .push: return "The whole sled has to cross the line before you turn it."
        case .pull: return "The resting partner can't touch the rope."
        case .burpees: return "Whoever goes first starts with a burpee, not a jump."
        case .farmers: return "Pass the kettlebells sideways or back, never forward."
        case .lunges: return "Pass the bag sideways or back, never forward."
        case .wallBalls: return "Hand the ball over or let it drop. Catching your partner's throw is a no rep."
        }
    }
}

enum Field: String, Codable, CaseIterable {
    case women, men, mixed
}

/// Who's racing and how heavy it is. Solo has no mixed, and mixed has no pro.
struct Division: Codable, Hashable {
    private(set) var isPair: Bool
    private(set) var field: Field
    private(set) var isPro: Bool

    init(pair: Bool, field: Field, pro: Bool = false) {
        isPair = pair
        self.field = !pair && field == .mixed ? .women : field
        isPro = pro && self.field != .mixed
    }

    static let all: [Division] = [
        Division(pair: false, field: .women), Division(pair: false, field: .women, pro: true),
        Division(pair: false, field: .men), Division(pair: false, field: .men, pro: true),
        Division(pair: true, field: .women), Division(pair: true, field: .women, pro: true),
        Division(pair: true, field: .men), Division(pair: true, field: .men, pro: true),
        Division(pair: true, field: .mixed),
    ]

    var name: String {
        let who = field == .mixed ? "Mixed" : field == .women ? "Women's" : "Men's"
        return [who, isPro ? "pro" : nil, isPair ? "doubles" : "singles"].compactMap { $0 }.joined(separator: " ")
    }

    /// 0 light, 1 middle, 2 heavy. Women's pro, men's open and mixed all use the middle weights.
    private var tier: Int {
        switch field {
        case .women: return isPro ? 1 : 0
        case .men: return isPro ? 2 : 1
        case .mixed: return 1
        }
    }

    /// Kilograms, 2026/27 rulebook. Sleds include the sled. Farmers is each hand.
    func kilos(_ kind: StationKind) -> Int? {
        switch kind {
        case .push: return [102, 152, 202][tier]
        case .pull: return [78, 103, 153][tier]
        case .farmers: return [16, 24, 32][tier]
        case .lunges: return [10, 20, 30][tier]
        case .wallBalls: return [4, 6, 9][tier]
        case .ski, .burpees, .row: return nil
        }
    }

    func load(_ kind: StationKind) -> String? {
        guard let kilos = kilos(kind) else { return nil }
        return kind == .farmers ? "2 × \(kilos) kg" : "\(kilos) kg"
    }

    func loadInPounds(_ kind: StationKind) -> String? {
        guard let kilos = kilos(kind) else { return nil }
        let pounds = Int((Double(kilos) * 2.20462).rounded())
        return kind == .farmers ? "2 × \(pounds) lb" : "\(pounds) lb"
    }

    var wallBallTarget: String {
        switch field {
        case .women: return "2.70 m target"
        case .men: return "3.00 m target"
        case .mixed: return "2.70 and 3.00 m targets"
        }
    }

    // MARK: - Fastest ever

    /// Seconds. The fastest published split in this division, so nobody can plan something no one has done.
    /// A run is the best eight-run average. From hybridracedata.com/hyrox-world-records, December 27, 2026.
    private var fastest: (run: Int, stations: [Int], finish: Int) {
        switch (isPair, field, isPro) {
        case (false, .men, false): return (178, [188, 60, 106, 95, 198, 46, 94, 152], 3038)
        case (false, .men, true): return (177, [191, 73, 136, 93, 213, 49, 94, 161], 3119)
        case (false, _, false): return (201, [215, 64, 123, 120, 225, 50, 89, 123], 3413)
        case (false, _, true): return (195, [228, 80, 156, 126, 237, 54, 100, 171], 3265)
        case (true, .men, false): return (182, [171, 44, 72, 70, 182, 35, 72, 135], 2877)
        case (true, .men, true): return (178, [181, 54, 82, 66, 196, 36, 76, 163], 2860)
        case (true, .women, false): return (206, [196, 47, 94, 88, 211, 38, 72, 105], 3201)
        case (true, .women, true): return (199, [203, 67, 107, 94, 226, 51, 89, 168], 3131)
        case (true, .mixed, _): return (185, [181, 53, 97, 72, 194, 38, 75, 136], 2964)
        }
    }

    var fastestRun: Int { fastest.run }
    var fastestFinish: Int { fastest.finish }
    var fastestTransitions: Int { 160 }
    func fastest(_ kind: StationKind) -> Int { fastest.stations[kind.rawValue] }

    /// Where the goal slider starts: close to the middle of the field.
    var middleFinish: Int {
        switch (isPair, field, isPro) {
        case (false, .men, false): return 90 * 60
        case (false, .men, true): return 80 * 60
        case (false, _, false): return 95 * 60
        case (false, _, true): return 85 * 60
        case (true, .men, false): return 75 * 60
        case (true, .men, true): return 70 * 60
        case (true, .women, false): return 90 * 60
        case (true, .women, true): return 80 * 60
        case (true, .mixed, _): return 85 * 60
        }
    }
}
