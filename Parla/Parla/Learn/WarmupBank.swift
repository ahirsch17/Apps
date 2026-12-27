import Foundation

/// Warm-up games. They run before a place's speaking drill.
/// They pay XP and stars, never phrase reps, so they can't replace speaking.
enum WarmupGame: String, CaseIterable, Identifiable {
    case match
    case ear
    case order
    case tense

    var id: String { rawValue }

    var title: String {
        switch self {
        case .match: return "Word match"
        case .ear: return "Ear check"
        case .order: return "Word order"
        case .tense: return "Time machine"
        }
    }

    var symbol: String {
        switch self {
        case .match: return "rectangle.on.rectangle"
        case .ear: return "ear.fill"
        case .order: return "arrow.left.arrow.right"
        case .tense: return "clock.arrow.circlepath"
        }
    }

    func blurb(for language: Language) -> String {
        switch self {
        case .match: return "Read it. Pick the meaning."
        case .ear: return "Hear it. Pick the meaning."
        case .order: return "Put the words in order."
        case .tense: return "Past, now or later?"
        }
    }

    var blurb: String { blurb(for: .spanish) }

    /// Key for the best-star record. Each game is kept per place, except time machine, which is per language.
    func key(for topic: PathTopic, language: Language = .spanish) -> String {
        switch self {
        case .tense: return language == .spanish ? "tense" : "tense.\(language.rawValue)"
        default: return rawValue + "." + topic.id
        }
    }

    /// Time machine runs for any language that supplies tense items in its `LanguageRules`.
    func isAvailable(for language: Language) -> Bool {
        switch self {
        case .tense: return !SpeakPath.rules(for: language).tenseItems.isEmpty
        default: return true
        }
    }
}

/// One question in a warm-up round. `answer` is always one of `options`.
struct WarmupQuestion: Identifiable, Hashable {
    let id: String
    /// The learner's item this question tests: a phrase id, or "tense-N" for time machine.
    let itemID: String
    let prompt: String
    let cue: String?
    let options: [String]
    let answer: String
    let explanation: String
    var audio: String? = nil
    var isReview: Bool = false
}

/// What a finished round is worth. Stars are the best so far on this game.
struct WarmupResult: Equatable {
    let stars: Int
    let improved: Bool
    let xpEarned: Int
}

enum WarmupBank {
    static let roundSize = 8
    static let maxOptions = 4
    static let newBestBonus = 10

    static let preterite = "preterite (a finished past action)"
    static let imperfect = "imperfect (an ongoing or repeated past)"
    static let present = "present"
    static let future = "future"

    static func stars(correct: Int, total: Int) -> Int {
        guard total > 0, correct > 0 else { return 0 }
        let share = Double(correct) / Double(total)
        if correct == total { return 3 }
        if share >= 0.75 { return 2 }
        if share >= 0.5 { return 1 }
        return 0
    }

    static func xp(forStreak streak: Int) -> Int {
        2 + min(max(streak, 1) / 2, 3)
    }

    static let masteryStreak = 2

    static func updatedMiss(_ state: Int?, correct: Bool) -> Int? {
        if !correct { return 0 }
        guard let state else { return nil }
        let next = state + 1
        return next >= masteryStreak ? nil : next
    }

    static func meaningOptions(for phrase: PathPhrase, in topic: PathTopic, language: Language) -> [String]? {
        let answer = phrase.english
        let sameTopic = topic.phrases.map(\.english)
        let everywhere = SpeakPath.topics(for: language).flatMap { $0.phrases.map(\.english) }
        var pool: [String] = []
        for candidate in (sameTopic.shuffled() + everywhere.shuffled()) where candidate != answer && !pool.contains(candidate) {
            pool.append(candidate)
            if pool.count == maxOptions - 1 { break }
        }
        guard pool.count == maxOptions - 1 else { return nil }
        return ([answer] + pool).shuffled()
    }

    private static func reviewFirst(_ questions: [WarmupQuestion], due: Set<String>) -> [WarmupQuestion] {
        let marked = questions.map { question -> WarmupQuestion in
            var copy = question
            copy.isReview = due.contains(question.itemID)
            return copy
        }
        return marked.filter(\.isReview).shuffled() + marked.filter { !$0.isReview }.shuffled()
    }

    static func matchQuestions(for topic: PathTopic, language: Language) -> [WarmupQuestion] {
        topic.phrases.compactMap { phrase in
            guard let options = meaningOptions(for: phrase, in: topic, language: language) else { return nil }
            let spoken = SpeechGrade.forSpeaker(phrase.line, language: language)
            return WarmupQuestion(
                id: phrase.id,
                itemID: phrase.id,
                prompt: spoken,
                cue: nil,
                options: options,
                answer: phrase.english,
                explanation: "“\(spoken)” means “\(phrase.english)”."
            )
        }
    }

