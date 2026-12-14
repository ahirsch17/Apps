import Foundation
import CoreGraphics

/// A real-feeling pin on this language's town map: place name, history scrap, and which lesson kinds live there.
struct GeoPin: Identifiable, Hashable {
    let id: String
    let title: String
    /// Short place line — where you are standing.
    let blurb: String
    /// One beat of local history / culture you hear while speaking here.
    let history: String
    /// 0…1 position on the stylized map (origin top-leading).
    let x: CGFloat
    let y: CGFloat
    /// Topic kind slugs that unlock / highlight this pin (e.g. "you", "sv-repair", "weather").
    let kinds: [String]
}

/// Per-language geography. Lessons sit on realish places so the town stops feeling like a cloned plaza.
enum TownGeography {
    static func pins(for language: Language) -> [GeoPin] {
        switch language {
        case .spanish: return spanish
        case .german: return german
        case .portuguese: return portuguese
        case .italian: return italian
        case .tagalog: return tagalog
        case .korean: return korean
        case .hindi: return hindi
        case .mandarin: return mandarin
        case .russian: return russian
        }
    }

    static func pin(for language: Language, topicID: String) -> GeoPin? {
        let kind = topicID.split(separator: "-").dropFirst().joined(separator: "-")
        let area = topicID.split(separator: "-").dropFirst().first.map(String.init) ?? ""
        let pins = pins(for: language)
        if let hit = pins.first(where: { $0.kinds.contains(kind) }) { return hit }
        if let hit = pins.first(where: { $0.kinds.contains(area) }) { return hit }
        // Survival: "sv-repair" → kinds may list "sv-repair" or area "sv"
        if kind.hasPrefix("sv-"), let hit = pins.first(where: { $0.kinds.contains(kind) || $0.kinds.contains("sv") }) {
            return hit
        }
        return pins.first
    }

    static func mapTitle(for language: Language) -> String {
        switch language {
        case .spanish: return "Costa del Sol · your town"
        case .german: return "Black Forest foothills · your town"
        case .portuguese: return "Bahia coast · your town"
        case .italian: return "Tuscan hills · your town"
        case .tagalog: return "Visayan pier town"
        case .korean: return "Busan hillside"
        case .hindi: return "Rajasthan old city"
        case .mandarin: return "Jiangnan canal town"
        case .russian: return "Volga embankment town"
        }
    }

    // MARK: - Towns

    private static let spanish: [GeoPin] = [
        GeoPin(id: "es-cafe", title: "Plaza de la Constitución",
               blurb: "Café under the orange trees.",
               history: "This square has been the town’s living room since the 1500s — markets, protests, and Sunday vermouth.",
               x: 0.42, y: 0.48, kinds: ["you", "feel", "sv-repair", "friends", "love"]),
        GeoPin(id: "es-harbor", title: "Puerto deportivo",
               blurb: "Masts and morning light.",
               history: "Phoenician traders landed near here long before the marina. The sea still sets the town’s clock.",
               x: 0.72, y: 0.70, kinds: ["weather", "home", "travel"]),
        GeoPin(id: "es-market", title: "Mercado central",
               blurb: "Stall awnings and shouted prices.",
               history: "Built in the 19th century over older market lanes. Fish still arrives before dawn.",
               x: 0.28, y: 0.58, kinds: ["sv-prices", "sv-shop", "sv-eat", "sv-describe"]),
        GeoPin(id: "es-station", title: "Estación de autobuses",
               blurb: "Buses inland and along the coast.",
               history: "The coast road linked fishing villages before tourists came. Asking the way is how you join that map.",
               x: 0.55, y: 0.32, kinds: ["way", "sv-way", "sv-clock"]),
        GeoPin(id: "es-church", title: "Iglesia del Carmen",
               blurb: "White walls, one loud bell.",
               history: "Named for the sailors’ madonna. Fiestas still spill from these doors into the plaza.",
               x: 0.38, y: 0.28, kinds: ["faith", "family", "past", "school"]),
        GeoPin(id: "es-lookout", title: "Mirador del Castillo",
               blurb: "The whole bay under you.",
               history: "A Moorish watchpoint once scanned for sails. Now you practice saying what you see.",
               x: 0.62, y: 0.18, kinds: ["views", "sv-trouble", "work", "pets"])
    ]

