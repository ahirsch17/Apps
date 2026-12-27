import Foundation

// MARK: - Where you live

enum HomeTier: Int, Codable, CaseIterable {
    case rentedRoom, studio, flat, seasideHouse

    var title: String { title(in: Locations.activeLanguage) }

    /// The dream home is different in every town, so a list of towns names each one its own way.
    func title(in language: Language) -> String {
        switch self {
        case .rentedRoom: return "A rented room"
        case .studio: return "A small studio"
        case .flat: return "A sunny flat"
        case .seasideHouse: return TownStory.of(language).dreamHome.title
        }
    }

    var blurb: String {
        switch self {
        case .rentedRoom: return "Four walls above the \(TownStory.current.shop), rented by the week."
        case .studio: return "Small, warm, and the key is yours."
        case .flat: return "A balcony, a sofa, people over for dinner."
        case .seasideHouse: return TownStory.current.dreamHome.blurb
        }
    }

    /// What it costs to move up into this home.
    var cost: Int {
        switch self {
        case .rentedRoom: return 0
        case .studio: return 100
        case .flat: return 300
        case .seasideHouse: return 650
        }
    }

    var asset: String {
        switch self {
        case .rentedRoom: return "home_room"
        case .studio: return "home_studio"
        case .flat: return "home_flat"
        case .seasideHouse: return "home_house"
        }
    }

    var next: HomeTier? { HomeTier(rawValue: rawValue + 1) }

    /// Rent every seven days. The house by the sea is yours, so it has none.
    var rent: Int {
        switch self {
        case .rentedRoom: return 30
        case .studio: return 60
        case .flat: return 100
        case .seasideHouse: return 0
        }
    }

    /// What has to be done here before the landlord writes you a reference for the next place.
    var fixList: [String] {
        switch self {
        case .rentedRoom: return ["unpack", "plant", "bulb", "walls", "bed"]
        case .studio: return ["rug", "desk", "art", "sofa"]
        case .flat: return ["shelf", "kettle", "radio", "garden"]
        case .seasideHouse: return []
        }
    }
}

// MARK: - Why you came

enum Backstory: String, Codable, CaseIterable, Identifiable {
    /// The starting points offered in onboarding, from no exposure to the most. The other cases stay so saved progress still decodes.
    static let onboardingChoices: [Backstory] = [.freshStart, .someContext, .family]

    case freshStart, followedSomeone, family, jobFellThrough, someContext

    var id: String { rawValue }

    var title: String {
        switch self {
        case .freshStart: return "I’m starting from zero"
        case .someContext: return "I picked some up"
        case .followedSomeone: return "I came for someone"
        case .family: return "I grew up hearing it"
        case .jobFellThrough: return "The job fell through"
        }
    }

    var teaser: String {
        switch self {
        case .freshStart: return "I never practiced. I needed a fresh start."
        case .someContext: return "I studied a little and never really spoke it."
        case .followedSomeone: return "The plan changed when I landed."
        case .family: return "My family is from here. I never learned to speak it."
        case .jobFellThrough: return "An offer brought me. Then it vanished."
        }
    }

    var symbol: String {
        switch self {
        case .freshStart: return "sunrise.fill"
        case .someContext: return "books.vertical.fill"
        case .followedSomeone: return "heart.slash.fill"
        case .family: return "house.fill"
        case .jobFellThrough: return "briefcase.fill"
        }
    }

