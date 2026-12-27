import Foundation

/// A building that belongs to one place on the island and turns up nowhere else.
enum HarborFeature: String, CaseIterable {
    case appleTrees, ciderPress, beehives, fruitCart
    case barn, wheatField, scarecrow, hayWagon
    case smithy, kiln, loom, toyShop
    case schoolhouse, swings, slide, littleLibrary
    case hotPool, bathhouse, teaHouse, rockGarden
    case vineRows, grapePress, barrelCellar, pergola
    case carousel, bandstand, iceCreamCart, puppetTheater
    case telescope, sundial, weatherStation, stargazersTent
    case sailLoft, lobsterPots, lifeboatHouse, harborCrane
    case greenhouse, hedgeMaze, roseArch, fountain
    case stable, paddock, jumpRing, waterPump
    case openStage, paintersStudio, sculptureGarden, lanternWalk

    /// "ciderPress" reads "Cider press".
    var name: String {
        switch self {
        case .paintersStudio: return "Painter's studio"
        case .stargazersTent: return "Stargazers' tent"
        default:
            let spaced = rawValue.reduce(into: "") { $0 += $1.isUppercase ? " " + $1.lowercased() : String($1) }
            return spaced.prefix(1).uppercased() + spaced.dropFirst()
        }
    }
}

/// Where the island goes after the repairs: one new place at a time, each about a month of goal weeks. Every place has
/// four buildings of its own, homes in its own colors, and boats with names.
struct HarborChapter: Equatable {
    let index: Int
    let name: String
    let home: String
    let features: [HarborFeature]
    let roof: Roof

    /// Roof colors, by palette name so this file stays free of drawing code.
    enum Roof: Int { case red, gold, blue, green, pink, slate, orange, night, sea, rose, brown, lavender }

    static let buildsEach = 12

    private static let places: [(name: String, home: String, features: [HarborFeature], roof: Roof)] = [
        ("The orchard", "Orchard house", [.appleTrees, .ciderPress, .beehives, .fruitCart], .red),
        ("The hill farm", "Farmhouse", [.barn, .wheatField, .scarecrow, .hayWagon], .gold),
        ("Craft lane", "Workshop house", [.smithy, .kiln, .loom, .toyShop], .blue),
        ("The schoolyard", "Schoolyard house", [.schoolhouse, .swings, .slide, .littleLibrary], .green),
        ("The hot springs", "Springs cottage", [.hotPool, .bathhouse, .teaHouse, .rockGarden], .pink),
        ("The vineyard", "Vineyard house", [.vineRows, .grapePress, .barrelCellar, .pergola], .slate),
        ("The fairground", "Fairground house", [.carousel, .bandstand, .iceCreamCart, .puppetTheater], .orange),
        ("Star hill", "Hilltop house", [.telescope, .sundial, .weatherStation, .stargazersTent], .night),
        ("The old port", "Port house", [.sailLoft, .lobsterPots, .lifeboatHouse, .harborCrane], .sea),
        ("The rose gardens", "Garden house", [.greenhouse, .hedgeMaze, .roseArch, .fountain], .rose),
        ("The stables", "Stable house", [.stable, .paddock, .jumpRing, .waterPump], .brown),
        ("The arts quarter", "Studio house", [.openStage, .paintersStudio, .sculptureGarden, .lanternWalk], .lavender),
    ]

    static let all: [HarborChapter] = places.enumerated().map { k, place in
        HarborChapter(index: k, name: place.name, home: place.home, features: place.features, roof: place.roof)
    }

    static let boatNames = [
        "Puffin", "Marigold", "Heron", "Blue Finn", "Juniper", "Osprey", "Clementine", "Driftwood", "Tern", "Saltwind", "Pearl", "Kestrel",
        "Bluebell", "Sandpiper", "Old Tom", "Lark", "Seaglass", "Plover", "Honeybee", "Northstar", "Pelican", "Willow", "Skipper", "Moonfish",
        "Curlew", "Rosehip", "Petrel", "Lucky Penny", "Cormorant", "Fern", "Albatross", "Daybreak", "Gannet", "Poppy", "Kittiwake", "Evening Star",
    ]

    enum Slot: Equatable { case feature(Int), home, boat, upgrade }

