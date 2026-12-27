import Foundation
import NaturalLanguage

/// Outcome when checking a learner's scene reply offline (LLM judge supplies the same three outcomes online).
enum StoryMatchResult: Equatable {
    case onTrack
    case wrongAnswer
    case offStory
}

/// Multi-script speech grading and local dialogue review.
/// Language-specific behavior comes from `SpeakPath.rules(for:)`, keeping the engine itself neutral.
enum SpeechGrade {
    /// Active language for callers that do not pass `language` explicitly.
    static var activeLanguage: Language = .spanish
    /// Set from the player's gender. Languages with first-person gender agreement adapt taught lines to match.
    static var speakerFeminine = false

    static func forSpeaker(_ text: String, language: Language = activeLanguage) -> String {
        guard let rewrite = SpeakPath.rules(for: language).speakerRewrite else { return text }
        return rewrite(text, speakerFeminine)
    }

    static func normalize(_ s: String, language: Language = activeLanguage) -> String {
        var text = s.lowercased()
            .replacingOccurrences(of: "ß", with: "ss")

        // Preserve Russian "й" across diacritic folding so "мой" and "мои" stay distinct, while "ё" folds to "е".
        let keepY = "\u{E001}"
        if language == .russian {
            text = text.replacingOccurrences(of: "й", with: keepY)
        }
        text = text.folding(options: .diacriticInsensitive, locale: Locale(identifier: "en"))
        if language == .russian {
            text = text.replacingOccurrences(of: keepY, with: "й")
        }

        let mapped = text
            .replacingOccurrences(of: "'", with: "")
            .replacingOccurrences(of: "’", with: "")
            .map { ch -> Character in
                if ch.isLetter || ch.isNumber || ch.isWhitespace { return ch }
                return " "
            }
        return String(mapped)
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
    }

    static func words(_ s: String, language: Language = activeLanguage) -> [String] {
        let norm = normalize(s, language: language)
        guard !norm.isEmpty else { return [] }
        if language == .mandarin || containsCJK(norm) {
            return tokenizeCJK(norm)
        }
        return norm.split(separator: " ").map(String.init)
    }

    private static func containsCJK(_ s: String) -> Bool {
        s.unicodeScalars.contains { scalar in
            (0x4E00...0x9FFF).contains(scalar.value) || (0x3400...0x4DBF).contains(scalar.value)
        }
    }

    private static func tokenizeCJK(_ norm: String) -> [String] {
        let tokenizer = NLTokenizer(unit: .word)
        tokenizer.setLanguage(.simplifiedChinese)
        tokenizer.string = norm
        var out: [String] = []
        tokenizer.enumerateTokens(in: norm.startIndex..<norm.endIndex) { range, _ in
            let token = String(norm[range]).trimmingCharacters(in: .whitespacesAndNewlines)
            if !token.isEmpty { out.append(token) }
            return true
        }
        if out.isEmpty {
            return norm.split(separator: " ").map(String.init)
        }
        return out
    }

    /// Whole word, plus short inflection/particle endings for the active language. Not an arbitrary substring.
    static func wordHits(_ word: String, token: String, language: Language = activeLanguage) -> Bool {
        let t = normalize(token, language: language)
        guard !t.isEmpty else { return false }
        if word == t { return true }
        if let custom = SpeakPath.rules(for: language).wordSuffixAccepts, custom(word, t) {
            return true
        }
        if language == .mandarin {
            return word.contains(t)
        }
        guard t.count >= 4, word.hasPrefix(t) else { return false }
        let rest = String(word.dropFirst(t.count))
        return ["a", "o", "as", "os", "an", "en", "s", "n", "e", "es"].contains(rest)
    }

    /// A repeat counts when every required piece shows up in the transcript.
    static func matches(_ transcript: String, mustHear: [String], language: Language = activeLanguage) -> Bool {
        let heard = words(NumberWords.prepare(transcript, language: language), language: language)
        guard !heard.isEmpty, !mustHear.isEmpty else { return false }
        if language == .mandarin {
            let joined = heard.joined()
            return mustHear.allSatisfy { raw in
                let t = normalize(raw, language: language)
                return !t.isEmpty && (heard.contains { wordHits($0, token: t, language: language) } || joined.contains(t))
            }
        }
        return mustHear.allSatisfy { token in
            heard.contains { wordHits($0, token: token, language: language) }
        }
    }

    /// A dialogue answer counts when any accept-group is fully present.
    /// Join required pieces with "+", as in "ayer+fui".
    static func matchesAny(_ transcript: String, accept: [String], language: Language = activeLanguage) -> Bool {
        accept.contains { group in
            let parts = group.split(separator: "+").map(String.init)
            return matches(transcript, mustHear: parts, language: language)
        }
    }

