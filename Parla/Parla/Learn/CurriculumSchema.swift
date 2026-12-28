import Foundation

/// College-style progression shared across every language in Parla.
enum CurriculumStage: Int, CaseIterable, Identifiable, Codable, Hashable, Comparable {
    case survive = 1
    case dailyLife = 2
    case community = 3
    case culture = 4
    case debate = 5

    var id: Int { rawValue }

    var code: String {
        switch self {
        case .survive: return "101"
        case .dailyLife: return "102"
        case .community: return "201"
        case .culture: return "301"
        case .debate: return "401"
        }
    }

    var title: String {
        switch self {
        case .survive: return "101 · Survive"
        case .dailyLife: return "102 · Daily life"
        case .community: return "201 · Community"
        case .culture: return "301 · Ideas & culture"
        case .debate: return "401 · Nuance & argument"
        }
    }

    var summary: String {
        switch self {
        case .survive: return "First greetings, feelings, weather, getting around"
        case .dailyLife: return "Home, work, yesterday, family, routines, plans"
        case .community: return "Roots, childhood, neighborhoods, traditions, register"
        case .culture: return "Arts, science, technology, comparisons, hypotheticals"
        case .debate: return "Policy, defending a stance, Q&A, sustained arguments"
        }
    }

    static func < (lhs: CurriculumStage, rhs: CurriculumStage) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    /// How much English the scene shows before a miss. Fades so you stop translating and start comprehending.
    enum SceneScaffold: Equatable {
        /// Her line + your reply both in English (first survival chapters).
        case full
        /// No English under her line — you must understand the Spanish. Reply cue still in English.
        case hearFirst
        /// No English for either side until you miss. Story context stays as a situation hint.
        case independent
    }

    var sceneScaffold: SceneScaffold {
        switch self {
        case .survive: return .hearFirst
        case .dailyLife: return .independent
        case .community, .culture, .debate: return .independent
        }
    }
}

/// Shared thematic units: survival foundations and six areas of real conversation.
enum CurriculumUnit: String, CaseIterable, Identifiable, Codable, Hashable {
    case foundation
    case families
    case identities
    case beauty
    case science
    case contemporary
    case global

    var id: String { rawValue }

    var number: Int {
        switch self {
        case .foundation: return 0
        case .families: return 1
        case .identities: return 2
        case .beauty: return 3
        case .science: return 4
        case .contemporary: return 5
        case .global: return 6
        }
    }

    var title: String {
        switch self {
        case .foundation: return "Foundations"
        case .families: return "Home & neighbors"
        case .identities: return "Who you are"
        case .beauty: return "Art & style"
        case .science: return "Tech & discovery"
        case .contemporary: return "Everyday modern life"
        case .global: return "The wider world"
        }
    }

    var subtitle: String {
        switch self {
        case .foundation: return "First days, shelter, work, and daily footing"
        case .families: return "Home towns, childhood, neighbors, civic life"
        case .identities: return "Who you are, heritage, language, holidays"
        case .beauty: return "Visual art, music, architecture, style"
        case .science: return "Phones, discoveries, daily science, trade-offs"
        case .contemporary: return "Careers, routines, leisure, travel, change"
        case .global: return "Environment, history, policy, and persuasion"
        }
    }
}

/// Teach an idea in context, practice recalling it with a hint ladder, then apply it in conversation.
struct PathPhrase: Identifiable, Hashable {
    let id: String
    let english: String
    let line: String
    let mustHear: [String]
    let tip: String
    /// What the other speaker says before you answer. Empty when this card starts the exchange.
    let cue: String
    let cueEnglish: String
    /// Optional handcrafted hint for step 1 of the hint ladder (never reveals the full target sentence).
    let nudge: String
    /// Optional related example for step 3 of the hint ladder.
    let example: String
    /// Part-by-part meanings under the line, e.g. "Tengo = I have · veinte = 20 · años = years".
    /// Critical for languages with no English cognates — don't make the learner guess which chunk is which.
    let gloss: String

