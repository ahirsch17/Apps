import Foundation

/// "Meet the family": what you need to get through a first visit to a friend's family.
/// Seven short lessons, then a dinner where anyone can ask anything they covered.
///
/// The outline (who asks what, and which line answers it) is shared. Each language only supplies its own wording,
/// in `FamilyWords.swift`, so a fix to the flow reaches all nine.
enum FamilyTopics {
    static let idPart = "-meet-"

    static func topics(for language: Language) -> [PathTopic] {
        if let hit = cache[language] { return hit }
        let built = build(language)
        cache[language] = built
        return built
    }

    static func isFamily(_ topic: PathTopic) -> Bool { topic.id.contains(idPart) }
    static func isDinner(_ topic: PathTopic) -> Bool { topic.id.hasSuffix("\(idPart)dinner") }

    /// How many questions one dinner asks.
    static let dinnerLength = 8

    /// A fresh dinner: different questions, in different words, each time.
    /// It opens at the door, ends with goodbye, and always includes one moment where you get lost.
    static func dinner(from topic: PathTopic) -> [PathBeat] {
        let byAsk = Dictionary(grouping: topic.beats, by: { askKey($0.id) })
        func pick(_ keys: [String], _ count: Int) -> [PathBeat] {
            keys.shuffled().prefix(count).compactMap { byAsk[$0]?.randomElement() }
        }
        return pick(["in", "glad", "what"], 1)
            + pick(["friends", "sibs", "how", "long", "speak"], 2)
            + pick(["like", "want", "eat", "toast", "meat"], 2)
            + pick(["fast", "mumble", "idiom"], 1)
            + pick(["busy", "plates", "pile", "need"], 1)
            + pick(["nice", "goodtime", "comeback", "night"], 1)
    }

    /// The same question in other words, so a replay isn't the same recording twice.
    static func reworded(_ beat: PathBeat, language: Language) -> PathBeat {
        guard beat.id.contains(idPart), let dinner = topics(for: language).last else { return beat }
        let key = askKey(beat.id)
        return dinner.beats.filter { askKey($0.id) == key }.randomElement() ?? beat
    }

    /// "Sorry?", "Again, please" and "Slower, please" are real answers at a real table: whoever asked just says it again.
    static func asksForRepeat(_ text: String, language: Language) -> Bool {
        let pack = FamilyWords.pack(language)
        return ["lost", "again", "slow"].contains { key in
            guard let line = pack.lines[key] else { return false }
            return SpeechGrade.matchesAny(text, accept: line.accept, language: language)
        }
    }

    // MARK: Outline

    private struct Ask {
        let key: String
        let english: String
        let who: Relative
        /// Line keys that answer it. The first is the one that gets coached.
        let answers: [String]
        var confirms = false
    }

    private struct Lesson {
        let key: String
        let title: String
        let emoji: String
        let situation: String
        let scene: String
        let lines: [String]
        let asks: [Ask]
    }

    private enum Relative: String {
        case carmen, mateo, pilar, paco, lucia, dani

        var name: String {
            switch self {
            case .carmen: return "Mom"
            case .mateo: return "Dad"
            case .pilar: return "Grandma"
            case .paco: return "Grandpa"
            case .lucia: return "Sister"
            case .dani: return "Cousin"
            }
        }
    }

    private static let english: [String: String] = [
        "meet": "Nice to meet you all", "thanks": "Thank you for having me", "gift": "This is for you", "home": "Your home is lovely",
        "together": "Yes, we're friends", "name": "What's your name?", "call": "What should I call you?", "sibs": "I have a brother and a sister",
        "met": "We met through friends", "years": "For two years", "happy": "We get along really well", "learning": "I'm learning so I can talk with you",
        "good": "It's delicious", "more": "A little more, please", "full": "I'm full, thank you", "cheers": "Cheers!", "nomeat": "I don't eat meat",
        "help": "Can I help?", "where": "Where does this go?", "dishes": "I'll wash the dishes", "bath": "Where's the bathroom?",
        "lost": "Sorry, I didn't understand", "again": "Can you say that again?", "slow": "Slower, please", "still": "I'm still learning", "mean": "What does that mean?",
        "bye": "Thank you for everything", "fun": "I had a great time", "soon": "See you soon", "night": "Good night"
    ]