    /// The line counts when its real words are there. A mic slip on a word can pass.
    /// A different word does not, including a different ending that changes the meaning.
    static func credits(
        _ transcript: String,
        line: String,
        stems: [String] = [],
        decoys: [String] = [],
        decoyStems: [String] = [],
        language: Language = activeLanguage
    ) -> Bool {
        let rules = SpeakPath.rules(for: language)
        let targetRaw = forSpeaker(line, language: language).replacingOccurrences(of: "…", with: " ")
        let target = words(targetRaw, language: language)
        // Digits, €, and English number words ("forty five euros") are folded into the line's language first.
        let prepared = targetRaw.contains(where: { $0.isASCII && $0.isNumber })
            ? NumberWords.foldCurrency(transcript, language: language)
            : NumberWords.prepare(transcript, language: language)
        let heard = words(prepared, language: language)
        guard !target.isEmpty, !heard.isEmpty else { return false }
        if polarityClash(heard: heard, target: target, rules: rules, language: language) { return false }
        if swappedArticle(heard: heard, target: target, rules: rules) != nil { return false }

        // The learner's own name and town are written in Latin letters, and a recognizer may spell them in its own script
        // ("Алекс", "알렉스"). Those words are free slots: any heard word can fill one.
        let free = personalWords(language: language)
        let isFree: (String) -> Bool = { token in free.contains { token == $0 || (token.hasPrefix($0) && language == .korean) } }

        if language == .mandarin {
            let kept = target.filter { !isFree($0) }
            let keptRaw = free.reduce(targetRaw.lowercased()) { $0.replacingOccurrences(of: $1, with: " ") }
            return creditsMandarin(heard: heard, target: kept.isEmpty ? target : kept, targetRaw: keptRaw, decoys: decoys, rules: rules)
        }

        let required = target.filter { !rules.optionalWords.contains($0) }
        let must = required.isEmpty ? target : required
        var used = Array(repeating: false, count: heard.count)
        let isNumber: (String) -> Bool = { !$0.isEmpty && $0.allSatisfy(\.isNumber) }
        for token in must where !isNumber(token) && !isFree(token) {
            guard let index = heard.indices.first(where: { i in
                !used[i] && wordAccepts(heard: heard[i], target: token, stems: stems, rules: rules, language: language)
            }) else { return false }
            used[index] = true
        }
        // Recognizers write numbers as digits or words, so any leftover word fills a number slot. Name and town slots too.
        for _ in must.filter({ isNumber($0) || isFree($0) }) {
            guard let index = heard.indices.first(where: { !used[$0] && isNumber(heard[$0]) })
                ?? heard.indices.first(where: { !used[$0] })
            else { return false }
            used[index] = true
        }

        let banned = Set(decoys.map { normalize($0, language: language) }).subtracting(target)
        let foreignStems = decoyStems.map { normalize($0, language: language) }.filter { stem in
            stem.count >= 4 && !target.contains { $0.hasPrefix(stem) }
        }
        for (index, word) in heard.enumerated() where !used[index] {
            if banned.contains(word) { return false }
            if foreignStems.contains(where: { wordHits(word, token: $0, language: language) }) { return false }
        }
        return true
    }

    /// The words of the learner's name and hometown, as they appear in personalized lines.
    static func personalWords(language: Language) -> Set<String> {
        let raw = SpeakPath.playerName + " " + SpeakPath.playerHometown
        return Set(normalize(raw, language: language).split(separator: " ").map(String.init).filter { $0.count >= 2 })
    }

    private static func creditsMandarin(
        heard: [String],
        target: [String],
        targetRaw: String,
        decoys: [String],
        rules: LanguageRules
    ) -> Bool {
        let joinedHeard = heard.joined()
        let joinedTarget = words(targetRaw, language: .mandarin).joined()
        let required = target.filter { !rules.optionalWords.contains($0) }
        let must = required.isEmpty ? target : required

        var searchStart = joinedHeard.startIndex
        for token in must {
            if let range = joinedHeard.range(of: token, range: searchStart..<joinedHeard.endIndex) {
                searchStart = range.upperBound
            } else if let range = joinedHeard.range(of: token) {
                searchStart = range.upperBound
            } else {
                return false
            }
        }
        let targetChars = Set(joinedTarget)
        for decoy in decoys {
            let d = normalize(decoy, language: .mandarin).replacingOccurrences(of: " ", with: "")
            guard d.count >= 2, !joinedTarget.contains(d) else { continue }
            if joinedHeard.contains(d) && !d.allSatisfy({ targetChars.contains($0) }) {
                return false
            }
        }
        return true
    }