    init(
        id: String,
        english: String,
        line: String,
        mustHear: [String],
        tip: String = "",
        cue: String = "",
        cueEnglish: String = "",
        nudge: String = "",
        example: String = "",
        gloss: String = ""
    ) {
        self.id = id
        self.english = english
        self.line = line
        self.mustHear = mustHear
        self.tip = tip
        self.cue = cue
        self.cueEnglish = cueEnglish
        self.nudge = nudge
        self.example = example
        self.gloss = gloss
    }

    /// Bits for UI chips: [("Tengo", "I have"), ("veinte", "20"), …]
    var glossParts: [(part: String, meaning: String)] {
        gloss.split(separator: "·").compactMap { raw in
            let piece = raw.trimmingCharacters(in: .whitespaces)
            guard let eq = piece.firstIndex(of: "=") else { return nil }
            let left = piece[..<eq].trimmingCharacters(in: .whitespaces)
            let right = piece[piece.index(after: eq)...].trimmingCharacters(in: .whitespaces)
            guard !left.isEmpty, !right.isEmpty else { return nil }
            return (String(left), String(right))
        }
    }

    /// Step 1 of the hint ladder: point at the meaning without handing over the line.
    var hintNudge: String {
        if !nudge.isEmpty { return nudge }
        if !cueEnglish.isEmpty && !cue.isEmpty {
            return "They asked \"\(cueEnglish)\" — express: \(english)"
        }
        return "Say in your own words: \(english)"
    }

    /// Step 2 of the hint ladder: simpler framing or grammar note.
    var hintRephrase: String {
        if !tip.isEmpty { return tip }
        return "Meaning to get across: \(english)"
    }

    /// Step 3 of the hint ladder: give an opening piece or pattern without the whole sentence.
    var hintExample: String {
        if !example.isEmpty { return example }
        let words = line.split(whereSeparator: \.isWhitespace).map(String.init)
        if words.count >= 2 {
            return "Starts like: \(words[0])…"
        }
        return tip.isEmpty ? "Think of the phrase for \"\(english)\"" : tip
    }
}

struct PathBeat: Identifiable, Hashable {
    let id: String
    let ask: String
    let askEnglish: String
    /// Accept groups for local fallback grading. Join required pieces with "+".
    let accept: [String]
    let coach: String
    /// Storyline context so the chat phase knows what counts as following the conversation.
    let storyContext: String
    let nudge: String
    let rephrase: String
    let example: String
    /// True when the right answer repeats part of what was just said, like "¿Cuarenta y cinco pesos?" after hearing a price.
    /// Repeating back is how you check you heard right, so it must not be mistaken for parroting the question.
    let confirmsBack: Bool
    /// English for the coached reply, shown under it. Needed when the coach is not one of the topic's phrase lines.
    let coachEnglish: String
    /// Who says the ask on screen. Empty means the guide (Sofía, etc.).
    let askSpeaker: String
    /// Cast id for that speaker (`mateo`, `carmen`…). Empty means the language guide.
    let askCast: String
    /// Optional keyword/scene overlay while this beat is active (e.g. `kw_cafe`).
    let sceneOverlay: String

    init(
        id: String,
        ask: String,
        askEnglish: String,
        accept: [String],
        coach: String,
        storyContext: String = "",
        nudge: String = "",
        rephrase: String = "",
        example: String = "",
        confirmsBack: Bool = false,
        coachEnglish: String = "",
        askSpeaker: String = "",
        askCast: String = "",
        sceneOverlay: String = ""
    ) {
        self.id = id
        self.ask = ask
        self.askEnglish = askEnglish
        self.accept = accept
        self.coach = coach
        self.storyContext = storyContext
        self.nudge = nudge
        self.rephrase = rephrase
        self.example = example
        self.confirmsBack = confirmsBack
        self.coachEnglish = coachEnglish.isEmpty ? (Self.coachEnglishByID[id] ?? "") : coachEnglish
        self.askSpeaker = askSpeaker
        self.askCast = askCast
        self.sceneOverlay = sceneOverlay
    }