    /// What the info toggle says about this start, in the place the language is spoken.
    func summary(for language: Language) -> String {
        switch self {
        case .freshStart:
            switch language {
            case .spanish: return "You never practiced Spanish, so you left your old life behind and moved to a small town on the Andalusian coast, where Spanish is all anyone speaks."
            case .german: return "You never practiced German, so you left your old life behind and moved to a small town in southern Germany, where every shop sign is a new word."
            case .italian: return "You never practiced Italian, so you left your old life behind and moved to a hill town in Tuscany, where the market is loud and nobody slows down for you."
            case .portuguese: return "You never practiced Portuguese, so you left your old life behind and moved to a small town on the coast of Bahia, where the beach bars hum with fast, sing-song Portuguese."
            case .tagalog: return "You never practiced Tagalog, so you left your old life behind and moved to a seaside town in Batangas, where people switch between Tagalog and English and you can follow neither."
            case .korean: return "You never practiced Korean, so you left your old life behind and moved to a quiet neighborhood in Busan, where every sign and café order moves fast."
            case .hindi: return "You never practiced Hindi, so you left your old life behind and moved to an old quarter in Jaipur, where the market hums in fast Hindi."
            case .mandarin: return "You never practiced Mandarin, so you left your old life behind and moved to a canal town near Hangzhou, where every greeting carries tones you’re just learning to hear."
            case .russian: return "You never practiced Russian, so you left your old life behind and moved to a river town outside Kazan, where snow crunches underfoot and nobody speaks English."
            }
        case .family:
            switch language {
            case .spanish: return "Your parents are from a village in Andalusia. You grew up with Spanish at the dinner table and never answered back. Now you’re going there to meet the family and find out their story, and yours."
            case .german: return "Your family is from a village in the Black Forest. German was the language at the dinner table, and you never answered back. Now you’re going there to meet the family and find out their story, and yours."
            case .italian: return "Your family is from a village in Calabria. Italian was the language at Sunday lunch, and you never answered back. Now you’re going there to meet the family and find out their story, and yours."
            case .portuguese: return "Your family is from a town in the hills of Minas Gerais. Portuguese was the language at Sunday lunch, and you never answered back. Now you’re going there to meet the family and find out their story, and yours."
            case .tagalog: return "Your family is from a coastal town in Batangas. Tagalog was the language at dinner, and you understood more than you said. Now you’re going there to meet the family and find out their story, and yours."
            case .korean: return "Your family is from a coastal town near Busan. Korean filled the kitchen on holidays, and you nodded instead of answering back. Now you’re going there to hear their story, and tell yours."
            case .hindi: return "Your family is from a town outside Jaipur. Hindi was always around the courtyard table, and you understood far more than you spoke. Now you’re going back to answer in your own voice."
            case .mandarin: return "Your family is from a river town near Hangzhou. Mandarin was spoken at every reunion dinner, and you stayed quiet. Now you’re going there to speak for yourself."
            case .russian: return "Your family grew up in a quiet town along the Volga. Russian filled your grandparents' kitchen, and you never learned to reply. Now you’re visiting to find your voice."
            }
        case .someContext:
            switch language {
            case .spanish: return "You studied Spanish in school and on a couple of trips, so you can follow slow talk and order a meal. Now you live in a small town on the Andalusian coast, where everyone talks fast and you freeze when someone asks you something."
            case .german: return "You studied German in a course and spent a few summers in Berlin, so you can follow slow talk. Now you live in a small town in southern Germany, where people talk fast and you freeze when someone asks you something."
            case .italian: return "You studied Italian in a course and on a few trips, so you can order dinner and follow slow talk. Now you live in a hill town in Tuscany, where the market talks fast and you freeze when someone asks you something."
            case .portuguese: return "You studied Portuguese in a course and on a trip or two, so you can order lunch and follow slow talk. Now you live in a small town on the coast of Bahia, where everyone talks fast and you freeze when someone asks you something."
            case .tagalog: return "You picked up Tagalog from a few lessons and family dinners, so you follow more than you say. Now you live in a seaside town in Batangas, where people switch languages mid-sentence and you answer in English."
            case .korean: return "You picked up some Korean from classes and dramas, so you catch familiar phrases. Now you live in a neighborhood where everyone speaks quickly, and your words lock up when it’s your turn."
            case .hindi: return "You know a few phrases of Hindi from travel and family, enough to order tea. Now you’re living in a busy bazaar quarter where conversations race ahead of you."
            case .mandarin: return "You took Mandarin in school and remember basic tones on paper. Now you live in a riverside district where spoken conversation moves fast and you want it to feel natural."
            case .russian: return "You studied Russian grammar once and can still sound out street signs. Now you’re staying in a town where people speak quickly at the bakery and wait for a real reply."
            }
        case .followedSomeone, .jobFellThrough:
            return teaser
        }
    }