    /// A dialogue answer passes only when the transcript is one of the valid replies, not a stray shared word.
    static func accepted(_ transcript: String, beat: PathBeat, topic: PathTopic, language: Language = activeLanguage) -> Bool {
        let keys = targetKeys(beat: beat, topic: topic, language: language)
        let allowed = Set(keys.flatMap { words($0.line, language: language) })
        let keyLines = Set(keys.map { normalize($0.line, language: language) })
        let outside = topic.phrases.filter { !keyLines.contains(normalize($0.line, language: language)) }
        let minDecoyLen = language == .mandarin ? 2 : 4
        let decoys = outside.flatMap { words($0.line, language: language) }.filter { $0.count >= minDecoyLen && !allowed.contains($0) }
        let decoyStems = outside.flatMap(\.mustHear)
        if keys.contains(where: {
            credits(transcript, line: $0.line, stems: $0.stems, decoys: decoys, decoyStems: decoyStems, language: language)
        }) {
            return true
        }
        // Soft pass: most content words of a valid coach line are present (STT often drops one short word).
        // Not when the reply repeats a price or a time back: there the one missing word is the number that matters.
        if !beat.confirmsBack, keys.contains(where: { softCredits(transcript, line: $0.line, stems: $0.stems, language: language) }) {
            return true
        }
        // Accept groups are the beat's ground truth. Don't fail them because a sibling phrase
        // (puedes vs puede) put a near-homophone in the decoy list.
        let hasGenderSwap = keys.contains { genderNote(heard: transcript, line: $0.line, language: language) != nil }
        if !hasGenderSwap, matchesAny(transcript, accept: beat.accept, language: language) {
            return true
        }
        return false
    }

    /// Passes when almost every required word is heard — one missed content word is OK if stems still land.
    private static func softCredits(
        _ transcript: String,
        line: String,
        stems: [String],
        language: Language
    ) -> Bool {
        let rules = SpeakPath.rules(for: language)
        let targetRaw = forSpeaker(line, language: language).replacingOccurrences(of: "…", with: " ")
        let target = words(targetRaw, language: language)
        let prepared = targetRaw.contains(where: { $0.isASCII && $0.isNumber })
            ? NumberWords.foldCurrency(transcript, language: language)
            : NumberWords.prepare(transcript, language: language)
        let heard = words(prepared, language: language)
        guard !target.isEmpty, !heard.isEmpty else { return false }
        if polarityClash(heard: heard, target: target, rules: rules, language: language) { return false }
        if swappedArticle(heard: heard, target: target, rules: rules) != nil { return false }
        if genderNote(heard: transcript, line: line, language: language) != nil { return false }

        let required = target.filter { !rules.optionalWords.contains($0) }
        let must = required.isEmpty ? target : required
        guard must.count >= 2 else { return false }
        let missing = must.filter { token in
            !heard.contains { wordAccepts(heard: $0, target: token, stems: stems, rules: rules, language: language) }
        }
        // The one word that may go missing is never the number: "at five" isn't "at eight".
        if missing.contains(where: { isNumberWord($0, language: language) }) { return false }
        let hits = must.count - missing.count
        // Need all but one required word, and at least half the line.
        return hits >= must.count - 1 && hits * 2 >= must.count
    }

    private static var numberWords: [Language: Set<String>] = [:]

    /// Two and up. "One" doubles as "a" in most languages, so it doesn't count.
    private static func isNumberWord(_ word: String, language: Language) -> Bool {
        if word.contains(where: \.isNumber) { return true }
        switch language {
        case .korean:
            let hours = ["한", "두", "세", "네", "다섯", "여섯", "일곱", "여덟", "아홉", "열"]
            return hours.contains { word.hasPrefix($0 + "시") || word == $0 }
        case .tagalog:
            let ends = ["dalawa", "tatlo", "apat", "lima", "anim", "pito", "walo", "siyam", "sampu",
                        "dos", "tres", "kuwatro", "singko", "sais", "siyete", "otso", "nuwebe", "diyes", "onse", "dose"]
            return ends.contains { word == $0 || word.hasPrefix("alas") && word.hasSuffix($0) }
        default:
            if numberWords[language] == nil {
                let joiners = ["y", "e", "und", "и", "और"]
                numberWords[language] = Set((2...99).compactMap { NumberWords.spell($0, language: language) }
                    .flatMap { words($0, language: language) }
                    .filter { !joiners.contains($0) && NumberWords.spell(1, language: language) != $0 })
            }
            return numberWords[language]?.contains(word) == true
        }
    }