    private static let german: [GeoPin] = [
        GeoPin(id: "de-bakery", title: "Marktplatz · Bäckerei Maier",
               blurb: "Fresh bread, church bells.",
               history: "Market rights here go back to the High Middle Ages. The square still opens for Wochenmarkt.",
               x: 0.45, y: 0.50, kinds: ["you", "feel", "friends", "work"]),
        GeoPin(id: "de-station", title: "Bahnhof",
               blurb: "Regional trains to Freiburg.",
               history: "The Black Forest railway opened this valley in the 1800s. Asking for the Gleis is still daily German.",
               x: 0.68, y: 0.62, kinds: ["way", "travel"]),
        GeoPin(id: "de-biergarten", title: "Biergarten am Bach",
               blurb: "Chestnut shade by the stream.",
               history: "Biergärten grew from 19th-century brewery gardens. Locals still claim a Stammtisch.",
               x: 0.30, y: 0.68, kinds: ["weather", "friends", "love"]),
        GeoPin(id: "de-church", title: "Stadtkirche",
               blurb: "Gothic steeple over Altstadt.",
               history: "Half-timbered lanes circle a church that survived wars the houses didn’t. Bells still mark the hour.",
               x: 0.40, y: 0.30, kinds: ["faith", "family", "past", "home"]),
        GeoPin(id: "de-market", title: "Wochenmarkt",
               blurb: "Cheese, flowers, pfand bottles.",
               history: "Farmers from the Kaiserstuhl still bring wine and produce. Numbers and prices live here.",
               x: 0.55, y: 0.42, kinds: ["sv-shop", "sv-eat"]),
        GeoPin(id: "de-forest", title: "Waldrand",
               blurb: "Pines start at the last house.",
               history: "The Schwarzwald shaped timber, clocks, and tourism. Trails out of town are older than the station.",
               x: 0.22, y: 0.22, kinds: ["views", "school", "pets"])
    ]

    private static let portuguese: [GeoPin] = [
        GeoPin(id: "pt-padaria", title: "Padaria do Seu Tonho", blurb: "Café com leite before the rush.",
               history: "Bahian mornings still start with bread and gossip at the counter.",
               x: 0.44, y: 0.48, kinds: ["you", "feel", "sv-repair", "friends"]),
        GeoPin(id: "pt-feira", title: "Feira livre", blurb: "Tents and loud prices.",
               history: "Open markets predate the asphalt grid — still where the town hears itself.",
               x: 0.30, y: 0.58, kinds: ["sv-prices", "sv-shop", "sv-eat", "sv-describe"]),
        GeoPin(id: "pt-beach", title: "Beira-mar", blurb: "Barracas and soft waves.",
               history: "Fishing rafts used this stretch long before tourism renamed it.",
               x: 0.72, y: 0.70, kinds: ["weather", "home", "travel", "love"]),
        GeoPin(id: "pt-rua", title: "Ladeiras do centro", blurb: "Steep colored streets.",
               history: "Colonial streets climb from the harbor the way the first sugar mills needed them to.",
               x: 0.50, y: 0.34, kinds: ["way", "sv-way", "sv-clock", "sv-trouble"]),
        GeoPin(id: "pt-church", title: "Igreja do Bonfim", blurb: "Ribbons on the gate.",
               history: "Bonfim ribbons are a Bahian prayer you can wear — faith and luck braided together.",
               x: 0.36, y: 0.26, kinds: ["faith", "family", "past"])
    ]

    private static let italian: [GeoPin] = [
        GeoPin(id: "it-bar", title: "Bar sulla piazza", blurb: "Espresso standing up.",
               history: "The piazza bar is Italy’s living room — news, football, and your first ciao.",
               x: 0.46, y: 0.48, kinds: ["you", "feel", "friends", "work"]),
        GeoPin(id: "it-mercato", title: "Mercato coperto", blurb: "Porchetta and loud vendors.",
               history: "Covered markets kept medieval trade alive when the walls still mattered.",
               x: 0.30, y: 0.58, kinds: ["sv-shop", "sv-eat"]),
        GeoPin(id: "it-vicolo", title: "Vicolo delle mura", blurb: "Scooters on stone.",
               history: "Inside the walls, streets follow Etruscan and Roman footprints.",
               x: 0.58, y: 0.36, kinds: ["way", "travel", "past"]),
        GeoPin(id: "it-hills", title: "Colline", blurb: "Cypress and evening gold.",
               history: "Sharecropping hills shaped Tuscan speech as much as wine.",
               x: 0.70, y: 0.68, kinds: ["weather", "home", "love", "views"])
    ]

    private static let tagalog: [GeoPin] = [
        GeoPin(id: "fil-karin", title: "Carinderia ni Mang Ramon", blurb: "Tuyo and rice steam.",
               history: "Carinderias fed workers long before malls — still the town’s cheapest classroom.",
               x: 0.44, y: 0.50, kinds: ["you", "feel", "friends"]),
        GeoPin(id: "fil-palengke", title: "Palengke", blurb: "Ice and fish scales.",
               history: "Spanish-era market grids still organize Filipino mornings.",
               x: 0.30, y: 0.58, kinds: ["sv-shop", "sv-eat"]),
        GeoPin(id: "fil-pier", title: "Pantalan", blurb: "Bangkas knock together.",
               history: "Inter-island trade made pier towns bilingual before schools did.",
               x: 0.72, y: 0.68, kinds: ["weather", "home", "travel"]),
        GeoPin(id: "fil-plaza", title: "Plaza", blurb: "Church and basketball.",
               history: "Every pueblo was built around plaza + iglesia — Spanish town planning in Tagalog life.",
               x: 0.48, y: 0.32, kinds: ["way", "faith", "family", "past"])
    ]

