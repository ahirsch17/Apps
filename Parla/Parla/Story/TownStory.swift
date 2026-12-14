import Foundation

/// One language's town: its people, its corners, its jobs and its money. The story's shape is shared, the town is not,
/// so someone starting a second language meets new faces in a new place.
struct TownStory {
    struct Person {
        let name: String
        let role: String
    }

    struct Quarter {
        let title: String
        let district: String
        let outcome: String
    }

    /// Runs the workplace and offers the first extra shifts. Always "he" in the story text.
    let owner: Person
    /// Offers the spare room. Always "she" in the story text.
    let flatmate: Person
    let stallholder: Person
    /// Lives in the busy old quarter.
    let regular: Person
    /// Lives in the quieter, pricier corner of town.
    let quietFriend: Person
    let neighbor: Person
    let driver: Person
    /// What the guide does, as the contacts list says it.
    let guideRole: String
    /// The workplace in a word: "café", "padaria".
    let shop: String
    let busyQuarter: Quarter
    let quietQuarter: Quarter
    let kitchenJob: String
    let steadyJob: String
    let stallJob: String
    /// The last home, the one you own.
    let dreamHome: (title: String, blurb: String)
    let currency: Currency

    struct Currency {
        let symbol: String
        /// The story keeps one set of amounts. Each town shows them in a size that looks right for its money.
        let rate: Int
        let grouping: String
        let suffix: Bool

        func label(_ amount: Int) -> String {
            let value = abs(amount) * rate
            var digits = String(value)
            if value >= 1000, !grouping.isEmpty {
                var parts: [String] = []
                while digits.count > 3 {
                    parts.insert(String(digits.suffix(3)), at: 0)
                    digits = String(digits.dropLast(3))
                }
                parts.insert(digits, at: 0)
                digits = parts.joined(separator: grouping)
            }
            let body = suffix ? "\(digits) \(symbol)" : "\(symbol)\(digits)"
            return amount < 0 ? "−" + body : body
        }
    }

    static func of(_ language: Language) -> TownStory {
        switch language {
        case .spanish: return spanish
        case .portuguese: return portuguese
        case .italian: return italian
        case .german: return german
        case .tagalog: return tagalog
        case .korean: return korean
        case .hindi: return hindi
        case .mandarin: return mandarin
        case .russian: return russian
        }
    }

    static var current: TownStory { of(Locations.activeLanguage) }

    private static let euro = Currency(symbol: "€", rate: 1, grouping: "", suffix: false)

    private static let spanish = TownStory(
        owner: Person(name: "Mateo", role: "Café owner"),
        flatmate: Person(name: "Lucía", role: "Flatmate"),
        stallholder: Person(name: "Carmen", role: "Market stall"),
        regular: Person(name: "Inés", role: "Old town regular"),
        quietFriend: Person(name: "Marta", role: "Harbor café"),
        neighbor: Person(name: "Pilar", role: "Neighbor"),
        driver: Person(name: "Paco", role: "Bus driver"),
        guideRole: "Café manager",
        shop: "café",
        busyQuarter: Quarter(title: "The old town", district: "Old town",
                             outcome: "Church bells, shoes on stone, a bar on every corner. You are never really alone here."),
        quietQuarter: Quarter(title: "By the harbor", district: "Harbor",
                              outcome: "Boats knock together in the dark. It is a slower life, and you start to like it."),
        kitchenJob: "Dishwasher",
        steadyJob: "Barista",
        stallJob: "Market stall",
        dreamHome: ("A house by the sea", "Whitewashed walls and the sea out back. You earned this."),
        currency: euro
    )

    private static let portuguese = TownStory(
        owner: Person(name: "Seu Tonho", role: "Padaria owner"),
        flatmate: Person(name: "Bia", role: "Flatmate"),
        stallholder: Person(name: "Dona Cida", role: "Feira stall"),
        regular: Person(name: "Dona Lourdes", role: "Old center regular"),
        quietFriend: Person(name: "Marina", role: "Beach kiosk"),
        neighbor: Person(name: "Dona Rita", role: "Neighbor"),
        driver: Person(name: "Seu Zé", role: "Bus driver"),
        guideRole: "Padaria manager",
        shop: "padaria",
        busyQuarter: Quarter(title: "The old center", district: "Centro",
                             outcome: "Pastel walls, a church bell, plastic chairs outside every bar. Someone always waves."),
        quietQuarter: Quarter(title: "Down by the beach", district: "Beira-mar",
                              outcome: "The waves never stop, and neither does the breeze. It is a slower life, and you start to like it."),
        kitchenJob: "Dishwasher",
        steadyJob: "Baker's assistant",
        stallJob: "Feira stall",
        dreamHome: ("A house by the sea", "A hammock on the porch and the beach past the coconut palms. You earned this."),
        currency: Currency(symbol: "R$", rate: 5, grouping: ".", suffix: false)
    )