    /// Evaluates an offline/no-key conversation reply for both meaning and storyline coherence.
    static func evaluateSceneReply(
        transcript: String,
        beat: PathBeat,
        topic: PathTopic,
        language: Language = activeLanguage
    ) -> StoryMatchResult {
        if !beat.confirmsBack, isEcho(answer: transcript, question: beat.ask, language: language) {
            return .offStory
        }
        if accepted(transcript, beat: beat, topic: topic, language: language) {
            return .onTrack
        }

        let heardWords = words(transcript, language: language)
        guard !heardWords.isEmpty else { return .wrongAnswer }

        let keys = targetKeys(beat: beat, topic: topic, language: language)
        let expectedWords = Set(keys.flatMap { words($0.line, language: language) })
        let expectedStems = Set(keys.flatMap(\.stems).map { normalize($0, language: language) })
        let rules = SpeakPath.rules(for: language)

        // If they hit at least one meaningful word or stem from the expected answer (e.g. wrong gender or polarity),
        // they stayed in the conversation and just missed the grammar/wording.
        let contentHeard = heardWords.filter { !rules.optionalWords.contains($0) }
        let touchedExpected = contentHeard.contains { w in
            expectedWords.contains(w) || expectedStems.contains(where: { wordHits(w, token: $0, language: language) })
        }
        if touchedExpected {
            return .wrongAnswer
        }

        // If they rattled off a phrase from a different beat instead of answering what was asked, that's off-story.
        let keyLines = Set(keys.map { normalize($0.line, language: language) })
        let outside = topic.phrases.filter { !keyLines.contains(normalize($0.line, language: language)) }
        let matchedOutside = outside.contains { matches(transcript, mustHear: $0.mustHear, language: language) }
        if matchedOutside {
            return .offStory
        }

        // Completely unrelated gibberish or English dismissal with zero overlap.
        return .offStory
    }

    private struct LineKey {
        let line: String
        let stems: [String]
    }

    static func coachOptions(_ coach: String) -> [String] {
        coach
            .replacingOccurrences(of: " or ", with: "|")
            .split(separator: "|")
            .map { $0.trimmingCharacters(in: CharacterSet(charactersIn: " ,")) }
            .filter { !$0.isEmpty }
    }

    private static func targetKeys(beat: PathBeat, topic: PathTopic, language: Language) -> [LineKey] {
        var keys: [LineKey] = []
        for line in coachOptions(beat.coach) {
            keys.append(LineKey(line: line, stems: stems(for: line, topic: topic, language: language)))
        }
        for group in beat.accept {
            let parts = group.split(separator: "+").map(String.init)
            for phrase in topic.phrases where matches(phrase.line, mustHear: parts, language: language) {
                keys.append(LineKey(line: phrase.line, stems: phrase.mustHear))
            }
        }
        var seen: Set<String> = []
        return keys.filter { seen.insert(normalize($0.line, language: language)).inserted }
    }

    private static func stems(for line: String, topic: PathTopic, language: Language) -> [String] {
        let heard = words(line, language: language)
        let rules = SpeakPath.rules(for: language)
        return topic.phrases.first { phrase in
            let parts = words(phrase.line, language: language)
            return !parts.isEmpty && parts.allSatisfy { part in
                heard.contains { wordAccepts(heard: $0, target: part, stems: phrase.mustHear, rules: rules, language: language) }
            }
        }?.mustHear ?? []
    }

    private static func polarityClash(heard: [String], target: [String], rules: LanguageRules, language: Language) -> Bool {
        if language == .mandarin {
            let joinedH = heard.joined()
            let joinedT = target.joined()
            return rules.polarityWords.contains { joinedH.contains($0) && !joinedT.contains($0) }
        }
        let targetSet = Set(target)
        return heard.contains { rules.polarityWords.contains($0) && !targetSet.contains($0) }
    }

    static func genderNote(heard: String, line: String, language: Language = activeLanguage) -> String? {
        let rules = SpeakPath.rules(for: language)
        let heardWords = words(heard, language: language)
        let options = forSpeaker(line, language: language)
            .replacingOccurrences(of: " or ", with: "|")
            .split(separator: "|")
            .map { words(String($0), language: language) }
        for target in options {
            if let pair = swappedEnding(heard: heardWords, target: target, rules: rules) {
                return "\(spoken(pair.wrong)) is \(genderName(pair.wrong, rules: rules)). Say \(pair.right)."
            }
            if let pair = swappedArticle(heard: heardWords, target: target, rules: rules) {
                return "\(spoken(pair.wrong)) is \(genderName(pair.wrong, rules: rules)). Say \(pair.right)."
            }
        }
        return nil
    }