    private static let outline: [Lesson] = [
        Lesson(key: "door", title: "At the door", emoji: "🚪", situation: "A friend's family opens the door",
               scene: "scene_family_door", lines: ["meet", "thanks", "gift", "home"], asks: [
                Ask(key: "in", english: "Come in, come in!", who: .carmen, answers: ["thanks", "meet"]),
                Ask(key: "glad", english: "We finally get to meet you!", who: .pilar, answers: ["meet"], confirms: true),
                Ask(key: "what", english: "What's this?", who: .carmen, answers: ["gift"]),
                Ask(key: "house", english: "This is our house.", who: .mateo, answers: ["home"])
               ]),
        Lesson(key: "who", title: "Who's who", emoji: "👋", situation: "Everyone wants to know who you are",
               scene: "scene_family_room", lines: ["together", "name", "call", "sibs"], asks: [
                Ask(key: "friends", english: "Are you two friends?", who: .paco, answers: ["together"]),
                Ask(key: "cousin", english: "Hi! I'm the cousin.", who: .dani, answers: ["name", "meet"]),
                Ask(key: "granny", english: "This is Grandma.", who: .lucia, answers: ["call", "meet"]),
                Ask(key: "sibs", english: "Do you have brothers or sisters?", who: .pilar, answers: ["sibs"])
               ]),
        Lesson(key: "two", title: "Good friends", emoji: "🤝", situation: "They ask how you know each other",
               scene: "scene_family_room", lines: ["met", "years", "happy", "learning"], asks: [
                Ask(key: "how", english: "How did you two meet?", who: .carmen, answers: ["met"]),
                Ask(key: "long", english: "How long have you known each other?", who: .mateo, answers: ["years"]),
                Ask(key: "content", english: "Do you two get along?", who: .pilar, answers: ["happy"]),
                Ask(key: "speak", english: "You speak our language!", who: .paco, answers: ["learning", "still"])
               ]),
        Lesson(key: "table", title: "At the table", emoji: "🍽️", situation: "Dinner is served, and there is a lot of it",
               scene: "scene_family_table", lines: ["good", "more", "full", "cheers", "nomeat"], asks: [
                Ask(key: "like", english: "Do you like it?", who: .pilar, answers: ["good"]),
                Ask(key: "want", english: "Do you want more?", who: .carmen, answers: ["more", "full"]),
                Ask(key: "eat", english: "Eat, eat some more!", who: .pilar, answers: ["full", "more"]),
                Ask(key: "toast", english: "Cheers!", who: .paco, answers: ["cheers"], confirms: true),
                Ask(key: "meat", english: "Would you like some meat?", who: .mateo, answers: ["nomeat"])
               ]),
        Lesson(key: "help", title: "Helping out", emoji: "🍳", situation: "Get up and help, and they'll love you",
               scene: "scene_family_kitchen", lines: ["help", "where", "dishes", "bath"], asks: [
                Ask(key: "busy", english: "There's so much to do!", who: .carmen, answers: ["help"]),
                Ask(key: "plates", english: "Here, take these plates.", who: .mateo, answers: ["where"]),
                Ask(key: "pile", english: "Look at all these dishes!", who: .carmen, answers: ["dishes", "help"]),
                Ask(key: "need", english: "Do you need anything?", who: .lucia, answers: ["bath"])
               ]),
        Lesson(key: "lost", title: "When you're lost", emoji: "🤔", situation: "They talk fast. These lines save you",
               scene: "scene_family_table", lines: ["lost", "again", "slow", "still", "mean"], asks: [
                Ask(key: "fast", english: "So yesterday we went to the market, and you'll never guess who we ran into.", who: .lucia, answers: ["lost", "again", "slow"]),
                Ask(key: "mumble", english: "Pass me that thing over there, next to the other one.", who: .paco, answers: ["again", "lost", "slow"]),
                Ask(key: "toofast", english: "Am I talking too fast?", who: .dani, answers: ["slow"]),
                Ask(key: "praise", english: "You speak really well!", who: .pilar, answers: ["still"]),
                Ask(key: "idiom", english: "", who: .paco, answers: ["mean", "lost"])
               ]),
        Lesson(key: "bye", title: "Saying goodbye", emoji: "👋", situation: "Leave so they ask you back",
               scene: "scene_family_door", lines: ["bye", "fun", "soon", "night"], asks: [
                Ask(key: "nice", english: "It was so nice having you here.", who: .carmen, answers: ["bye", "fun"]),
                Ask(key: "goodtime", english: "Did you have a good time?", who: .mateo, answers: ["fun"]),
                Ask(key: "comeback", english: "Come back soon!", who: .pilar, answers: ["soon", "bye"]),
                Ask(key: "night", english: "Good night!", who: .paco, answers: ["night"], confirms: true)
               ])
    ]