    /// Opening narration, second person. Three beats: a concrete problem, the place, and a stake that won't let go.
    func narration(for language: Language) -> [String] {
        let shop = TownStory.of(language).shop
        let shared = "One bag. Almost no money. A room rented by the week above the \(shop). Nobody here knows your name."
        let lang = language.displayName
        // Every starting point ends at the same shop job, so the first scene always has a reason to exist.
        switch self {
        case .freshStart:
            let arrival: String
            switch language {
            case .spanish: arrival = "The bus pulled into a small town on the Andalusian coast. White walls, a plaza, and a language that moves too fast."
            case .german: arrival = "The train pulled into a small town in southern Germany. Church bells, a market square, and words you can’t pull apart yet."
            case .italian: arrival = "The bus wound up into a hill town in Tuscany. Stone streets, a loud market, and a language that moves too fast."
            case .portuguese: arrival = "The bus rolled into a small town on the coast of Bahia. Pastel houses, a salty breeze, and a language that melts its words together."
            case .tagalog: arrival = "The bus from Manila dropped you at a seaside town in Batangas. Jeepneys, a sari-sari store, and a language everyone switches into except you."
            case .korean: arrival = "The express bus stopped in a seaside district near Busan. Neon signs, warm steam from corner stalls, and Hangul everywhere."
            case .hindi: arrival = "The overnight train rolled into Jaipur at dawn. Marigolds, hot chai, and lively Hindi echoing across the platform."
            case .mandarin: arrival = "The fast train pulled into a canal town south of Shanghai. Lantern alleys, bicycles, and tones rising and falling all around you."
            case .russian: arrival = "The sleeper train arrived beside a quiet snowy river. Brick stations, warm bakeries, and fast Russian waiting at the counter."
            }
            return [
                "Your last paycheck paid for a one-way ticket and a week in a rented room. After that, rent is on you.",
                arrival,
                "A help-wanted sign hangs at the \(Locations.workplace(for: language)). You can’t even order lunch in \(lang), and you need the job anyway."
            ]
        case .family:
            let home: String
            switch language {
            case .spanish: home = "Your parents left this village in Andalusia before you were born. They never taught you Spanish."
            case .german: home = "Your parents left this village in the Black Forest before you were born. They never taught you German."
            case .italian: home = "Your parents left this village in Calabria before you were born. They never taught you Italian."
            case .portuguese: home = "Your parents left this town in Minas Gerais before you were born. They never taught you Portuguese."
            case .tagalog: home = "Your parents left this town in Batangas before you were born. They never taught you Tagalog."
            case .korean: home = "Your family left this seaside district before you were born. You grew up hearing Korean, never speaking it."
            case .hindi: home = "Your family left this town before you were born. You knew the smells of the kitchen, not the words."
            case .mandarin: home = "Your family moved away from this canal town decades ago. You understood family meals, never answered back."
            case .russian: home = "Your family left this river town before you were born. Russian lived in old songs, not your own voice."
            }
            return [
                home,
                "Your cousin knows \(TownStory.of(language).owner.name), who runs the \(Locations.workplace(for: language)). He will give you the counter if you can talk to customers.",
                "The interview is in \(lang), and it starts at nine. The whole family will be watching."
            ]
        case .someContext:
            let course: String
            let town: String
            switch language {
            case .spanish:
                course = "Two years of Spanish class taught you to read a menu, not to talk."
                town = "a small town on the Andalusian coast"
            case .german:
                course = "A German course taught you to read a menu, not to talk."
                town = "a small town in southern Germany"
            case .italian:
                course = "An Italian course taught you to read a menu, not to talk."
                town = "a hill town in Tuscany"
            case .portuguese:
                course = "A Portuguese course taught you to read a menu, not to talk."
                town = "a small town on the coast of Bahia"
            case .tagalog:
                course = "A few Tagalog lessons taught you to read a menu, not to talk."
                town = "a seaside town in Batangas"
            case .korean:
                course = "A semester of Korean taught you to read signs and menus, not to talk."
                town = "a seaside district near Busan"
            case .hindi:
                course = "A few months of Hindi taught you greetings and tea orders, not a conversation."
                town = "an old quarter in Jaipur"
            case .mandarin:
                course = "A Mandarin class taught you tones and basic phrases on paper, not out loud."
                town = "a canal town near Hangzhou"
            case .russian:
                course = "An introductory Russian class taught you the alphabet and a few lines, not a conversation."
                town = "a river town outside Kazan"
            }
            return [
                course,
                "Now you live in \(town). The \(Locations.workplace(for: language)) is hiring, and the job is yours if you can talk to the manager.",
                "The manager wants to interview you in \(lang), and it starts at nine. Your flashcards are still in a drawer."
            ]
        case .followedSomeone:
            return [
                "You came here for someone. The plan changed before the bus even stopped.",
                "Now it’s just you, a suitcase, and a town you chose for the wrong reason.",
                shared
            ]
        case .jobFellThrough:
            return [
                "The offer was real the day you accepted it. The week you landed, it wasn’t.",
                "You could go home. You decided you won’t.",
                shared
            ]
        }
    }