    private static func wordAccepts(
        heard: String,
        target: String,
        stems: [String],
        rules: LanguageRules,
        language: Language
    ) -> Bool {
        if let swap = rules.isGenderSwap, swap(heard, target) { return false }
        if heard == target || sttNeighbor(heard, target, rules: rules) { return true }
        if let custom = rules.wordSuffixAccepts, custom(heard, target) { return true }
        return stems.contains { stem in
            let token = normalize(stem, language: language)
            return token.count >= 4
                && target.hasPrefix(token)
                && token.count < target.count
                && wordHits(heard, token: token, language: language)
        }
    }

    private static func sttNeighbor(_ heard: String, _ target: String, rules: LanguageRules) -> Bool {
        let h = rules.sttFold?(heard) ?? heard
        let t = rules.sttFold?(target) ?? target
        if h == t { return true }
        if let gSwap = rules.isGenderSwap, gSwap(h, t) { return false }
        if let cSwap = rules.isConjugationSwap, cSwap(h, t) { return false }
        if t.hasSuffix("s"), h == String(t.dropLast()), h.count >= 3 { return true }
        if h.count == t.count + 1, h.hasPrefix(t), let extra = h.last, "snt".contains(extra) {
            return false
        }
        let len = min(h.count, t.count)
        if editDistance(h, t) == 1 && len >= 4 { return true }
        // Longer words: Apple STT often swaps one vowel and drops/adds a letter.
        if editDistance(h, t) == 2 && len >= 6 { return true }
        return false
    }

    private static func swappedEnding(heard: [String], target: [String], rules: LanguageRules) -> (wrong: String, right: String)? {
        guard let isSwap = rules.isGenderSwap else { return nil }
        for right in target {
            for wrong in heard where isSwap(wrong, right) && !rules.notGender.contains(wrong) && !rules.notGender.contains(right) {
                return (wrong, right)
            }
        }
        return nil
    }

    private static func swappedArticle(heard: [String], target: [String], rules: LanguageRules) -> (wrong: String, right: String)? {
        guard !rules.articleGroups.isEmpty else { return nil }
        let heardSet = Set(heard)
        let targetSet = Set(target)
        for group in rules.articleGroups {
            let inTarget = group.filter { targetSet.contains($0) }
            guard inTarget.count == 1, let right = inTarget.first else { continue }
            if let wrong = group.first(where: { heardSet.contains($0) && $0 != right }) {
                return (wrong, right)
            }
        }
        return nil
    }

    private static func genderName(_ word: String, rules: LanguageRules) -> String {
        if rules.neuterTokens.contains(word) { return "neuter" }
        if rules.feminineTokens.contains(word) || word.hasSuffix("a") || word.hasSuffix("as") { return "feminine" }
        if rules.masculineTokens.contains(word) || word.hasSuffix("o") || word.hasSuffix("os") { return "masculine" }
        return "the other gender"
    }

    private static func spoken(_ word: String) -> String {
        guard let first = word.first else { return word }
        return first.uppercased() + word.dropFirst()
    }

    private static func editDistance(_ a: String, _ b: String) -> Int {
        let aa = Array(a)
        let bb = Array(b)
        if aa.isEmpty { return bb.count }
        if bb.isEmpty { return aa.count }
        var prevPrev = Array(repeating: 0, count: bb.count + 1)
        var prev = Array(0...bb.count)
        var curr = Array(repeating: 0, count: bb.count + 1)
        for i in 1...aa.count {
            curr[0] = i
            for j in 1...bb.count {
                let cost = aa[i - 1] == bb[j - 1] ? 0 : 1
                var best = min(curr[j - 1] + 1, prev[j] + 1, prev[j - 1] + cost)
                if i > 1, j > 1, aa[i - 1] == bb[j - 2], aa[i - 2] == bb[j - 1] {
                    best = min(best, prevPrev[j - 2] + 1)
                }
                curr[j] = best
            }
            prevPrev = prev
            prev = curr
        }
        return prev[bb.count]
    }

    /// Repeating the question is not an answer. A shorter real answer still counts.
    static func isEcho(answer: String, question: String, language: Language = activeLanguage) -> Bool {
        let a = normalize(answer, language: language)
        let q = normalize(question, language: language)
        guard !a.isEmpty, !q.isEmpty else { return false }
        if a == q { return true }
        let aTokens = words(a, language: language)
        let qTokens = words(q, language: language)
        return q.contains(a) && aTokens.count >= max(3, qTokens.count - 1)
    }
}