    private static let italian = TownStory(
        owner: Person(name: "Signor Bruno", role: "Bar owner"),
        flatmate: Person(name: "Chiara", role: "Flatmate"),
        stallholder: Person(name: "Rosa", role: "Market stall"),
        regular: Person(name: "Nonna Pia", role: "Piazza regular"),
        quietFriend: Person(name: "Elena", role: "Vineyard B&B"),
        neighbor: Person(name: "Signora Franca", role: "Neighbor"),
        driver: Person(name: "Beppe", role: "Bus driver"),
        guideRole: "Bar manager",
        shop: "bar",
        busyQuarter: Quarter(title: "Inside the walls", district: "Centro storico",
                             outcome: "Bells, scooters on stone, a bar on every corner. You are never really alone here."),
        quietQuarter: Quarter(title: "Down among the vineyards", district: "The valley",
                              outcome: "Cypress trees, crickets, a sky full of stars. It is a slower life, and you start to like it."),
        kitchenJob: "Dishwasher",
        steadyJob: "Barista",
        stallJob: "Market stall",
        dreamHome: ("A farmhouse in the hills", "Stone walls, an olive tree, and the whole valley out the window. You earned this."),
        currency: euro
    )

    private static let german = TownStory(
        owner: Person(name: "Herr Maier", role: "Bakery owner"),
        flatmate: Person(name: "Lena", role: "Flatmate"),
        stallholder: Person(name: "Frau Huber", role: "Market stall"),
        regular: Person(name: "Frau Brandt", role: "Old town regular"),
        quietFriend: Person(name: "Sophie", role: "Forest guesthouse"),
        neighbor: Person(name: "Frau Schmid", role: "Neighbor"),
        driver: Person(name: "Herr Vogel", role: "Bus driver"),
        guideRole: "Bakery manager",
        shop: "bakery",
        busyQuarter: Quarter(title: "The old town", district: "Altstadt",
                             outcome: "Half-timbered houses, church bells, a regulars' table in every pub. You are never really alone here."),
        quietQuarter: Quarter(title: "At the edge of the forest", district: "Waldrand",
                              outcome: "Pines, a stream, owls at night. It is a slower life, and you start to like it."),
        kitchenJob: "Dishwasher",
        steadyJob: "Bakery assistant",
        stallJob: "Market stall",
        dreamHome: ("A house at the forest's edge", "A wood stove, a garden, and the forest past the fence. You earned this."),
        currency: euro
    )

    private static let tagalog = TownStory(
        owner: Person(name: "Mang Ramon", role: "Carinderia owner"),
        flatmate: Person(name: "Joy", role: "Flatmate"),
        stallholder: Person(name: "Aling Nena", role: "Palengke stall"),
        regular: Person(name: "Lola Ising", role: "Plaza regular"),
        quietFriend: Person(name: "Tess", role: "Pier café"),
        neighbor: Person(name: "Aling Cora", role: "Neighbor"),
        driver: Person(name: "Kuya Jun", role: "Jeepney driver"),
        guideRole: "Carinderia manager",
        shop: "carinderia",
        busyQuarter: Quarter(title: "The poblacion", district: "Poblacion",
                             outcome: "Church bells, tricycles, a sari-sari store on every corner. You are never really alone here."),
        quietQuarter: Quarter(title: "By the pier", district: "Pier",
                              outcome: "Bangkas knock together in the dark. It is a slower life, and you start to like it."),
        kitchenJob: "Dishwasher",
        steadyJob: "Carinderia cook",
        stallJob: "Palengke stall",
        dreamHome: ("A house by the sea", "Capiz windows, a mango tree, and the sea past the seawall. You earned this."),
        currency: Currency(symbol: "₱", rate: 50, grouping: ",", suffix: false)
    )

    private static let korean = TownStory(
        owner: Person(name: "Mr. Park", role: "Snack bar owner"),
        flatmate: Person(name: "Minji", role: "Flatmate"),
        stallholder: Person(name: "Mrs. Kim", role: "Fish market stall"),
        regular: Person(name: "Grandma Oh", role: "Hillside regular"),
        quietFriend: Person(name: "Seoyeon", role: "Beach café"),
        neighbor: Person(name: "Mrs. Lee", role: "Neighbor"),
        driver: Person(name: "Mr. Choi", role: "Bus driver"),
        guideRole: "Snack bar manager",
        shop: "snack bar",
        busyQuarter: Quarter(title: "The hillside village", district: "Hillside",
                             outcome: "Painted houses, steep stairs, a corner shop on every landing. You are never really alone here."),
        quietQuarter: Quarter(title: "Down by the beach", district: "Beachfront",
                              outcome: "Waves, a lighthouse, the ferry horn at dusk. It is a slower life, and you start to like it."),
        kitchenJob: "Dishwasher",
        steadyJob: "Snack bar cook",
        stallJob: "Fish market stall",
        dreamHome: ("A house by the sea", "A rooftop, a warm floor, and the harbor lights below. You earned this."),
        currency: Currency(symbol: "₩", rate: 1000, grouping: ",", suffix: false)
    )

