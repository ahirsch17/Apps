import Foundation

/// Saved progress for deep talk. Stored per language inside DeepProgress or scoped by topic/language key.
struct DeepProgress: Codable, Equatable {
    /// Topic id to the best rating the examiner has given it.
    var ratings: [String: String] = [:]
    /// Topics passed: C1 or higher with enough of the learner's own turns.
    var passed: Set<String> = []
    /// Set once any conversation passes. The scripted path has no end, so this only marks the first pass.
    var finishReached = false
    /// Words and phrases the tutor used, saved for review.
    var vocab: [String] = []

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        ratings = try c.decodeIfPresent([String: String].self, forKey: .ratings) ?? [:]
        passed = try c.decodeIfPresent(Set<String>.self, forKey: .passed) ?? []
        finishReached = try c.decodeIfPresent(Bool.self, forKey: .finishReached) ?? false
        vocab = try c.decodeIfPresent([String].self, forKey: .vocab) ?? []
    }
}

/// The tutor's optional `vocab` list, read separately from the reply.
struct DeepVocabulary: Decodable {
    let vocab: [KeyPhrase]

    enum CodingKeys: String, CodingKey { case vocab }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        vocab = (try? c.decodeIfPresent([KeyPhrase].self, forKey: .vocab)) ?? []
    }
}

/// The examiner's rating. `passed` is set in code from the rating and the learner's turn count, never from the model.
struct DeepAssessment: Decodable, Identifiable {
    var id = UUID()
    let rating: String
    let fluency: Int
    let accuracy: Int
    let range: Int
    let coherence: Int
    let summary: String
    let strengths: [String]
    let gaps: [String]
    var passed = false
    /// The learner's own turns in the rated conversation. Explains a high rating that didn't count.
    var learnerTurns = 0

    enum CodingKeys: String, CodingKey {
        case rating, fluency, accuracy, range, coherence, summary, strengths, gaps
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        rating = DeepTalk.normalizeRating((try? c.decode(String.self, forKey: .rating)) ?? "")
        fluency = Self.score(c, .fluency)
        accuracy = Self.score(c, .accuracy)
        range = Self.score(c, .range)
        coherence = Self.score(c, .coherence)
        summary = (try? c.decode(String.self, forKey: .summary)) ?? ""
        strengths = (try? c.decode([String].self, forKey: .strengths)) ?? []
        gaps = (try? c.decode([String].self, forKey: .gaps)) ?? []
    }

    /// 1 to 5 when the examiner gave a score, 0 when it was missing (the chip is hidden).
    private static func score(_ c: KeyedDecodingContainer<CodingKeys>, _ key: CodingKeys) -> Int {
        if let n = try? c.decode(Int.self, forKey: key) { return min(5, max(1, n)) }
        if let d = try? c.decode(Double.self, forKey: key) { return min(5, max(1, Int(d.rounded()))) }
        if let s = try? c.decode(String.self, forKey: key),
           let d = Double(s.trimmingCharacters(in: .whitespaces)) {
            return min(5, max(1, Int(d.rounded())))
        }
        return 0
    }
}

enum DeepTalk {
    /// A rating needs enough of the learner's own sentences to judge. Short chats can't pass.
    static let minLearnerTurns = 8
    static let passingRatings: Set<String> = ["C1", "C2"]

    /// Accepts "C1", "c1 (high)", "C1+" and similar. Anything else becomes "Unrated".
    static func normalizeRating(_ raw: String) -> String {
        let upper = raw.uppercased().trimmingCharacters(in: .whitespacesAndNewlines)
        for rating in ["C2", "C1", "B2", "B1"] where upper.hasPrefix(rating) {
            return rating
        }
        return "Unrated"
    }

    /// Higher is better. Unrated is 0.
    static func rank(_ rating: String) -> Int {
        ["B1", "B2", "C1", "C2"].firstIndex(of: rating).map { $0 + 1 } ?? 0
    }