enum DialogueReviewer {
    static func localNotes(topic: PathTopic, turns: [SpokenTurn], language: Language = SpeechGrade.activeLanguage) -> [DialogueNote] {
        var notes: [DialogueNote] = []
        if let custom = SpeakPath.rules(for: language).localNotes {
            notes.append(contentsOf: custom(topic, turns))
        }
        for turn in turns where !turn.ok {
            if let call = SpeechGrade.genderNote(heard: turn.heard, line: turn.coach, language: language) {
                notes.append(DialogueNote(
                    issue: "gender",
                    heard: turn.heard,
                    say: turn.coach,
                    why: call
                ))
                continue
            }
            if !turn.followedStory {
                notes.append(DialogueNote(
                    issue: "story",
                    heard: turn.heard.isEmpty ? "(silence)" : turn.heard,
                    say: turn.coach,
                    why: turn.tutorNote.isEmpty ? "Reply to what they just asked you in the scene." : turn.tutorNote
                ))
            } else if turn.heard.isEmpty {
                notes.append(DialogueNote(
                    issue: "pronunciation",
                    heard: "(nothing landed)",
                    say: turn.coach,
                    why: "The mic didn't get a phrase. Say \(turn.coach) as a whole."
                ))
            } else {
                notes.append(DialogueNote(
                    issue: "pronunciation",
                    heard: turn.heard,
                    say: turn.coach,
                    why: turn.tutorNote.isEmpty ? "Aim for the meaning of \(turn.coach)." : turn.tutorNote
                ))
            }
        }
        return notes
    }

    static func parseModelJSON(_ raw: String) -> (summary: String, notes: [DialogueNote])? {
        let jsonString: String
        if let start = raw.firstIndex(of: "{"), let end = raw.lastIndex(of: "}"), start <= end {
            jsonString = String(raw[start...end])
        } else {
            jsonString = raw
        }
        guard let data = jsonString.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let summary = obj["summary"] as? String
        else { return nil }
        let rows = obj["notes"] as? [[String: Any]] ?? []
        let notes: [DialogueNote] = rows.compactMap { row in
            guard let why = row["why"] as? String, !why.isEmpty else { return nil }
            return DialogueNote(
                issue: (row["issue"] as? String) ?? "word",
                heard: (row["heard"] as? String) ?? "",
                say: (row["say"] as? String) ?? "",
                why: why
            )
        }
        return (summary, notes)
    }
}

/// Recognizers often write numbers as digits ("Tengo 23 años"). Lines spell them out, so heard digits are spelled
/// the same way before matching. Only languages where one spelling is clearly the usual one are covered.
enum NumberWords {
    /// Currency symbols and codes → the word the lesson expects ("euros", …).
    static func foldCurrency(_ text: String, language: Language) -> String {
        let word: String
        switch language {
        case .german: word = "euro"
        case .spanish, .portuguese, .italian: word = "euros"
        default: word = "euros"
        }
        var t = text
        for symbol in ["€", "eur", "EUR", "Eur"] {
            t = t.replacingOccurrences(of: symbol, with: " \(word) ")
        }
        // STT often drops the plural: "45 euro" → still count for Romance lessons.
        if word == "euros" {
            t = t.replacingOccurrences(of: "\\beuro\\b", with: "euros", options: [.regularExpression, .caseInsensitive])
        }
        return t
    }

    /// Digits + currency + English number words → the lesson language, so "45 euros" / "forty five euros" grade.
    static func prepare(_ text: String, language: Language) -> String {
        var t = foldCurrency(text, language: language)
        t = foldEnglishNumbers(t, language: language)
        return spellDigits(t, language: language)
    }

    static func spellDigits(_ text: String, language: Language) -> String {
        guard text.contains(where: { $0.isASCII && $0.isNumber }) else { return text }
        // "1.000" and "1,000" are one number, not two.
        let joined = text.replacingOccurrences(of: "(?<=[0-9])[.,](?=[0-9]{3}(?![0-9]))", with: "", options: .regularExpression)
        var out = ""
        var digits = ""
        func flush() {
            guard !digits.isEmpty else { return }
            if let n = Int(digits), let word = spell(n, language: language) {
                out += " \(word) "
            } else {
                out += digits
            }
            digits = ""
        }
        for ch in joined {
            if ch.isASCII && ch.isNumber { digits.append(ch) } else { flush(); out.append(ch) }
        }
        flush()
        return out
    }