    private static let korean: [GeoPin] = [
        GeoPin(id: "ko-bunsik", title: "분식집", blurb: "Tteokbokki steam.",
               history: "Post-war snack bars fed students; Busan’s hills still climb past them.",
               x: 0.44, y: 0.48, kinds: ["you", "feel", "friends", "work"]),
        GeoPin(id: "ko-sijang", title: "자갈치·시장", blurb: "Fish and early vendors.",
               history: "Jagalchi’s spirit lives in every hillside market — sea wealth inland.",
               x: 0.30, y: 0.60, kinds: ["sv-shop", "sv-eat"]),
        GeoPin(id: "ko-beach", title: "해변", blurb: "Wind off the water.",
               history: "Busan’s beaches were refugee camps after 1950 — memory under the sand.",
               x: 0.72, y: 0.70, kinds: ["weather", "home", "love"]),
        GeoPin(id: "ko-golmok", title: "골목", blurb: "Steep painted stairs.",
               history: "Gamcheon-style hills taught the city to stack homes toward the sea.",
               x: 0.52, y: 0.34, kinds: ["way", "travel", "views"])
    ]

    private static let hindi: [GeoPin] = [
        GeoPin(id: "hi-chai", title: "चाय की दुकान", blurb: "Kettle and clay cups.",
               history: "Chai stalls are India’s newsroom — politics, cricket, your first नमस्ते.",
               x: 0.44, y: 0.50, kinds: ["you", "feel", "friends"]),
        GeoPin(id: "hi-bazaar", title: "बाज़ार", blurb: "Spice and bicycle bells.",
               history: "Caravan routes made these bazaars; prices still teach numbers out loud.",
               x: 0.30, y: 0.58, kinds: ["sv-shop", "sv-eat"]),
        GeoPin(id: "hi-gali", title: "गली", blurb: "Narrow pink walls.",
               history: "Old city lanes predate the British grid — ask your way in Hindi, not English.",
               x: 0.55, y: 0.36, kinds: ["way", "travel", "past"]),
        GeoPin(id: "hi-roof", title: "छत", blurb: "Kites and evening talk.",
               history: "Rooftops are Rajasthan’s summer living rooms when the gali holds heat.",
               x: 0.68, y: 0.66, kinds: ["weather", "home", "love", "views"])
    ]

    private static let mandarin: [GeoPin] = [
        GeoPin(id: "zh-tea", title: "茶馆", blurb: "Tea and mahjong murmur.",
               history: "Jiangnan teahouses were the town’s newspaper — still a place to practice slow talk.",
               x: 0.44, y: 0.48, kinds: ["you", "feel", "friends", "work"]),
        GeoPin(id: "zh-market", title: "市场", blurb: "Live fish and morning steam.",
               history: "Canal towns grew around wet markets that still open before the metro.",
               x: 0.30, y: 0.58, kinds: ["sv-shop", "sv-eat"]),
        GeoPin(id: "zh-hutong", title: "巷子", blurb: "Stone under bikes.",
               history: "Lane grids are older than the republic — directions are a history lesson.",
               x: 0.55, y: 0.34, kinds: ["way", "travel", "past"]),
        GeoPin(id: "zh-lake", title: "湖畔", blurb: "Willows on the water.",
               history: "Scholars wrote poems on these shores; you learn to say what the light does.",
               x: 0.70, y: 0.68, kinds: ["weather", "home", "love", "views"])
    ]

    private static let russian: [GeoPin] = [
        GeoPin(id: "ru-bakery", title: "Пекарня", blurb: "Warm bread on the embankment.",
               history: "Volga towns lived by river trade; the bakery still opens with the first steamers’ memory.",
               x: 0.44, y: 0.50, kinds: ["you", "feel", "friends", "work"]),
        GeoPin(id: "ru-market", title: "Рынок", blurb: "Honey, dill, loud prices.",
               history: "Soviet and older market halls still teach numbers the hard way — out loud.",
               x: 0.30, y: 0.58, kinds: ["sv-shop", "sv-eat"]),
        GeoPin(id: "ru-street", title: "Улица к вокзалу", blurb: "Trams and wet asphalt.",
               history: "Railway age remade the riverside; asking the way is how newcomers join.",
               x: 0.58, y: 0.36, kinds: ["way", "travel"]),
        GeoPin(id: "ru-embank", title: "Набережная", blurb: "Wide river, low sun.",
               history: "Promenades were built for steamship elites — now everyone walks them at dusk.",
               x: 0.70, y: 0.68, kinds: ["weather", "home", "love", "views", "past"])
    ]
}