    /// English for replies that aren't phrase lines of their own topic, keyed by beat id.
    static let coachEnglishByID: [String: String] = [
        "es-sv-price-q2": "Forty-five euros?",
        "es-sv-price-q3": "A hundred fifty euros?",
        "pt-sv-price-q2": "Forty-five reais?",
        "pt-sv-price-q3": "A hundred fifty reais?",
        "de-sv-price-q2": "Forty-five euros?",
        "de-sv-price-q3": "A hundred fifty euros?",
        "de-sv-clock-q2": "It's half past four",
        "de-sv-clock-q3": "I get off at six",
        "de-sv-clock-q4": "At eight",
        "it-sv-price-q2": "Forty-five euros?",
        "it-sv-price-q3": "A hundred fifty euros?",
        "it-sv-clock-q2": "It's half past five",
        "it-sv-clock-q3": "I get off at six",
        "it-sv-clock-q4": "At eight",
        "fil-sv-price-q2": "Forty-five pesos?",
        "fil-sv-price-q3": "A hundred fifty?",
        "fil-sv-clock-q3": "I leave at six",
        "fil-sv-clock-q4": "At eight",
        "ko-sv-price-q2": "Forty-five thousand won?",
        "ko-sv-price-q3": "A hundred fifty thousand won?",
        "ko-sv-clock-q2": "It's half past five",
        "ko-sv-clock-q3": "I finish at six",
        "ko-sv-clock-q4": "At eight",
        "hi-sv-price-q2": "Forty-five rupees?",
        "hi-sv-price-q3": "A hundred fifty?",
        "hi-sv-clock-q2": "Half past five",
        "hi-sv-clock-q3": "I leave at six",
        "hi-sv-clock-q4": "At eight",
        "zh-sv-price-q2": "Forty-five yuan?",
        "zh-sv-price-q3": "A hundred fifty yuan?",
        "zh-sv-clock-q2": "Half past five",
        "zh-sv-clock-q3": "I get off work at six",
        "zh-sv-clock-q4": "Eight o'clock",
        "ru-sv-price-q2": "Forty-five rubles?",
        "ru-sv-price-q3": "A hundred fifty?",
        "ru-sv-clock-q2": "Half past four",
        "ru-sv-clock-q3": "I finish at six",
        "ru-sv-clock-q4": "At eight",
        "pt-sv-repair-q1": "I didn't understand, or Slower, please",
        "pt-sv-repair-q2": "Can you repeat that, please?, or Slower, please",
        "pt-sv-repair-q3": "Can you repeat that, please?, or Slower, please",
        "pt-sv-repair-q4": "I don't know how to say it in Portuguese, or How do you say this in Portuguese?",
        "pt-feel-q1": "Good, or I'm well",
        "pt-feel-q4": "I'm well, or Good",
        "pt-sv-price-q4": "Three hundred reais?, or It's very expensive",
        "pt-sv-clock-q2": "It's five thirty",
        "pt-sv-clock-q3": "I get off at six",
        "pt-sv-clock-q4": "At eight",
        "pt-sv-shop-q1": "I'm looking for bread, or I'm just looking, thanks",
        "pt-sv-shop-q8": "Do you accept cards?, or Do you accept Pix?",
        "pt-sv-eat-q2": "What do you recommend?, or I'd like the chicken, please",
        "pt-sv-eat-q3": "I'm allergic to seafood, or What's in this dish?",
        "pt-sv-eat-q5": "For here, or To go",
        "pt-sv-desc-q8": "It's a thing you use for cooking, or It looks like a cell phone",
        "pt-sv-trouble-q7": "I'd like a refund, or It doesn't work",
        "fil-wx-q3": "Yes, it's raining",
        "de-wx-q3": "Yes, it's raining",
        "it-wx-q3": "Yes, it's raining",
        "es-work-q3": "I work at…",
        "ap-fam-city-q2": "I prefer the countryside, or I prefer the city",
        "ap-gram-past-q2": "I lived in the countryside",
        "ap-lang-world-q1": "It's spoken in many countries",
        "ap-lang-world-q2": "Many words come from Arabic",
        "ap-lang-world-q3": "Yes, Spanglish is a mix",
        "ap-lang-customs-q1": "The Day of the Dead is celebrated",
        "ap-lang-reg-q3": "You're welcome, thanks for your time",
        "ap-art-visual-q2": "I like bright colors",
        "ap-art-arch-q1": "The church is older than the square",
        "ap-art-arch-q2": "It has iron balconies",
        "ap-art-arch-q3": "I like colonial architecture",
        "ap-art-fash-q3": "I bought the shirt at the market",
        "ap-sci-phone-q2": "I spend a lot of time on social media",
        "ap-sci-every-q2": "The water evaporates",
        "ap-sci-impact-q1": "It creates jobs and also destroys them",
        "ap-gram-subj-q2": "I hope you have luck",
        "ap-cont-health-q1": "I eat more vegetables",
        "ap-glob-global-q1": "They arrive in seconds",
        "ap-glob-policy-q1": "It should invest in transport",
        "ap-glob-policy-q2": "I would build more parks"
    ]