    /// One line fed to the AI partner so replies feel like they know you.
    var aiLine: String {
        switch self {
        case .freshStart: return "Backstory: moved abroad for a fresh start after leaving an old life behind. Broke, hopeful, alone."
        case .followedSomeone: return "Backstory: moved for someone, the plan fell apart, stayed anyway. Broke and on their own."
        case .family: return "Backstory: family roots here, never spoke the language, now learning to speak for themselves. Broke and new."
        case .someContext: return "Backstory: studied the language for years and picked up bits from trips and family. Understands more than they can say, freezes when they try to answer. Broke and trying."
        case .jobFellThrough: return "Backstory: moved for a job that disappeared, chose to stay. Broke and determined."
        }
    }
}

// MARK: - People you meet

struct Contact: Identifiable, Hashable {
    let id: String
    let name: String
    let role: String

    /// The same slots in every town, with that town's people in them. Ids stay fixed so saved progress keeps working.
    static var all: [String: Contact] {
        let town = TownStory.current
        let guide = TutorCharacter.forLanguage(Locations.activeLanguage).name
        let people: [(String, String, String)] = [
            ("sofia", guide, town.guideRole),
            ("pilar", town.neighbor.name, town.neighbor.role),
            ("paco", town.driver.name, town.driver.role),
            ("mateo", town.owner.name, town.owner.role),
            ("lucia", town.flatmate.name, town.flatmate.role),
            ("carmen", town.stallholder.name, town.stallholder.role),
            ("ines", town.regular.name, town.regular.role),
            ("marta", town.quietFriend.name, town.quietFriend.role)
        ]
        return Dictionary(uniqueKeysWithValues: people.map { ($0.0, Contact(id: $0.0, name: $0.1, role: $0.2)) })
    }

    /// Met by clearing a lesson of this kind: the guide in the first, the neighbor over the weather, the driver on the way somewhere.
    private static let grantsByKind: [String: String] = ["you": "sofia", "weather": "pilar", "way": "paco"]

    static func grant(for chapter: StoryChapter) -> String? {
        StoryKind.of(chapter).flatMap { grantsByKind[$0.kind] }
    }
}

// MARK: - Your life, saved

struct LifeState: Codable, Equatable {
    var money: Int = 0
    var homeTier: HomeTier = .rentedRoom
    var contactIDs: [String] = []
    var decisions: [String: String] = [:]
    var job: String = ""
    var jobPay: Int = 0
    var district: String = ""
    var backstory: Backstory?
    /// Chapter ids already paid out, so replays can’t farm money.
    var rewardedChapters: [String] = []
    /// Ids from `HomeCatalog` the player owns (furniture and `paint.*` colors).
    var upgrades: [String] = []
    /// Selected wall color id. Empty means plaster.
    var paint: String = ""
    /// Day the library's daily reading was last claimed.
    var lastReadDay: String = ""
    /// Day key the next rent is taken. Empty until the first visit home.
    var rentDue: String = ""
    /// Rent the landlord took since you last looked, shown once on the home screen.
    var rentNotice: Int = 0
    /// Day you left this town for another language. Rent doesn't run while you're away.
    var awaySince: String = ""
    /// Review shifts worked once the course is done. Each one moves on to the next chapter.
    var reviewsDone: Int = 0

    init() {}