    /// Every place goes up in the same rhythm: something new, somewhere to live, a boat to feed them.
    static let order: [Slot] = [
        .feature(0), .home, .boat, .feature(1), .upgrade, .home,
        .boat, .feature(2), .upgrade, .home, .boat, .feature(3),
    ]

    /// Which place the `n`th build after the repairs belongs to, how many times round, and its step there.
    static func locate(_ n: Int) -> (chapter: HarborChapter, round: Int, step: Int) {
        let place = n / buildsEach
        return (all[place % all.count], place / all.count, n % buildsEach)
    }

    static func ordinal(_ name: String, round: Int) -> String {
        guard round > 0 else { return name }
        let words = ["Second", "Third", "Fourth", "Fifth"]
        return (round <= words.count ? words[round - 1] : "Another") + " " + name.prefix(1).lowercased() + name.dropFirst()
    }

    /// "the orchard", for the middle of a sentence.
    var inline: String { name.hasPrefix("The ") ? "the " + name.dropFirst(4) : name }
}

/// Something huge that takes four weekly goals to raise, one part at a time.
enum HarborWonder: String, CaseIterable {
    case castle, greatTree, ferrisWheel, pagoda, clockTower, glassPalace, tallShip, greatHall, skyGarden, observatory, stoneSailor, greatBeacon

    static let parts = 4

    /// What stands after each weekly goal. Each reads right after "The".
    var partNames: [String] {
        switch self {
        case .castle: ["Castle base", "Castle wall", "Castle keep", "Castle"]
        case .greatTree: ["Great tree sapling", "Great tree trunk", "Great tree crown", "Great tree"]
        case .ferrisWheel: ["Ferris wheel deck", "Ferris wheel frame", "Ferris wheel rim", "Ferris wheel"]
        case .pagoda: ["Pagoda base", "Pagoda's first floor", "Pagoda's second floor", "Pagoda"]
        case .clockTower: ["Clock tower base", "Clock tower shaft", "Clock tower belfry", "Clock tower"]
        case .glassPalace: ["Glass palace floor", "Glass palace frame", "Glass palace dome", "Glass palace"]
        case .tallShip: ["Tall ship's keel", "Tall ship's hull", "Tall ship's rigging", "Tall ship"]
        case .greatHall: ["Great hall floor", "Great hall colonnade", "Great hall roof", "Great hall"]
        case .skyGarden: ["Sky garden's first terrace", "Sky garden's second terrace", "Sky garden's third terrace", "Sky garden"]
        case .observatory: ["Observatory base", "Observatory tower", "Observatory dome", "Observatory"]
        case .stoneSailor: ["Stone sailor's plinth", "Stone sailor's boots", "Stone sailor's coat", "Stone sailor"]
        case .greatBeacon: ["Great beacon base", "Great beacon tower", "Great beacon gallery", "Great beacon"]
        }
    }

    static func locate(_ n: Int) -> (wonder: HarborWonder, round: Int, part: Int) {
        let k = n / parts
        return (allCases[k % allCases.count], k / allCases.count, n % parts + 1)
    }
}

/// Someone new at the shore. Ten points in a day and it moves in; until then it waits, however long that takes.
struct HarborAnimal: Equatable {
    enum Species: Int, CaseIterable {
        case rabbit, fox, sheep, cat, deer, duckling, hedgehog, dog, pig, heron, squirrel, turtle
        case cow, flamingo, otter, owl, donkey, frog, penguin, badger, swan, bear, peacock, seal