    /// STT sometimes writes English number words even when the learner spoke the target language.
    private static func foldEnglishNumbers(_ text: String, language: Language) -> String {
        let lowered = text.lowercased()
        // Longest first so "forty five" wins over "forty" + "five".
        let phrases: [(String, Int)] = [
            ("ninety nine", 99), ("eighty eight", 88), ("seventy five", 75), ("sixty five", 65),
            ("fifty five", 55), ("forty five", 45), ("forty-five", 45), ("thirty five", 35),
            ("twenty five", 25), ("twenty one", 21), ("twenty two", 22), ("twenty three", 23),
            ("twenty four", 24), ("twenty six", 26), ("twenty seven", 27), ("twenty eight", 28),
            ("twenty nine", 29), ("two hundred fifty", 250), ("two hundred and fifty", 250),
            ("a hundred", 100), ("one hundred", 100),
            ("thirty", 30), ("forty", 40), ("fifty", 50), ("sixty", 60),
            ("seventy", 70), ("eighty", 80), ("ninety", 90), ("hundred", 100),
            ("twelve", 12), ("thirteen", 13), ("fourteen", 14), ("fifteen", 15),
            ("sixteen", 16), ("seventeen", 17), ("eighteen", 18), ("nineteen", 19),
            ("eleven", 11), ("ten", 10), ("nine", 9), ("eight", 8), ("seven", 7),
            ("six", 6), ("five", 5), ("four", 4), ("three", 3), ("two", 2), ("one", 1), ("zero", 0)
        ]
        var result = lowered
        for (phrase, value) in phrases {
            guard let spelled = spell(value, language: language) else { continue }
            let pattern = "\\b" + NSRegularExpression.escapedPattern(for: phrase) + "\\b"
            result = result.replacingOccurrences(of: pattern, with: " \(spelled) ", options: .regularExpression)
        }
        return result
    }

    static func spell(_ n: Int, language: Language) -> String? {
        guard n >= 0, n < 10_000 else { return nil }
        switch language {
        case .spanish: return spanish(n)
        case .portuguese: return portuguese(n)
        case .italian: return italian(n)
        case .german: return german(n)
        case .russian: return russian(n)
        case .mandarin: return mandarin(n)
        case .hindi: return hindi(n)
        default: return nil
        }
    }

    private static func spanish(_ n: Int) -> String {
        let hundreds = ["", "ciento", "doscientos", "trescientos", "cuatrocientos", "quinientos", "seiscientos", "setecientos", "ochocientos", "novecientos"]
        if n < 100 { return SpanishNumber.word(n) }
        if n == 100 { return "cien" }
        if n < 1000 {
            let rest = n % 100
            return hundreds[n / 100] + (rest == 0 ? "" : " " + SpanishNumber.word(rest))
        }
        let thousands = n / 1000, rest = n % 1000
        let head = thousands == 1 ? "mil" : "\(SpanishNumber.word(thousands)) mil"
        return rest == 0 ? head : "\(head) \(spanish(rest))"
    }

    private static func portuguese(_ n: Int) -> String {
        let units = ["zero", "um", "dois", "três", "quatro", "cinco", "seis", "sete", "oito", "nove",
                     "dez", "onze", "doze", "treze", "quatorze", "quinze", "dezesseis", "dezessete", "dezoito", "dezenove"]
        let tens = ["", "", "vinte", "trinta", "quarenta", "cinquenta", "sessenta", "setenta", "oitenta", "noventa"]
        let hundreds = ["", "cento", "duzentos", "trezentos", "quatrocentos", "quinhentos", "seiscentos", "setecentos", "oitocentos", "novecentos"]
        func below100(_ n: Int) -> String {
            if n < 20 { return units[n] }
            return n % 10 == 0 ? tens[n / 10] : "\(tens[n / 10]) e \(units[n % 10])"
        }
        func below1000(_ n: Int) -> String {
            if n < 100 { return below100(n) }
            if n == 100 { return "cem" }
            return n % 100 == 0 ? hundreds[n / 100] : "\(hundreds[n / 100]) e \(below100(n % 100))"
        }
        if n < 1000 { return below1000(n) }
        let thousands = n / 1000, rest = n % 1000
        let head = thousands == 1 ? "mil" : "\(below100(thousands)) mil"
        if rest == 0 { return head }
        return rest < 100 || rest % 100 == 0 ? "\(head) e \(below1000(rest))" : "\(head) \(below1000(rest))"
    }

    private static func italian(_ n: Int) -> String {
        let units = ["zero", "uno", "due", "tre", "quattro", "cinque", "sei", "sette", "otto", "nove",
                     "dieci", "undici", "dodici", "tredici", "quattordici", "quindici", "sedici", "diciassette", "diciotto", "diciannove"]
        let tens = ["", "", "venti", "trenta", "quaranta", "cinquanta", "sessanta", "settanta", "ottanta", "novanta"]
        func below100(_ n: Int) -> String {
            if n < 20 { return units[n] }
            let unit = n % 10
            var ten = tens[n / 10]
            if unit == 0 { return ten }
            if unit == 1 || unit == 8 { ten.removeLast() }
            return ten + (unit == 3 ? "tré" : units[unit])
        }
        func below1000(_ n: Int) -> String {
            if n < 100 { return n == 0 ? "" : below100(n) }
            var head = n / 100 == 1 ? "cento" : units[n / 100] + "cento"
            let rest = n % 100 == 0 ? "" : below100(n % 100)
            // cento + ottanta is centottanta.
            if rest.hasPrefix("ott") { head.removeLast() }
            return head + rest
        }
        if n < 100 { return below100(n) }
        if n < 1000 { return below1000(n) }
        let thousands = n / 1000
        return (thousands == 1 ? "mille" : below100(thousands) + "mila") + below1000(n % 1000)
    }