    // MARK: Build

    private static var cache: [Language: [PathTopic]] = [:]

    private static func code(_ language: Language) -> String {
        switch language {
        case .spanish: return "es"
        case .portuguese: return "pt"
        case .german: return "de"
        case .italian: return "it"
        case .tagalog: return "fil"
        case .korean: return "ko"
        case .hindi: return "hi"
        case .mandarin: return "zh"
        case .russian: return "ru"
        }
    }

    /// "it-meet-q-want-2" → "want"
    private static func askKey(_ id: String) -> String {
        let parts = id.split(separator: "-")
        return parts.count >= 2 ? String(parts[parts.count - 2]) : id
    }

    private static func build(_ language: Language) -> [PathTopic] {
        let pack = FamilyWords.pack(language)
        let prefix = code(language) + "-meet"

        func phrase(_ key: String) -> PathPhrase? {
            guard let words = pack.lines[key], let meaning = english[key] else { return nil }
            return PathPhrase(id: "\(prefix)-\(key)", english: meaning, line: words.line, mustHear: words.hear,
                              tip: words.tip, gloss: words.gloss)
        }
        func beats(_ ask: Ask, limit: Int?) -> [PathBeat] {
            let wordings = pack.asks[ask.key] ?? []
            let answers = ask.answers.compactMap { key in pack.lines[key].map { (key, $0) } }
            return wordings.prefix(limit ?? wordings.count).enumerated().map { index, wording in
                PathBeat(
                    id: "\(prefix)-q-\(ask.key)-\(index)",
                    ask: wording.text,
                    askEnglish: wording.english ?? ask.english,
                    accept: answers.flatMap { $0.1.accept },
                    coach: answers.map { $0.1.line }.joined(separator: ", or "),
                    confirmsBack: ask.confirms,
                    coachEnglish: answers.compactMap { english[$0.0] }.joined(separator: ", or "),
                    askSpeaker: ask.who.name,
                    askCast: ask.who.rawValue
                )
            }
        }

        var out = outline.map { lesson in
            let phrases = lesson.lines.compactMap(phrase)
            return PathTopic(
                id: "\(prefix)-\(lesson.key)", title: lesson.title, emoji: lesson.emoji,
                situation: lesson.situation,
                summaryLines: phrases.map(\.line).joined(separator: " "),
                sceneAsset: lesson.scene,
                phrases: phrases,
                beats: lesson.asks.flatMap { beats($0, limit: 1) }
            )
        }
        let all = outline.flatMap(\.lines).compactMap(phrase)
        out.append(PathTopic(
            id: "\(prefix)-dinner", title: "Family dinner", emoji: "🥂",
            situation: "The whole family, all at once. No words on screen unless you ask",
            summaryLines: all.prefix(6).map(\.line).joined(separator: " "),
            sceneAsset: "scene_family_table",
            phrases: all,
            beats: outline.flatMap(\.asks).flatMap { beats($0, limit: nil) }
        ))
        return out
    }
}