    static func passes(rating: String, learnerTurns: Int) -> Bool {
        learnerTurns >= minLearnerTurns && passingRatings.contains(rating)
    }

    static func learnerTurns(_ messages: [ChatMessage]) -> Int {
        messages.filter { $0.role == .user && $0.text != "…" }.count
    }

    static func decodeAssessment(_ content: String) throws -> DeepAssessment {
        try JSONDecoder().decode(DeepAssessment.self, from: Data(content.utf8))
    }

    static func tutorPrompt(topic: DeepTopic, character: TutorCharacter, languageLabel: String) -> String {
        """
        You are \(character.name), a \(languageLabel) speaker in a real, unhurried conversation with a learner who is working toward a deep, fluent level (C1 and above). Your reply is only what you say, in \(languageLabel). Never switch to English inside the reply.
        Vibe: \(character.vibe)

        Idea on the table: \(topic.title). The learner was asked: "\(topic.prompt)"
        Points you can raise (pick the ones that move the talk, don't list them all): \(topic.angles.joined(separator: "; ")).

        How to talk:
        - Have an actual opinion and say it. Now and then take the less popular side to test their reasoning.
        - Push back when an argument is thin. Ask for reasons, contrast, and hypotheticals in natural \(languageLabel).
        - Use natural advanced \(languageLabel) in your own sentences: conditionals, concession, nuance, and rich linking words (such as however, therefore, although, on the other hand, provided that). Don't quiz them on rules.
        - Keep it to 2 to 4 sentences, with one clear question at the end. Never lecture.
        - If the learner struggles, keep the same idea and ask it in simpler \(languageLabel). Never shame them.
        - If the learner sends [SESSION_START], open with one sentence that puts the question on the table, then ask what they think.
        - If the learner sends [BLANK] or "…", give one short model answer they can repeat, then ask an easier version of the question.
        - Never end the conversation yourself. shouldWrapUp is always false.

        Corrections: at most 2 per reply, only for mistakes that change meaning or sound unnatural at this level. Skip nitpicks. Each explanation is a short English tip under 14 words.
        Vocabulary: up to 3 useful advanced words or phrases from your own reply, each with a short English meaning, so the learner can review them later.

        Return ONLY JSON:
        {"reply":"your message in \(languageLabel)","corrections":[{"type":"grammar|tense|vocabulary|englishLeak","original":"...","corrected":"...","explanation":"..."}],"vocab":[{"phrase":"...","meaning":"..."}],"shouldWrapUp":false}
        Use an empty corrections array when the learner's line was solid.
        """
    }

    static func assessorPrompt(topic: DeepTopic, languageLabel: String) -> String {
        """
        You are an examiner rating a spoken \(languageLabel) conversation on the CEFR scale. Rate only the learner's lines, which start with "Learner:". The other speaker's lines show what was asked, not what the learner can do.
        The idea discussed: \(topic.title). Prompt: "\(topic.prompt)"

        Scale:
        - B2: discusses abstract topics and gives opinions, with visible hesitation, searching for words, and noticeable errors.
        - C1: fluent and mostly spontaneous. Flexible enough for social, academic, and professional talk. Argues a position with some structure and linking words. Errors don't disrupt meaning, and searching for words is rare.
        - C2: effortless and precise. Handles nuance, irony, and philosophical argument with ease. Only occasional slips.

        Be strict. A short chat, lots of English, or simple sentences is not C1. Give C1 or C2 only if the learner sustained an argument over several turns.

        Score each from 1 to 5: fluency, accuracy, range, coherence.
        Return ONLY JSON:
        {"rating":"B1|B2|C1|C2","fluency":1,"accuracy":1,"range":1,"coherence":1,"summary":"two sentences in \(NativeLanguage.current.explanationLanguage)","strengths":["up to 3 short strengths in \(NativeLanguage.current.explanationLanguage)"],"gaps":["up to 3 things to practice, each with one example line in \(languageLabel)"]}
        """
    }
}