    var hintNudge: String {
        nudge.isEmpty ? "Respond to what they just asked: \(askEnglish)" : nudge
    }

    var hintRephrase: String {
        rephrase.isEmpty ? "Keep it simple — answer \"\(askEnglish)\" using what you practiced here." : rephrase
    }

    var hintExample: String {
        if !example.isEmpty { return example }
        let firstOption = coach
            .replacingOccurrences(of: " or ", with: "|")
            .split(separator: "|")
            .first
            .map { $0.trimmingCharacters(in: CharacterSet(charactersIn: " ,")) } ?? coach
        let words = firstOption.split(whereSeparator: \.isWhitespace).map(String.init)
        if words.count >= 2 {
            return "You could open with \"\(words[0])…\""
        }
        return "Think back to the lines you just learned for \"\(askEnglish)\"."
    }
}

struct PathTopic: Identifiable, Hashable {
    let id: String
    let title: String
    let emoji: String
    let unit: CurriculumUnit
    let stage: CurriculumStage
    /// The situation on the path, written neutrally for any tutor/language.
    let situation: String
    /// Representative lines from this topic, used for review summaries.
    let summaryLines: String
    let sceneAsset: String
    let phrases: [PathPhrase]
    let beats: [PathBeat]

    /// Legacy property aliases so story/UI callers remain clean during migration.
    var tense: String { situation }
    var tensePlain: String { summaryLines }

    init(
        id: String,
        title: String,
        emoji: String,
        unit: CurriculumUnit = .foundation,
        stage: CurriculumStage = .survive,
        situation: String,
        summaryLines: String,
        sceneAsset: String = "",
        phrases: [PathPhrase],
        beats: [PathBeat]
    ) {
        self.id = id
        self.title = title
        self.emoji = emoji
        self.unit = unit
        self.stage = stage
        self.situation = situation
        self.summaryLines = summaryLines
        self.sceneAsset = sceneAsset
        self.phrases = phrases
        self.beats = beats
    }

    init(
        id: String,
        title: String,
        emoji: String,
        unit: CurriculumUnit = .foundation,
        stage: CurriculumStage = .survive,
        tense: String,
        tensePlain: String,
        sceneAsset: String = "",
        phrases: [PathPhrase],
        beats: [PathBeat]
    ) {
        self.init(
            id: id,
            title: title,
            emoji: emoji,
            unit: unit,
            stage: stage,
            situation: tense,
            summaryLines: tensePlain,
            sceneAsset: sceneAsset,
            phrases: phrases,
            beats: beats
        )
    }
}

