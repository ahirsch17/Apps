import Foundation

/// What a building does for the village. Every workshop has one of these four jobs, so nothing stands there for show.
enum HarborWork: String, CaseIterable {
    /// Grows or lands more food for every point, once the week's need is met.
    case feeds
    /// Makes room for more in the stores.
    case keeps
    /// Sharks get away with less.
    case guards
    /// A cheerful village holds on longer when the stores run dry.
    case cheers

    /// What one building adds, in percent, and the most they add together.
    var each: Int {
        switch self {
        case .feeds: 2
        case .keeps: 2
        case .guards: 3
        case .cheers: 3
        }
    }

    var most: Int {
        switch self {
        case .feeds: 24
        case .keeps: 12
        case .guards: 24
        case .cheers: 45
        }
    }

    func percent(_ count: Int) -> Int { min(count * each, most) }

    /// What one more adds, on its own line in the choice of builds.
    func gain(_ percent: Int) -> String {
        switch self {
        case .feeds: "+\(percent)% spare food"
        case .keeps: "+\(percent)% room in the stores"
        case .guards: "Sharks take \(percent)% less"
        case .cheers: "\(percent)% fewer closed workshops"
        }
    }

    /// What they add up to.
    func total(_ count: Int) -> String {
        let percent = percent(count)
        return switch self {
        case .feeds: "Once everyone's fed, every point brings \(percent)% more"
        case .keeps: "\(percent)% more room in the stores"
        case .guards: "Sharks take \(percent)% less"
        case .cheers: "\(percent)% fewer workshops close when food runs out"
        }
    }

    var title: String {
        switch self {
        case .feeds: "Growing food"
        case .keeps: "Storing it"
        case .guards: "Keeping watch"
        case .cheers: "Good times"
        }
    }
}

/// How many buildings do each job.
struct HarborWorks: Equatable {
    private(set) var counts: [HarborWork: Int] = [:]

    subscript(work: HarborWork) -> Int { counts[work] ?? 0 }
    mutating func add(_ work: HarborWork) { counts[work, default: 0] += 1 }
    /// 0...1, never past the most a job adds.
    func share(_ work: HarborWork) -> Double { Double(work.percent(self[work])) / 100 }
    var isEmpty: Bool { counts.isEmpty }
}

/// What comes out of a workshop's door, for the people who carry it to the square.
enum HarborGoods: Equatable {
    case fish, planks, apples, honey, wheat, hay, jars, grapes, barrel, cloth, bread, flowers, milk, stone, lobsters
}

extension HarborFeature {
    var work: HarborWork {
        switch self {
        case .appleTrees, .beehives, .fruitCart, .wheatField, .loom, .teaHouse, .vineRows, .iceCreamCart, .sundial, .sailLoft, .lobsterPots, .greenhouse, .waterPump, .schoolhouse: .feeds
        case .ciderPress, .barn, .hayWagon, .kiln, .littleLibrary, .grapePress, .barrelCellar, .harborCrane, .stable: .keeps
        case .scarecrow, .smithy, .telescope, .weatherStation, .lifeboatHouse, .paddock, .lanternWalk: .guards
        case .toyShop, .swings, .slide, .hotPool, .bathhouse, .rockGarden, .pergola, .carousel, .bandstand, .puppetTheater, .stargazersTent, .hedgeMaze, .roseArch, .fountain, .jumpRing, .openStage, .paintersStudio, .sculptureGarden: .cheers
        }
    }

    /// How it does it.
    var line: String {
        switch self {
        case .appleTrees: "Apples by the basket."
        case .ciderPress: "Cider keeps all winter."
        case .beehives: "Honey, and better apples."
        case .fruitCart: "Brings fruit to every door."
        case .barn: "A dry place for the harvest."
        case .wheatField: "Flour for the bread."
        case .scarecrow: "Scares thieves off the catch."
        case .hayWagon: "Hauls the harvest indoors."
        case .smithy: "Forges harpoons for the towers."
        case .kiln: "Fires jars for salted fish."
        case .loom: "Weaves stronger nets."
        case .toyShop: "Something for the little ones."
        case .schoolhouse: "Teaches new fishers the tides."
        case .swings: "Shouting and laughing all day."
        case .slide: "There's always a queue."
        case .littleLibrary: "Every recipe for keeping food."
        case .hotPool: "A soak after a long day."
        case .bathhouse: "Hot water and clean towels."
        case .teaHouse: "Tea and cakes for the crews."
        case .rockGarden: "Somewhere quiet."
        case .vineRows: "Grapes for the table."
        case .grapePress: "Turns grapes into something that keeps."
        case .barrelCellar: "Cool, dark and full of barrels."
        case .pergola: "Long lunches in the shade."
        case .carousel: "Rides for everyone."
        case .bandstand: "Music on the green."
        case .iceCreamCart: "Milk and berries, put to good use."
        case .puppetTheater: "Two shows a day."
        case .telescope: "Spots fins far out."
        case .sundial: "The boats never miss a tide."
        case .weatherStation: "Boats are home before a storm."
        case .stargazersTent: "Stories under the stars."
        case .sailLoft: "Faster boats, longer trips."
        case .lobsterPots: "Lobster, straight from the bay."
        case .lifeboatHouse: "Out in minutes when fins show."
        case .harborCrane: "Stacks crates twice as high."
        case .greenhouse: "Tomatoes in any weather."
        case .hedgeMaze: "Someone's always lost in it."
        case .roseArch: "Every wedding ends here."
        case .fountain: "Where everyone meets."
        case .stable: "Carts and horses for the stores."
        case .paddock: "Riders patrol the shore."
        case .jumpRing: "Race day, every week."
        case .waterPump: "Fresh water for the gardens."
        case .openStage: "A new play every month."
        case .paintersStudio: "Paints every shop sign in town."
        case .sculptureGarden: "Something to be proud of."
        case .lanternWalk: "Light for the night watch."
        }
    }

    /// Nil where nothing is carried away.
    var goods: HarborGoods? {
        switch self {
        case .appleTrees, .fruitCart, .ciderPress: .apples
        case .beehives: .honey
        case .wheatField, .barn: .wheat
        case .hayWagon, .stable, .paddock: .hay
        case .kiln, .littleLibrary: .jars
        case .loom, .sailLoft: .cloth
        case .teaHouse, .schoolhouse: .bread
        case .vineRows: .grapes
        case .grapePress, .barrelCellar: .barrel
        case .iceCreamCart, .waterPump: .milk
        case .greenhouse, .roseArch: .flowers
        case .lobsterPots: .lobsters
        case .harborCrane: .fish
        default: nil
        }
    }
}

extension HarborProject.Kind {
    /// The old village's workshops. Drying racks have a rule of their own (`IslandWorks.raid`), and boats and homes theirs.
    var work: HarborWork? {
        switch self {
        case .netRack, .boardwalk: .feeds
        case .quarry, .lumberCamp: .keeps
        case .market: .cheers
        default: nil
        }
    }

    var goods: HarborGoods? {
        switch self {
        case .quarry: .stone
        case .lumberCamp: .planks
        case .dryingRack: .fish
        default: nil
        }
    }
}