    private static let hindi = TownStory(
        owner: Person(name: "Sharma-ji", role: "Chai stall owner"),
        flatmate: Person(name: "Neha", role: "Flatmate"),
        stallholder: Person(name: "Kamla-ji", role: "Bazaar stall"),
        regular: Person(name: "Meera Aunty", role: "Old city regular"),
        quietFriend: Person(name: "Anjali", role: "Lakeside café"),
        neighbor: Person(name: "Sunita Aunty", role: "Neighbor"),
        driver: Person(name: "Ramesh", role: "Rickshaw driver"),
        guideRole: "Chai stall manager",
        shop: "chai stall",
        busyQuarter: Quarter(title: "The old city", district: "Old city",
                             outcome: "Temple bells, scooters, a sweet shop in every lane. You are never really alone here."),
        quietQuarter: Quarter(title: "Near the lake", district: "Lakeside",
                              outcome: "Herons, a palace on the water, a pink sky at dusk. It is a slower life, and you start to like it."),
        kitchenJob: "Cup washer",
        steadyJob: "Chai maker",
        stallJob: "Bazaar stall",
        dreamHome: ("A haveli of your own", "A courtyard, carved windows, and a rooftop for kite season. You earned this."),
        currency: Currency(symbol: "₹", rate: 50, grouping: ",", suffix: false)
    )

    private static let mandarin = TownStory(
        owner: Person(name: "Boss Wang", role: "Teahouse owner"),
        flatmate: Person(name: "Xiaoyu", role: "Flatmate"),
        stallholder: Person(name: "Auntie Li", role: "Market stall"),
        regular: Person(name: "Grandma Zhou", role: "Canal quarter regular"),
        quietFriend: Person(name: "Wenwen", role: "Lakeside café"),
        neighbor: Person(name: "Auntie Chen", role: "Neighbor"),
        driver: Person(name: "Master Liu", role: "Bus driver"),
        guideRole: "Teahouse manager",
        shop: "teahouse",
        busyQuarter: Quarter(title: "The old canal quarter", district: "Canal quarter",
                             outcome: "Stone bridges, lanterns, mahjong tiles clicking behind every door. You are never really alone here."),
        quietQuarter: Quarter(title: "By the lake", district: "Lakeside",
                              outcome: "Willows, little boats, a pagoda in the mist. It is a slower life, and you start to like it."),
        kitchenJob: "Dishwasher",
        steadyJob: "Tea server",
        stallJob: "Market stall",
        dreamHome: ("A courtyard house by the lake", "White walls, a moon gate, and the lake past the willows. You earned this."),
        currency: Currency(symbol: "¥", rate: 7, grouping: ",", suffix: false)
    )

    private static let russian = TownStory(
        owner: Person(name: "Viktor Petrovich", role: "Bakery owner"),
        flatmate: Person(name: "Dasha", role: "Flatmate"),
        stallholder: Person(name: "Galina", role: "Market stall"),
        regular: Person(name: "Baba Valya", role: "Old town regular"),
        quietFriend: Person(name: "Olga", role: "Embankment café"),
        neighbor: Person(name: "Nina Ivanovna", role: "Neighbor"),
        driver: Person(name: "Seryozha", role: "Bus driver"),
        guideRole: "Bakery manager",
        shop: "bakery",
        busyQuarter: Quarter(title: "The old town", district: "Old town",
                             outcome: "Onion domes, wooden houses, a samovar in every kitchen. You are never really alone here."),
        quietQuarter: Quarter(title: "On the embankment", district: "Embankment",
                              outcome: "Ice on the river in winter, barges in summer, and a long pink dusk. It is a slower life, and you start to like it."),
        kitchenJob: "Dishwasher",
        steadyJob: "Baker's assistant",
        stallJob: "Market stall",
        dreamHome: ("A dacha by the river", "A wooden porch, a vegetable patch, and the river past the birches. You earned this."),
        currency: Currency(symbol: "₽", rate: 50, grouping: " ", suffix: true)
    )
}

/// Money as the active town shows it.
enum Money {
    static func label(_ amount: Int) -> String {
        TownStory.current.currency.label(amount)
    }

    /// Catalog text is written in euros ("+€4 on every clear"). This shows it in the town's money.
    static func fill(_ text: String) -> String {
        guard let regex = try? NSRegularExpression(pattern: "€([0-9]+)") else { return text }
        var out = text
        for match in regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).reversed() {
            guard let whole = Range(match.range, in: text), let digits = Range(match.range(at: 1), in: text),
                  let amount = Int(text[digits]) else { continue }
            out.replaceSubrange(whole, with: label(amount))
        }
        return out
    }
}

/// What kind of lesson a chapter is, read from its topic id ("es-way" is "way"). Story beats hang off the kind,
/// so they land after the same lesson in every language.
enum StoryKind {
    static func of(_ chapter: StoryChapter) -> (language: Language, kind: String)? {
        let id = chapter.topic.id
        guard let dash = id.firstIndex(of: "-"), let language = Language(rawValue: String(id[..<dash])) else { return nil }
        return (language, String(id[id.index(after: dash)...]))
    }
}