    enum CodingKeys: String, CodingKey {
        case money, homeTier, contactIDs, decisions, job, jobPay, district, backstory, rewardedChapters, upgrades, paint, lastReadDay, rentDue, rentNotice, awaySince, reviewsDone
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        money = try c.decodeIfPresent(Int.self, forKey: .money) ?? 20
        homeTier = try c.decodeIfPresent(HomeTier.self, forKey: .homeTier) ?? .rentedRoom
        contactIDs = try c.decodeIfPresent([String].self, forKey: .contactIDs) ?? []
        decisions = try c.decodeIfPresent([String: String].self, forKey: .decisions) ?? [:]
        job = try c.decodeIfPresent(String.self, forKey: .job) ?? ""
        jobPay = try c.decodeIfPresent(Int.self, forKey: .jobPay) ?? 0
        district = try c.decodeIfPresent(String.self, forKey: .district) ?? ""
        backstory = try c.decodeIfPresent(Backstory.self, forKey: .backstory)
        rewardedChapters = try c.decodeIfPresent([String].self, forKey: .rewardedChapters) ?? []
        upgrades = try c.decodeIfPresent([String].self, forKey: .upgrades) ?? []
        paint = try c.decodeIfPresent(String.self, forKey: .paint) ?? ""
        lastReadDay = try c.decodeIfPresent(String.self, forKey: .lastReadDay) ?? ""
        rentDue = try c.decodeIfPresent(String.self, forKey: .rentDue) ?? ""
        rentNotice = try c.decodeIfPresent(Int.self, forKey: .rentNotice) ?? 0
        awaySince = try c.decodeIfPresent(String.self, forKey: .awaySince) ?? ""
        reviewsDone = try c.decodeIfPresent(Int.self, forKey: .reviewsDone) ?? 0
    }

    var contacts: [Contact] { contactIDs.compactMap { Contact.all[$0] } }
}

/// The "level" the learner can see on their profile.
struct LifePhase {
    let number: Int
    let title: String
    let summary: String

    static func current(scenesPassed: Int, life: LifeState) -> LifePhase {
        let people = life.contactIDs.count
        switch scenesPassed {
        case ..<2:
            return LifePhase(
                number: 1,
                title: "Fresh off the bus",
                summary: people == 0
                    ? "Broke, no connections, and a room that doesn’t feel like yours."
                    : "Still broke, but someone here knows your name now."
            )
        case 2..<4:
            return LifePhase(number: 2, title: "Getting by", summary: "A few faces know you. The rent is almost a worry, not a panic.")
        case 4..<7:
            return LifePhase(number: 3, title: "Putting down roots", summary: "People count on you. You have a routine and a reason to stay.")
        default:
            return LifePhase(number: 4, title: "At home here", summary: "The city answers back, and you answer it.")
        }
    }
}

// MARK: - Choices that matter

struct DecisionOption: Identifiable {
    let id: String
    let title: String
    let detail: String
    let outcome: String
    var money: Int = 0
    var grants: [String] = []
    var job: String?
    var jobPay: Int = 0
    var district: String?
    var homeTier: HomeTier?
}

struct StoryDecision: Identifiable {
    let id: String
    /// The kind of lesson it follows (see StoryKind): "feel", "way", "home", "work".
    let afterKind: String
    let title: String
    let setup: String
    let options: [DecisionOption]
    /// What a learner placed past this point is taken to have chosen. It brings the people and the job, not money.
    let placementDefault: String
}