    private static func german(_ n: Int) -> String {
        let units = ["null", "eins", "zwei", "drei", "vier", "fünf", "sechs", "sieben", "acht", "neun",
                     "zehn", "elf", "zwölf", "dreizehn", "vierzehn", "fünfzehn", "sechzehn", "siebzehn", "achtzehn", "neunzehn"]
        let tens = ["", "", "zwanzig", "dreißig", "vierzig", "fünfzig", "sechzig", "siebzig", "achtzig", "neunzig"]
        func below100(_ n: Int) -> String {
            if n < 20 { return units[n] }
            let unit = n % 10
            if unit == 0 { return tens[n / 10] }
            return (unit == 1 ? "ein" : units[unit]) + "und" + tens[n / 10]
        }
        func below1000(_ n: Int) -> String {
            if n < 100 { return n == 0 ? "" : below100(n) }
            let head = (n / 100 == 1 ? "" : units[n / 100]) + "hundert"
            return head + (n % 100 == 0 ? "" : below100(n % 100))
        }
        if n < 100 { return below100(n) }
        if n < 1000 { return below1000(n) }
        let thousands = n / 1000
        return (thousands == 1 ? "" : below100(thousands)) + "tausend" + below1000(n % 1000)
    }

    private static func russian(_ n: Int) -> String {
        let units = ["ноль", "один", "два", "три", "четыре", "пять", "шесть", "семь", "восемь", "девять",
                     "десять", "одиннадцать", "двенадцать", "тринадцать", "четырнадцать", "пятнадцать", "шестнадцать", "семнадцать", "восемнадцать", "девятнадцать"]
        let tens = ["", "", "двадцать", "тридцать", "сорок", "пятьдесят", "шестьдесят", "семьдесят", "восемьдесят", "девяносто"]
        let hundreds = ["", "сто", "двести", "триста", "четыреста", "пятьсот", "шестьсот", "семьсот", "восемьсот", "девятьсот"]
        func below1000(_ n: Int) -> [String] {
            var parts: [String] = []
            if n >= 100 { parts.append(hundreds[n / 100]) }
            let rest = n % 100
            if rest >= 20 {
                parts.append(tens[rest / 10])
                if rest % 10 != 0 { parts.append(units[rest % 10]) }
            } else if rest > 0 || n == 0 {
                parts.append(units[rest])
            }
            return parts
        }
        if n < 1000 { return below1000(n).joined(separator: " ") }
        let thousands = n / 1000
        let word: String
        switch thousands {
        case 1: word = "тысяча"
        case 2: word = "две тысячи"
        case 3, 4: word = "\(units[thousands]) тысячи"
        default: word = "\(units[thousands]) тысяч"
        }
        let rest = n % 1000
        return rest == 0 ? word : word + " " + below1000(rest).joined(separator: " ")
    }

    private static func mandarin(_ n: Int) -> String {
        let digits = ["零", "一", "二", "三", "四", "五", "六", "七", "八", "九"]
        if n < 10 { return digits[n] }
        if n < 20 { return "十" + (n % 10 == 0 ? "" : digits[n % 10]) }
        var out = ""
        var zero = false
        for (value, mark) in [(1000, "千"), (100, "百"), (10, "十"), (1, "")] {
            let d = (n / value) % 10
            if d == 0 {
                if !out.isEmpty { zero = true }
                continue
            }
            if zero { out += "零"; zero = false }
            out += digits[d] + mark
        }
        return out
    }

    /// Hindi has a separate word for every number to a hundred. Only the ones lessons use are spelled here.
    private static func hindi(_ n: Int) -> String? {
        let words = ["शून्य", "एक", "दो", "तीन", "चार", "पाँच", "छह", "सात", "आठ", "नौ",
                     "दस", "ग्यारह", "बारह", "तेरह", "चौदह", "पंद्रह", "सोलह", "सत्रह", "अठारह", "उन्नीस", "बीस"]
        if n <= 20 { return words[n] }
        let tens = [3: "तीस", 4: "चालीस", 5: "पचास", 6: "साठ", 7: "सत्तर", 8: "अस्सी", 9: "नब्बे", 10: "सौ"]
        return n % 10 == 0 ? tens[n / 10] : nil
    }
}
