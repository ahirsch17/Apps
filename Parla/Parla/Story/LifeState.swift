import Foundation

// MARK: - Where you live

enum HomeTier: Int, Codable, CaseIterable {
    case rentedRoom, studio, flat, seasideHouse

    var title: String { title(in: Locations.activeLanguage) }

    /// The dream home is different in every town, so a list of towns names each one its own way.
    func title(in language: Language) -> String {
        switch self {
        case .rentedRoom: return "Your first room"
        case .studio: return "A small studio"
        case .flat: return "A sunny flat"
        case .seasideHouse: return TownStory.of(language).dreamHome.title
        }
    }

    var blurb: String {
        switch self {
        case .rentedRoom: return "A small room above the \(TownStory.current.shop). Make it yours."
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

    /// What has to be done here before you can move up to the next home.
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

/// How much of the language you came with. Set from the level question. The other cases stay so saved progress still decodes.
enum Backstory: String, Codable {
    case freshStart, followedSomeone, family, jobFellThrough, someContext

    /// One line fed to the AI partner so replies feel like they know you.
    var aiLine: String {
        switch self {
        case .freshStart: return "Backstory: new in town and new to the language. Hopeful and curious."
        case .followedSomeone: return "Backstory: moved for someone, the plan fell apart, stayed anyway."
        case .family: return "Backstory: family roots here, never spoke the language, now learning to speak for themselves."
        case .someContext: return "Backstory: new in town, and already knows some of the language. Understands more than they can say."
        case .jobFellThrough: return "Backstory: moved for a job that disappeared, chose to stay. Determined."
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
    /// Repeat conversations finished once the course is done. Each one moves on to the next chapter.
    var reviewsDone: Int = 0

    init() {}

    enum CodingKeys: String, CodingKey {
        case money, homeTier, contactIDs, decisions, job, jobPay, district, backstory, rewardedChapters, upgrades, paint, lastReadDay, reviewsDone
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        // Homes used to charge rent, which could leave a save below zero. Nobody owes anything now.
        money = max(0, try c.decodeIfPresent(Int.self, forKey: .money) ?? 20)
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
                    ? "A new town, and everyone still to meet."
                    : "Someone here knows your name now."
            )
        case 2..<4:
            return LifePhase(number: 2, title: "Getting by", summary: "A few faces know you, and you can answer them.")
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
                title: "A hand at the \(t.shop)",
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
                title: "A new room, or your own",
                setup: "\(t.flatmate.name) heard you ask for directions three times and laughed with you, not at you. She has a spare room.",
                options: [
                    DecisionOption(
                        id: "share",
                        title: "Move in with \(t.flatmate.name)",
                        detail: "Costs \(money.label(50)) to move. A bigger place and a new friend.",
                        outcome: "Her flat has a window that opens. You have a key, and a flatmate who corrects your grammar kindly.",
                        money: -50,
                        grants: ["lucia"],
                        homeTier: .studio
                    ),
                    DecisionOption(
                        id: "save",
                        title: "Keep your room and help out this weekend",
                        detail: "\(t.flatmate.name) knows someone who needs a hand: +\(money.label(30)).",
                        outcome: "The jar on the shelf is heavier. You thank \(t.flatmate.name) and mean it.",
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
    /// A free piece for the room from a friend, so the first conversation shows up in your place right away.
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
        reward.lines.append(.init(label: "Conversation", amount: basePay(chapterIndex: chapterIndex)))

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
            reward.lines.append(.init(label: "First try", amount: 15))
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

    func chooseBackstory(_ story: Backstory) {
        life.backstory = story
    }

    /// Pay out the first clear of a chapter. Returns nil on a replay.
    func collectReward(chapter: StoryChapter, chapterIndex: Int, turns: [SpokenTurn], firstTry: Bool, recallBeatIDs: Set<String>) -> SceneReward? {
        if life.rewardedChapters.contains(chapter.id) {
            // A repeat conversation earns half, so going back over old lines is worth it without beating new chapters.
            var extra = SceneReward()
            extra.lines.append(.init(label: "Practiced again", amount: max(10, RewardCalculator.basePay(chapterIndex: chapterIndex) / 2)))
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
        // After your first conversation the guide gives you something for the room.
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
        // A move you've already outgrown costs nothing.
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