enum LifeCatalog {
    /// The four forks every town has, told with that town's people and places.
    static func decisions(for language: Language) -> [StoryDecision] {
        let t = TownStory.of(language)
        let guide = TutorCharacter.forLanguage(language).name
        let money = t.currency
        return [
            StoryDecision(
                id: "cafe-help",
                afterKind: "feel",
                title: "A shift at the \(t.shop)",
                setup: "\(t.owner.name) saw you with \(guide). He needs help tonight.",
                options: [
                    DecisionOption(
                        id: "dishes",
                        title: "Kitchen",
                        detail: "More pay. Quiet.",
                        outcome: "You wash up until close. \(t.owner.name) pays you.",
                        money: 40,
                        job: t.kitchenJob,
                        jobPay: 4
                    ),
                    DecisionOption(
                        id: "counter",
                        title: "Counter",
                        detail: "Less pay. People talk to you.",
                        outcome: "Two messy orders. Then he puts you on the list.",
                        money: 10,
                        grants: ["mateo"],
                        job: "Counter helper",
                        jobPay: 8
                    )
                ],
                placementDefault: "counter"
            ),
            StoryDecision(
                id: "room-share",
                afterKind: "way",
                title: "A room, or a savings jar",
                setup: "\(t.flatmate.name) heard you ask for directions three times and laughed with you, not at you. She has a spare room and a cheap deposit.",
                options: [
                    DecisionOption(
                        id: "share",
                        title: "Move in with \(t.flatmate.name)",
                        detail: "Costs \(money.label(50)) now, and rent there is \(money.label(HomeTier.studio.rent)) a week. A real place and a new friend.",
                        outcome: "Her flat has a window that opens. You have a key, and a flatmate who corrects your grammar kindly.",
                        money: -50,
                        grants: ["lucia"],
                        homeTier: .studio
                    ),
                    DecisionOption(
                        id: "save",
                        title: "Keep your room and take a weekend shift",
                        detail: "Rent stays \(money.label(HomeTier.rentedRoom.rent)) a week. \(t.flatmate.name) knows someone who needs a hand: +\(money.label(30)).",
                        outcome: "The room is still bare, but the jar on the shelf is heavier. You thank \(t.flatmate.name) and mean it.",
                        money: 30
                    )
                ],
                placementDefault: "save"
            ),
            StoryDecision(
                id: "neighborhood",
                afterKind: "home",
                title: "Where do you want to be?",
                setup: "You know the town a little now. Two corners keep pulling you back.",
                options: [
                    DecisionOption(
                        id: "oldtown",
                        title: t.busyQuarter.title,
                        detail: "Loud, close, full of regulars.",
                        outcome: t.busyQuarter.outcome,
                        grants: ["ines"],
                        district: t.busyQuarter.district
                    ),
                    DecisionOption(
                        id: "harbor",
                        title: t.quietQuarter.title,
                        detail: "Quiet, pricier, big sky. Costs \(money.label(20)) to settle in.",
                        outcome: t.quietQuarter.outcome,
                        money: -20,
                        grants: ["marta"],
                        district: t.quietQuarter.district
                    )
                ],
                placementDefault: "oldtown"
            ),
            StoryDecision(
                id: "real-work",
                afterKind: "work",
                title: "A real job",
                setup: "Two people want you on their team. You can only say yes to one this season.",
                options: [
                    DecisionOption(
                        id: "stall",
                        title: "Run a stall with \(t.stallholder.name)",
                        detail: "More pay, more talking to strangers.",
                        outcome: "\(t.stallholder.name) hands you a cash box and a stack of paper bags. By noon, half the market knows your name.",
                        grants: ["carmen"],
                        job: t.stallJob,
                        jobPay: 12
                    ),
                    DecisionOption(
                        id: "barista",
                        title: "Take \(t.owner.name)'s steady contract",
                        detail: "Lower pay, bonus up front.",
                        outcome: "Regular hours, a clean apron, a signing bonus. Steady is its own kind of progress.",
                        money: 25,
                        job: t.steadyJob,
                        jobPay: 9
                    )
                ],
                placementDefault: "stall"
            )
        ]
    }

    static func decision(after chapter: StoryChapter) -> StoryDecision? {
        guard let (language, kind) = StoryKind.of(chapter) else { return nil }
        return decisions(for: language).first { $0.afterKind == kind }
    }
}

// MARK: - Earning more than the minimum

struct SceneReward: Equatable {
    struct Line: Equatable { let label: String; let amount: Int }
    var lines: [Line] = []
    var total: Int { lines.reduce(0) { $0 + $1.amount } }
    var newContact: Contact?
    /// A free piece for the room from a friend, so the first shift shows up in your place right away.
    var gift: HomeUpgrade?

    static func == (a: SceneReward, b: SceneReward) -> Bool {
        a.lines == b.lines && a.newContact?.id == b.newContact?.id && a.gift?.id == b.gift?.id
    }
}

enum RewardCalculator {
    private static func padded(_ text: String, language: Language) -> String {
        let tokens = SpeechGrade.words(text, language: language)
        return " " + tokens.joined(separator: " ") + " "
    }