    static func earQuestions(for topic: PathTopic, language: Language) -> [WarmupQuestion] {
        topic.phrases.compactMap { phrase in
            guard let options = meaningOptions(for: phrase, in: topic, language: language) else { return nil }
            let spoken = SpeechGrade.forSpeaker(phrase.line, language: language)
            return WarmupQuestion(
                id: "ear-" + phrase.id,
                itemID: phrase.id,
                prompt: "Listen",
                cue: "Tap play to hear it again",
                options: options,
                answer: phrase.english,
                explanation: "“\(spoken)” means “\(phrase.english)”." ,
                audio: spoken
            )
        }
    }

    /// Word order options drop punctuation and all capitals so capitalization never gives the answer away.
    static func orderTokens(_ line: String, language: Language = .spanish) -> [String] {
        let punctuation = "¿?¡!.,;:…\"“”()—–。，？！、।"
        let stripped = String(String.UnicodeScalarView(
            line.unicodeScalars.filter { !punctuation.unicodeScalars.contains($0) }
        ))
        if language == .mandarin {
            return SpeechGrade.words(stripped, language: .mandarin)
        }
        return stripped
            .split(separator: " ")
            .map { $0.lowercased() }
    }

    static func sentenceCase(_ text: String) -> String {
        guard let first = text.first else { return text }
        return first.uppercased() + text.dropFirst()
    }

    private static func isRotation(_ a: [String], of b: [String]) -> Bool {
        guard a.count == b.count, !a.isEmpty else { return false }
        return (1..<b.count).contains { Array(b[$0...] + b[..<$0]) == a }
    }

    static func orderQuestions(for topic: PathTopic, language: Language) -> [WarmupQuestion] {
        let sep = language == .mandarin ? "" : " "
        return topic.phrases.compactMap { phrase -> WarmupQuestion? in
            let line = SpeechGrade.forSpeaker(phrase.line, language: language)
            let tokens = orderTokens(line, language: language)
            guard tokens.count >= 3 else { return nil }
            let answer = tokens.joined(separator: sep)

            var wrong: [String] = []
            for _ in 0..<80 where wrong.count < maxOptions - 1 {
                let order = tokens.shuffled()
                let candidate = order.joined(separator: sep)
                if candidate != answer, !wrong.contains(candidate), !isRotation(order, of: tokens) {
                    wrong.append(candidate)
                }
            }
            guard wrong.count == maxOptions - 1 else { return nil }

            return WarmupQuestion(
                id: "order-" + phrase.id,
                itemID: phrase.id,
                prompt: phrase.english,
                cue: "Pick the right word order",
                options: ([answer] + wrong).shuffled().map(sentenceCase),
                answer: sentenceCase(answer),
                explanation: "“\(line)” is the order that means “\(phrase.english)”."
            )
        }
    }

    static func tenseRound(for language: Language = .spanish, due: Set<String>, count: Int = roundSize) -> [WarmupQuestion] {
        let items = tenseItems(for: language)
        let prefix = language == .spanish ? "tense-" : "tense-\(language.rawValue)-"
        let dueItems = items.filter { due.contains("\(prefix)\($0.id)") }.shuffled()
        let rest = items.filter { !due.contains("\(prefix)\($0.id)") }.shuffled()
        let size = max(count, dueItems.count)
        return (dueItems + rest).prefix(size).map { item in
            let id = "\(prefix)\(item.id)"
            return WarmupQuestion(
                id: id,
                itemID: id,
                prompt: item.sentence,
                cue: item.cue,
                options: item.options.shuffled(),
                answer: item.answer,
                explanation: "“\(item.answer)” is the \(item.tense) here.",
                isReview: due.contains(id)
            )
        }
    }

    static func tenseQuestions(for language: Language = .spanish, count: Int = roundSize) -> [WarmupQuestion] {
        tenseRound(for: language, due: [], count: count)
    }

    static func tenseItems(for language: Language = .spanish) -> [TenseItem] {
        SpeakPath.rules(for: language).tenseItems
    }

    static var tenseItems: [TenseItem] { tenseItems(for: .spanish) }

    static func isPlayable(_ game: WarmupGame, topic: PathTopic, language: Language) -> Bool {
        !questions(for: game, topic: topic, language: language).isEmpty
    }

    static func questions(for game: WarmupGame, topic: PathTopic, language: Language, due: Set<String> = []) -> [WarmupQuestion] {
        switch game {
        case .match: return reviewFirst(matchQuestions(for: topic, language: language), due: due)
        case .ear: return reviewFirst(earQuestions(for: topic, language: language), due: due)
        case .order: return reviewFirst(orderQuestions(for: topic, language: language), due: due)
        case .tense: return tenseRound(for: language, due: due)
        }
    }
}