        /// Three coats each. A second round of the island brings the next coat.
        var names: [String] {
            switch self {
            case .rabbit: ["White rabbit", "Brown rabbit", "Black rabbit"]
            case .fox: ["Red fox", "Arctic fox", "Silver fox"]
            case .sheep: ["Sheep", "Black sheep", "Golden sheep"]
            case .cat: ["Ginger cat", "Black cat", "White cat"]
            case .deer: ["Fawn", "White deer", "Red deer"]
            case .duckling: ["Duckling", "White duck", "Mallard"]
            case .hedgehog: ["Hedgehog", "Pale hedgehog", "Dark hedgehog"]
            case .dog: ["Golden dog", "Black dog", "Spotted dog"]
            case .pig: ["Pink pig", "Black pig", "Red pig"]
            case .heron: ["Gray heron", "White egret", "Blue heron"]
            case .squirrel: ["Red squirrel", "Gray squirrel", "Black squirrel"]
            case .turtle: ["Green turtle", "Brown turtle", "Blue turtle"]
            case .cow: ["Brown cow", "White cow", "Black cow"]
            case .flamingo: ["Flamingo", "Red ibis", "White ibis"]
            case .otter: ["Otter", "Pale otter", "Dark otter"]
            case .owl: ["Barn owl", "Snowy owl", "Night owl"]
            case .donkey: ["Gray donkey", "Brown donkey", "White donkey"]
            case .frog: ["Green frog", "Golden frog", "Blue frog"]
            case .penguin: ["Penguin", "Blue penguin", "Gray penguin"]
            case .badger: ["Badger", "Honey badger", "Pale badger"]
            case .swan: ["Swan", "Black swan", "Gray swan"]
            case .bear: ["Brown bear cub", "Polar bear cub", "Black bear cub"]
            case .peacock: ["Peacock", "White peacock", "Green peacock"]
            case .seal: ["Gray seal", "White seal", "Dark seal"]
            }
        }
    }

    /// Once every coat lives here, newcomers turn up dressed. That's seven months of training every single day.
    enum Outfit: Int, CaseIterable {
        case strawHat, flowerCrown, woolHat, sailorCap, goldCrown, bow

        var phrase: String {
            switch self {
            case .strawHat: "in a straw hat"
            case .flowerCrown: "in a flower crown"
            case .woolHat: "in a wool hat"
            case .sailorCap: "in a sailor cap"
            case .goldCrown: "in a gold crown"
            case .bow: "in a big bow"
            }
        }
    }

    static let pointsToStay = 10.0
    static let coats = 3
    static let rounds = coats + Outfit.allCases.count
    static var total: Int { Species.allCases.count * rounds }

    let species: Species
    let coat: Int
    var outfit: Outfit?

    var name: String { species.names[coat] + (outfit.map { " " + $0.phrase } ?? "") }
    var picture: String { "animal-\(species)-\(coat)" + (outfit.map { "-\($0)" } ?? "") }

    /// Round `n` of the island: three plain coats, then six dressed ones, where each species wears everything once.
    static func look(_ species: Species, round: Int) -> HarborAnimal {
        let round = round % rounds
        let outfit = round < coats ? nil : Outfit(rawValue: (species.rawValue + round) % Outfit.allCases.count)
        return HarborAnimal(species: species, coat: round % coats, outfit: outfit)
    }

    /// The `n`th to arrive (from 0). Each player meets them in their own order, and never the same one twice until
    /// all of them live here.
    static func arrival(_ n: Int, playerID: String) -> HarborAnimal {
        let count = Species.allCases.count
        let round = n / count
        var order = Species.allCases
        var random = HarborRandom(seed: "\(playerID)|animals|\(round % rounds)")
        for k in stride(from: count - 1, to: 0, by: -1) { order.swapAt(k, random.pick(below: k + 1)) }
        return look(order[n % count], round: round)
    }
}

extension HarborState {
    /// Where the current build belongs, once the repairs are done.
    var chapter: (chapter: HarborChapter, round: Int, step: Int)? {
        guard currentProject.index >= Self.repairCount else { return nil }
        return HarborChapter.locate(currentProject.index - Self.repairCount)
    }
}

/// The time of year where the player is. The whole island changes with it.
enum IslandSeason: String, CaseIterable {
    case spring, summer, autumn, winter

    static var now: IslandSeason {
        #if DEBUG
        if let name = UserDefaults.standard.string(forKey: "demoSeason"), let season = IslandSeason(rawValue: name) { return season }
        #endif
        return on(Date())
    }

    static func on(_ date: Date, region: String? = Locale.current.region?.identifier, calendar: Calendar = .current) -> IslandSeason {
        let southern: Set<String> = ["AU", "NZ", "ZA", "AR", "CL", "UY", "PY", "BO", "BR", "PE", "ZW", "BW", "NA", "MZ", "MG", "FJ"]
        var month = calendar.component(.month, from: date)
        if let region, southern.contains(region) { month = (month + 5) % 12 + 1 }
        return switch month {
        case 3...5: .spring
        case 6...8: .summer
        case 9...11: .autumn
        default: .winter
        }
    }
}