    private static func contains(_ text: String, any phrases: [String], language: Language) -> Bool {
        let normText = SpeechGrade.normalize(text, language: language)
        let pad = padded(text, language: language)
        return phrases.contains { raw in
            let phrase = SpeechGrade.normalize(raw, language: language)
            guard !phrase.isEmpty else { return false }
            if language == .mandarin {
                return normText.replacingOccurrences(of: " ", with: "").contains(phrase.replacingOccurrences(of: " ", with: ""))
            }
            return pad.contains(" \(phrase) ") || normText.contains(phrase)
        }
    }

    /// The pay for a chapter's first clear before tips.
    static func basePay(chapterIndex: Int) -> Int { 25 + chapterIndex * 5 }

    /// First clear of a chapter. Extra politeness and smoothness pay more than the bare minimum.
    static func reward(
        language: Language,
        chapterIndex: Int,
        turns: [SpokenTurn],
        firstTry: Bool,
        recallBeatIDs: Set<String>,
        life: LifeState
    ) -> SceneReward {
        var reward = SceneReward()
        reward.lines.append(.init(label: "Shift pay", amount: basePay(chapterIndex: chapterIndex)))

        let polite = SpeakPath.rules(for: language).polite
        let spoken = turns.filter(\.ok)
        let all = spoken.map(\.heard).joined(separator: " ")
        if let first = spoken.first, contains(first.heard, any: polite.hello, language: language) {
            reward.lines.append(.init(label: "Tip for the hello", amount: 8))
        }
        if contains(all, any: polite.please, language: language) {
            reward.lines.append(.init(label: "Tip for being polite", amount: 6))
        }
        if contains(all, any: polite.thanks, language: language) {
            reward.lines.append(.init(label: "Tip for saying thanks", amount: 8))
        }
        if let last = spoken.last, contains(last.heard, any: polite.goodbye, language: language) {
            reward.lines.append(.init(label: "Tip for the goodbye", amount: 8))
        }
        if firstTry {
            reward.lines.append(.init(label: "Bonus for a smooth shift", amount: 15))
        }
        let recall = turns.filter { recallBeatIDs.contains($0.beatID) }
        if !recall.isEmpty, recall.allSatisfy(\.ok) {
            reward.lines.append(.init(label: "Remembered older lines", amount: 10))
        }
        if life.jobPay > 0 {
            reward.lines.append(.init(label: "\(life.job) pay", amount: life.jobPay))
        }
        if !life.contactIDs.isEmpty {
            reward.lines.append(.init(label: "Word gets around", amount: life.contactIDs.count * 2))
            let visitors = life.perks.visitorBonusPerContact
            if visitors > 0 {
                reward.lines.append(.init(label: "Friends drop by", amount: life.contactIDs.count * visitors))
            }
        }
        let study = life.perks.studyBonus
        if study > 0 {
            reward.lines.append(.init(label: "Study desk", amount: study))
        }
        return reward
    }
}

// MARK: - Old words come back

enum RecallPicker {
    struct Item {
        let beat: PathBeat
        let source: PathTopic
    }

    /// Stable across launches, unlike String.hashValue.
    private static func stableHash(_ s: String) -> Int {
        var h: UInt64 = 5381
        for b in s.utf8 { h = (h &* 33) &+ UInt64(b) }
        return Int(h % 1_000_003)
    }

    /// One line from the chapter just before, one from further back, chosen the same way every time for a given chapter.
    static func beats(for topic: PathTopic, language: Language, count: Int = 2) -> [Item] {
        let all = SpeakPath.topics(for: language)
        guard let index = all.firstIndex(where: { $0.id == topic.id }), index > 0 else { return [] }

        func usable(_ t: PathTopic) -> [(PathPhrase, PathTopic)] {
            t.phrases.filter { !$0.cue.isEmpty && !$0.mustHear.isEmpty }.map { ($0, t) }
        }
        let recent = usable(all[index - 1])
        let older = all[..<(index - 1)].flatMap(usable)
        let seed = stableHash(topic.id)

        var chosen: [(PathPhrase, PathTopic)] = []
        if !recent.isEmpty { chosen.append(recent[seed % recent.count]) }
        let farPool = older.isEmpty ? recent : older
        if !farPool.isEmpty {
            var cursor = seed / 3
            for _ in 0..<farPool.count {
                let candidate = farPool[cursor % farPool.count]
                if !chosen.contains(where: { $0.0.id == candidate.0.id }) {
                    chosen.append(candidate)
                    break
                }
                cursor += 1
            }
        }
        return chosen.prefix(count).map { phrase, source in
            Item(
                beat: PathBeat(
                    id: "recall-\(phrase.id)",
                    ask: phrase.cue,
                    askEnglish: phrase.cueEnglish,
                    accept: [phrase.mustHear.joined(separator: "+")],
                    coach: phrase.line,
                    coachEnglish: phrase.english
                ),
                source: source
            )
        }
    }
}