extension PathTopic {
    /// English for a beat's coached reply. Coaches can offer two answers ("X, or Y") or open with a yes or no, so each part is matched on its words.
    func replyEnglish(for beat: PathBeat, language: Language) -> [String] {
        if !beat.coachEnglish.isEmpty {
            return SpeechGrade.coachOptions(beat.coachEnglish)
        }
        if let exact = phrases.first(where: { $0.line == beat.coach }) { return [exact.english] }
        let key = { (text: String) in SpeechGrade.words(text, language: language).joined(separator: " ") }
        let known = phrases.map { (key($0.line), $0.english) }
        let found: [String] = SpeechGrade.coachOptions(beat.coach).compactMap { option in
            let words = SpeechGrade.words(option, language: language)
            let full = words.joined(separator: " ")
            let rest = words.dropFirst().joined(separator: " ")
            return known.first { $0.0 == full || (!rest.isEmpty && $0.0 == rest) }?.1
        }
        if !found.isEmpty { return found }
        if language == .spanish, let mapped = SpanishAP.coachEnglish[beat.id] {
            return SpeechGrade.coachOptions(mapped)
        }
        return []
    }
}

struct SpokenTurn: Identifiable, Equatable {
    let id = UUID()
    let beatID: String
    let ask: String
    let heard: String
    let coach: String
    let ok: Bool
    var followedStory: Bool = true
    var tutorNote: String = ""
}

struct DialogueNote: Identifiable, Equatable {
    var id: String { "\(issue)|\(heard)|\(say)|\(why)" }
    let issue: String
    let heard: String
    let say: String
    let why: String
}

/// One fill-the-blank item for Time machine warm-ups.
struct TenseItem: Identifiable, Hashable {
    let id: Int
    let sentence: String
    let cue: String
    let options: [String]
    let answer: String
    let tense: String
}

/// Optional per-language linguistic rules, hints, and polite-word bonuses.
/// Keeping these out of the shared grading engine lets every language share one progression and plug in only what it needs.
struct LanguageRules {
    struct Polite {
        let hello: [String]
        let please: [String]
        let thanks: [String]
        let goodbye: [String]
    }

    var optionalWords: Set<String> = []
    var polarityWords: Set<String> = []
    var articleGroups: [[String]] = []
    var speakerAdjectives: [String: String] = [:]
    var speakerVerbsRegex: String = ""
    var speakerAdverbsRegex: String = ""
    var notGender: Set<String> = []
    var feminineTokens: Set<String> = []
    var masculineTokens: Set<String> = []
    var neuterTokens: Set<String> = []
    var polite = Polite(hello: [], please: [], thanks: [], goodbye: [])
    var tenseItems: [TenseItem] = []

    /// Script-specific STT tolerances (e.g. Spanish ll/y, German ß/ss, Russian е/ё).
    var sttFold: ((String) -> String)? = nil
    /// Recognizes swapped gender forms so they don't pass as 1-letter typos.
    var isGenderSwap: ((String, String) -> Bool)? = nil
    /// Recognizes swapped verb inflections so they don't pass as 1-letter typos.
    var isConjugationSwap: ((String, String) -> Bool)? = nil
    /// Optional extra suffix acceptance on stems (e.g. Korean particles, Russian cases).
    var wordSuffixAccepts: ((_ word: String, _ token: String) -> Bool)? = nil
    /// Optional offline coach notes for common beginner traps in this language.
    var localNotes: ((_ topic: PathTopic, _ turns: [SpokenTurn]) -> [DialogueNote])? = nil
    /// Rewrites first-person agreeing adjectives/verbs to match speaker gender.
    var speakerRewrite: ((_ text: String, _ feminine: Bool) -> String)? = nil

    static let empty = LanguageRules()
}