// MARK: - SettingsStore hooks

@MainActor
extension SettingsStore {
    var lifePhase: LifePhase {
        LifePhase.current(scenesPassed: passedScenes.count, life: life)
    }

    /// Saves the starting point. The opening story marks itself seen when the learner clicks through it.
    func chooseBackstory(_ story: Backstory) {
        life.backstory = story
    }

    /// Pay out the first clear of a chapter. Returns nil on a replay.
    func collectReward(chapter: StoryChapter, chapterIndex: Int, turns: [SpokenTurn], firstTry: Bool, recallBeatIDs: Set<String>) -> SceneReward? {
        if life.rewardedChapters.contains(chapter.id) {
            // A review shift pays half, so going back over old lines is worth it without beating new chapters.
            var extra = SceneReward()
            extra.lines.append(.init(label: "Review shift", amount: max(10, RewardCalculator.basePay(chapterIndex: chapterIndex) / 2)))
            var next = life
            next.money += extra.total
            next.reviewsDone += 1
            life = next
            markPracticedToday()
            return extra
        }
        var reward = RewardCalculator.reward(
            language: language,
            chapterIndex: chapterIndex,
            turns: turns,
            firstTry: firstTry,
            recallBeatIDs: recallBeatIDs,
            life: life
        )
        var next = life
        next.rewardedChapters.append(chapter.id)
        next.money += reward.total
        // Your first shift: Sofía gives you something for the room. You start with nothing, and a friend helps.
        if chapterIndex == 0, let gift = HomeCatalog.upgrade("plant"), !next.owns(gift.id) {
            next.upgrades.append(gift.id)
            reward.gift = gift
        }
        if let id = Contact.grant(for: chapter), !next.contactIDs.contains(id), let contact = Contact.all[id] {
            next.contactIDs.append(id)
            reward.newContact = contact
        }
        life = next
        return reward
    }

    /// Keeping old lines fresh pays a little per line.
    func collectReview(landed: Int) -> Int {
        guard landed > 0 else { return 0 }
        let pay = landed * 2
        life.money += pay
        xp += landed * 2
        markPracticedToday()
        return pay
    }

    /// False when the decision was already made or the player can't pay for this option.
    @discardableResult
    func applyDecision(_ decision: StoryDecision, option: DecisionOption) -> Bool {
        guard life.decisions[decision.id] == nil, life.canAfford(option) else { return false }
        var next = life
        next.decisions[decision.id] = option.id
        // A move you've already outgrown costs nothing. Money isn't floored at zero, so a choice can't erase rent you owe.
        if !next.outgrows(option) { next.money += option.money }
        for id in option.grants where !next.contactIDs.contains(id) { next.contactIDs.append(id) }
        if let job = option.job { next.job = job; next.jobPay = option.jobPay }
        if let district = option.district { next.district = district }
        if let tier = option.homeTier, tier > next.homeTier { next.homeTier = tier }
        life = next
        return true
    }

    /// Spend saved money to move up a home tier.
    @discardableResult
    func upgradeHome() -> Bool {
        guard let next = life.homeTier.next, life.fixedUp, life.money >= next.cost else { return false }
        var updated = life
        updated.money -= next.cost
        updated.homeTier = next
        life = updated
        return true
    }
}

extension HomeTier: Comparable {
    static func < (a: HomeTier, b: HomeTier) -> Bool { a.rawValue < b.rawValue }
}

extension LifeState {
    /// Options that cost money need the cash in hand. Earning options are always open.
    func canAfford(_ option: DecisionOption) -> Bool {
        option.money >= 0 || money >= -option.money || outgrows(option)
    }

    /// A move into a home you already have, or better, costs nothing.
    func outgrows(_ option: DecisionOption) -> Bool {
        option.homeTier.map { $0 <= homeTier } ?? false
    }
}
