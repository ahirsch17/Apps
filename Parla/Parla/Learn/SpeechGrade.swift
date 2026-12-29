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
        let heard = numberAware(words(NumberWords.prepare(transcript, language: language), language: language), language: language)
        guard !heard.isEmpty, !mustHear.isEmpty else { return false }
        if language == .mandarin {
            let joined = heard.joined()
            return mustHear.allSatisfy { raw in
                let t = NumberWords.mandarinCanonical(normalize(NumberWords.spellDigits(raw, language: language), language: language))
                return !t.isEmpty && (heard.contains { wordHits($0, token: t, language: language) } || joined.contains(t))
            }
        }
        return mustHear.allSatisfy { raw in
            let pieces = raw.contains(where: { $0.isASCII && $0.isNumber })
                ? words(NumberWords.prepare(raw, language: language), language: language)
                : [raw]
            return !pieces.isEmpty && pieces.allSatisfy { piece in
                let token = NumberWords.canonical(normalize(piece, language: language), language: language)
                return heard.contains { wordHits($0, token: token, language: language) }
            }
        }
    }

    /// Spelling and gender variants of the same number ("dois", "duas") fold to one form on both sides.
    private static func numberAware(_ tokens: [String], language: Language) -> [String] {
        if language == .mandarin { return tokens.map(NumberWords.mandarinCanonical) }
        return tokens.map { NumberWords.canonical($0, language: language) }
    }

    /// Same words as `words`, with numbers, money and clock times written one way.
    static func gradedWords(_ text: String, language: Language) -> [String] {
        numberAware(words(NumberWords.prepare(text, language: language), language: language), language: language)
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
        // Digits, prices, times and English number words are written the same way on both sides.
        let target = gradedWords(targetRaw, language: language)
        let heard = heardWords(transcript, target: target, language: language)
        guard !target.isEmpty, !heard.isEmpty else { return false }
        if polarityClash(heard: heard, target: target, rules: rules, language: language) { return false }
        if swappedArticle(heard: heard, target: target, rules: rules) != nil { return false }

        // The learner's own name and town are written in Latin letters, and a recognizer may spell them in its own script
        // ("Майя", "마야"). Those words are free slots: any heard word can fill one.
        let free = personalWords(language: language)
        let isFree: (String) -> Bool = { token in free.contains { token == $0 || (token.hasPrefix($0) && language == .korean) } }

        if language == .mandarin {
            let kept = target.filter { !isFree($0) }
            let keptRaw = free.reduce(NumberWords.mandarinCanonical(NumberWords.prepare(targetRaw, language: language).lowercased())) {
                $0.replacingOccurrences(of: $1, with: " ")
            }
            return creditsMandarin(heard: heard, target: kept.isEmpty ? target : kept, targetRaw: keptRaw, decoys: decoys, rules: rules)
        }

        let must = requiredTokens(target, rules: rules, language: language)
        var used = Array(repeating: false, count: heard.count)
        // Only numbers too long to spell out stay digits. Any leftover word fills those. Name and town slots too.
        let isNumber: (String) -> Bool = { !$0.isEmpty && $0.allSatisfy(\.isNumber) }
        var missedShort = 0
        for token in must where !isNumber(token) && !isFree(token) {
            let exact = heard.indices.first { !used[$0] && heard[$0] == token }
            guard let index = exact ?? heard.indices.first(where: { i in
                !used[i] && wordAccepts(heard: heard[i], target: token, stems: stems, rules: rules, language: language)
            }) else {
                // Recognizers swallow small words. One may go missing from a longer line, as long as it isn't a number.
                if must.count >= 5, token.count <= 3, language != .korean, language != .hindi, missedShort == 0,
                   !isNumberWord(token, language: language), !rules.optionalWords.contains(token) {
                    missedShort += 1
                    continue
                }
                return false
            }
            used[index] = true
        }
        for _ in must.filter({ isNumber($0) || isFree($0) }) {
            guard let index = heard.indices.first(where: { !used[$0] && isNumber(heard[$0]) })
                ?? heard.indices.first(where: { !used[$0] })
            else { return false }
            used[index] = true
        }

        // An unused number word beside the one heard makes it a bigger number: "दो सौ" isn't "सौ".
        if heard.indices.contains(where: { i in
            if language == .russian, heard[i] == "один", !used[i], !target.contains("один"), i > 0, used[i - 1],
               isNumberWord(heard[i - 1], language: language) { return true }
            func matched(_ j: Int) -> Bool { heard.indices.contains(j) && used[j] && isNumberWord(heard[j], language: language) }
            if !used[i], heard[i] == "uno" || heard[i] == "um" || heard[i] == "uma", i >= 2,
               heard[i - 1] == "y" || heard[i - 1] == "e", matched(i - 2),
               !must.contains(heard[i]), !NumberWords.oneForms(language).contains(where: must.contains) { return true }
            guard !used[i], !must.contains(heard[i]), !rules.optionalWords.contains(heard[i]),
                  isNumberWord(heard[i], language: language) else { return false }
            if matched(i - 1) || matched(i + 1) { return true }
            return [-1, 1].contains { d in
                heard.indices.contains(i + d) && (heard[i + d] == "y" || heard[i + d] == "e") && matched(i + 2 * d)
            }
        }) { return false }

        let banned = Set(decoys.map { NumberWords.canonical(normalize($0, language: language), language: language) }).subtracting(target)
        let foreignStems = decoyStems.map { normalize($0, language: language) }.filter { stem in
            stem.count >= 4 && !target.contains { $0.hasPrefix(stem) }
        }
        for (index, word) in heard.enumerated() where !used[index] {
            if banned.contains(word) { return false }
            if foreignStems.contains(where: { wordHits(word, token: $0, language: language) }) { return false }
        }
        return true
    }

    private static func heardWords(_ transcript: String, target: [String], language: Language) -> [String] {
        var heard = resplit(gradedWords(transcript, language: language), like: target, language: language)
        // A digit 1 is spelled "uno" or "eins". Before a noun the line says "un", "una" or "ein Uhr".
        if language != .mandarin, transcript.contains(where: \.isNumber),
           let one = NumberWords.spell(1, language: language).map({ normalize($0, language: language) }),
           heard.contains(one), !target.contains(one),
           let form = target.first(where: { NumberWords.oneForms(language).contains($0) }) {
            heard = heard.map { $0 == one ? form : $0 }
        }
        return heard
    }

    /// True while the transcript is only the opening of the expected line, so listening should wait for the rest.
    static func isUnfinished(_ transcript: String, line: String, language: Language = activeLanguage) -> Bool {
        let option = coachOptions(line).first ?? line
        let target = gradedWords(forSpeaker(option, language: language).replacingOccurrences(of: "…", with: " "), language: language)
        let heard = gradedWords(transcript, language: language)
        guard !heard.isEmpty, !target.isEmpty else { return false }
        if language == .mandarin {
            let h = heard.joined(), t = target.joined()
            return h.count < t.count && t.hasPrefix(h)
        }
        let rules = SpeakPath.rules(for: language)
        let wanted = requiredTokens(target, rules: rules, language: language)
        let said = heard.filter { !rules.optionalWords.contains($0) || wanted.contains($0) }
        guard !said.isEmpty, said.count < wanted.count else { return false }
        return zip(said, wanted).allSatisfy { wordAccepts(heard: $0, target: $1, stems: [], rules: rules, language: language) }
    }

    private static func requiredTokens(_ target: [String], rules: LanguageRules, language: Language) -> [String] {
        let required = target.indices.compactMap { i -> String? in
            let token = target[i]
            // 네 is "yes" on its own and "four" before a counter.
            if language == .korean, token == "네", i + 1 < target.count,
               NumberWords.koreanCounters.contains(where: { target[i + 1].hasPrefix($0) }) { return token }
            // Inside a compound the final one is part of the number: "treinta y un", "vinte e um".
            if i >= 2, target[i - 1] == "y" || target[i - 1] == "e",
               ["un", "una", "uno", "um", "uma"].contains(token), isNumberWord(target[i - 2], language: language) { return token }
            return rules.optionalWords.contains(token) ? nil : token
        }
        return required.isEmpty ? target : required
    }

    /// Recognizers split compounds ("veinti dós") and glue words together ("스물두살이에요").
    /// Lines the heard words up with the target's spacing.
    private static func resplit(_ heard: [String], like target: [String], language: Language) -> [String] {
        guard language != .mandarin, !target.isEmpty else { return heard }
        let wanted = Set(target)
        var out: [String] = []
        var i = 0
        while i < heard.count {
            let word = heard[i]
            if wanted.contains(word) { out.append(word); i += 1; continue }
            if i + 1 < heard.count {
                let joined = word + heard[i + 1]
                if wanted.contains(joined) { out.append(joined); i += 2; continue }
                if language == .spanish, word == "veinte" || word == "veinti",
                   i + 2 < heard.count, heard[i + 1] == "y", wanted.contains("veinti" + heard[i + 2]) {
                    out.append("veinti" + heard[i + 2]); i += 3; continue
                }
            }
            var split = false
            for t in target.indices.dropLast() {
                let a = target[t], b = target[t + 1]
                if word == a + b { out += [a, b]; split = true; break }
                if t + 2 < target.count, word == a + b + target[t + 2] { out += [a, b, target[t + 2]]; split = true; break }
            }
            if !split { out.append(word) }
            i += 1
        }
        return out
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
        // "十一" holds "十" without being it. Every number in the line has to be heard as that same number.
        let numerals: Set<Character> = Set("零一二三四五六七八九十百千万")
        func numbers(_ s: String) -> [String] {
            s.split { !numerals.contains($0) }.map(String.init).filter { $0 != "一" }
        }
        let heardNumbers = Set(numbers(joinedHeard))
        for n in numbers(joinedTarget) where !heardNumbers.contains(n) {
            if heardNumbers.contains(where: { $0.contains(n) }) { return false }
        }
        let targetChars = Set(joinedTarget)
        for decoy in decoys {
            let d = NumberWords.mandarinCanonical(normalize(decoy, language: .mandarin)).replacingOccurrences(of: " ", with: "")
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
        let target = gradedWords(targetRaw, language: language)
        let heard = heardWords(transcript, target: target, language: language)
        guard !target.isEmpty, !heard.isEmpty else { return false }
        if polarityClash(heard: heard, target: target, rules: rules, language: language) { return false }
        if swappedArticle(heard: heard, target: target, rules: rules) != nil { return false }
        if genderNote(heard: transcript, line: line, language: language) != nil { return false }

        let must = requiredTokens(target, rules: rules, language: language)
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
            return hours.contains { word.hasPrefix($0 + "시") || word == $0 } || NumberWords.isKoreanNumber(word)
        case .tagalog:
            let ends = ["dalawa", "tatlo", "apat", "lima", "anim", "pito", "walo", "siyam", "sampu",
                        "dos", "tres", "kuwatro", "singko", "sais", "siyete", "otso", "nuwebe", "diyes", "onse", "dose"]
            return ends.contains { word == $0 || word.hasPrefix("alas") && word.hasSuffix($0) }
        default:
            if numberWords[language] == nil {
                let joiners = ["y", "e", "und", "и", "और"]
                let one = NumberWords.spell(1, language: language).map { NumberWords.canonical(normalize($0, language: language), language: language) }
                numberWords[language] = Set(((2...100) + [200, 300, 400, 500, 600, 700, 800, 900, 1000])
                    .compactMap { NumberWords.spell($0, language: language) }
                    .flatMap { words($0, language: language) }
                    .map { NumberWords.canonical($0, language: language) }
                    .filter { !joiners.contains($0) && one != $0 })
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
        let options = forSpeaker(line, language: language)
            .replacingOccurrences(of: " or ", with: "|")
            .split(separator: "|")
            .map { gradedWords(String($0), language: language) }
        for target in options {
            let heardWords = Self.heardWords(heard, target: target, language: language)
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
        if heard == target { return true }
        if NumberWords.sameNumber(heard, target, language: language) { return true }
        if let swap = rules.isGenderSwap, swap(heard, target) { return false }
        // Different numbers can look alike ("sesenta", "setenta"), and the number is the point of the line.
        if isNumberWord(target, language: language), isNumberWord(heard, language: language) { return false }
        if sttNeighbor(heard, target, rules: rules) { return true }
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

/// Recognizers often write numbers as digits ("Tengo 22 años"), prices with symbols ("€32") and times as "3:30".
/// Lines spell them out, so both sides are written the same way before matching.
enum NumberWords {
    private static func replace(_ text: String, _ pattern: String, _ template: String) -> String {
        text.replacingOccurrences(of: pattern, with: template, options: [.regularExpression, .caseInsensitive])
    }

    private static func currencyWord(_ language: Language, _ n: Int) -> String {
        switch language {
        case .german, .italian: return "euro"
        case .spanish: return n == 1 ? "euro" : "euros"
        case .portuguese: return n == 1 ? "real" : "reais"
        case .russian:
            let last = n % 10, two = n % 100
            if (11...14).contains(two) { return "рублей" }
            return last == 1 ? "рубль" : ((2...4).contains(last) ? "рубля" : "рублей")
        case .korean: return "원"
        case .hindi: return n == 1 ? "रुपया" : "रुपये"
        case .mandarin: return "块"
        case .tagalog: return "pesos"
        }
    }

    /// Currency symbols and codes move behind the amount and become the word the lesson expects.
    static func foldCurrency(_ text: String, language: Language) -> String {
        let symbols: String
        switch language {
        case .spanish, .german, .italian: symbols = "€|eur"
        case .portuguese: symbols = #"R\$|BRL"#
        case .russian: symbols = #"₽|руб\.?|rub"#
        case .korean: symbols = "₩|krw"
        case .hindi: symbols = #"₹|rs\.?|inr"#
        case .mandarin: symbols = "¥|￥|rmb|cny"
        case .tagalog: symbols = "₱|php"
        }
        var t = text
        guard t.range(of: symbols, options: [.regularExpression, .caseInsensitive]) != nil else { return t }
        let marker = "(?<![A-Za-zА-Яа-я])(?:\(symbols))(?![A-Za-zА-Яа-я])"
        t = replace(t, marker, "\u{E100}")
        // "32,00 €" is a whole amount.
        t = replace(t, "([0-9])[.,]00(?![0-9])", "$1")
        guard let regex = try? NSRegularExpression(pattern: "\u{E100}\\s*([0-9][0-9.,]*)|([0-9][0-9.,]*)\\s*\u{E100}") else { return t }
        let ns = t as NSString
        var out = t
        for m in regex.matches(in: t, range: NSRange(location: 0, length: ns.length)).reversed() {
            let range = m.range(at: 1).location != NSNotFound ? m.range(at: 1) : m.range(at: 2)
            let amount = ns.substring(with: range)
            let n = Int(amount.filter(\.isNumber)) ?? 0
            let word = currencyWord(language, n)
            let gap = language == .mandarin ? "" : " "
            out = (out as NSString).replacingCharacters(in: m.range, with: " \(amount)\(gap)\(word) ")
        }
        return out.replacingOccurrences(of: "\u{E100}", with: " \(currencyWord(language, 2)) ")
    }

    /// "2:00" is two o'clock and "3:30" is half past three, in the line's language.
    static func foldClock(_ text: String, language: Language) -> String {
        guard text.contains(":") || text.contains(".") || text.contains("h") else { return text }
        let pattern: String
        switch language {
        case .italian: pattern = #"(?<![0-9.,])([01]?[0-9]|2[0-3])[:.]([0-5][0-9])(?![0-9])"#
        case .portuguese: pattern = #"(?<![0-9.,])([01]?[0-9]|2[0-3]):([0-5][0-9])(?![0-9])|(?<![0-9.,])([01]?[0-9]|2[0-3])h([0-5][0-9])?(?![A-Za-z0-9])"#
        default: pattern = #"(?<![0-9.,])([01]?[0-9]|2[0-3]):([0-5][0-9])(?![0-9])"#
        }
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return text }
        let ns = text as NSString
        var out = text
        for m in regex.matches(in: text, range: NSRange(location: 0, length: ns.length)).reversed() {
            func group(_ i: Int) -> Int? {
                guard i < m.numberOfRanges, m.range(at: i).location != NSNotFound else { return nil }
                return Int(ns.substring(with: m.range(at: i)))
            }
            guard let hour = group(1) ?? group(3) else { continue }
            let minute = group(2) ?? group(4) ?? 0
            out = (out as NSString).replacingCharacters(in: m.range, with: " \(clock(hour, minute, language)) ")
        }
        return out
    }

    private static func clock(_ hour: Int, _ minute: Int, _ language: Language) -> String {
        let twelve = hour % 12 == 0 ? 12 : hour % 12
        let next = twelve % 12 + 1
        switch (language, minute) {
        case (.korean, 0): return "\(hour)시"
        case (.mandarin, 0): return "\(hour)点"
        case (.hindi, 0): return "\(hour) बजे"
        case (_, 0): return "\(hour)"
        case (.spanish, 30): return "\(hour) y media"
        case (.spanish, 15): return "\(hour) y cuarto"
        case (.portuguese, 30): return "\(hour) e meia"
        case (.portuguese, 15): return "\(hour) e 15"
        case (.italian, 30): return "\(hour) e mezza"
        case (.italian, 15): return "\(hour) e un quarto"
        case (.german, 30): return "halb \(next)"
        case (.german, 15): return "viertel nach \(hour)"
        case (.mandarin, 30): return "\(hour)点半"
        case (.mandarin, _): return "\(hour)点\(minute)分"
        case (.korean, 30): return "\(hour)시 반"
        case (.korean, _): return "\(hour)시 \(minute)분"
        case (.hindi, 30) where hour > 2: return "साढ़े \(hour) बजे"
        case (.hindi, _): return "\(hour) \(minute)"
        case (.russian, 30):
            let ordinals = ["первого", "второго", "третьего", "четвёртого", "пятого", "шестого",
                            "седьмого", "восьмого", "девятого", "десятого", "одиннадцатого", "двенадцатого"]
            return "половина \(ordinals[next - 1])"
        default: return "\(hour) \(minute)"
        }
    }

    /// Devanagari and full-width digits become plain ones.
    private static func asciiDigits(_ text: String) -> String {
        guard text.unicodeScalars.contains(where: { (0x0966...0x096F).contains($0.value) || (0xFF10...0xFF19).contains($0.value) }) else { return text }
        return String(String.UnicodeScalarView(text.unicodeScalars.map { s in
            if (0x0966...0x096F).contains(s.value) { return Unicode.Scalar(s.value - 0x0966 + 48)! }
            if (0xFF10...0xFF19).contains(s.value) { return Unicode.Scalar(s.value - 0xFF10 + 48)! }
            return s
        }))
    }

    /// Digits + currency + clock + English number words → the lesson language, so "45 euros" / "forty five euros" grade.
    private static let prepared: NSCache<NSString, NSString> = {
        let cache = NSCache<NSString, NSString>()
        cache.countLimit = 400
        return cache
    }()

    static func prepare(_ text: String, language: Language) -> String {
        // The same lesson lines are compared over and over during one answer.
        let key = "\(language.rawValue)|\(text)" as NSString
        if let hit = prepared.object(forKey: key) { return hit as String }
        var t = foldClock(foldCurrency(asciiDigits(text), language: language), language: language)
        t = foldEnglishNumbers(t, language: language)
        t = spellDigits(t, language: language)
        prepared.setObject(t as NSString, forKey: key)
        return t
    }

    static func spellDigits(_ text: String, language: Language) -> String {
        let plain = asciiDigits(text)
        guard plain.contains(where: { $0.isASCII && $0.isNumber }) else { return plain }
        // "1.000" and "1,000" are one number, not two.
        var joined = plain.replacingOccurrences(of: "(?<=[0-9])[.,](?=[0-9]{3}(?![0-9]))", with: "", options: .regularExpression)
        if language == .korean { joined = koreanMixed(joined) }
        var out = ""
        var digits = ""
        var rest = Substring(joined)
        func flush(next: Substring) {
            guard !digits.isEmpty else { return }
            if let n = Int(digits) {
                let after = next.drop(while: { $0 == " " })
                if language == .korean {
                    let native = koreanCounters.contains { after.hasPrefix($0) && !after.hasPrefix("시간") } ? AgeWords.koreanAge(n) : nil
                    if let word = native ?? sinoKorean(n) {
                        out += " \(word) "
                        digits = ""
                        return
                    }
                } else if language == .mandarin, let word = spell(n, language: language) {
                    out += word
                    digits = ""
                    return
                } else if language != .tagalog, let word = spell(n, language: language) {
                    out += " \(word) "
                    digits = ""
                    return
                }
            }
            out += digits
            digits = ""
        }
        while let ch = rest.first {
            rest = rest.dropFirst()
            if ch.isASCII && ch.isNumber { digits.append(ch) } else { flush(next: String(ch) + rest.prefix(6)); out.append(ch) }
        }
        flush(next: "")
        return out
    }

    private static let englishNumbers: [(String, Int)] = [
        ("ninety nine", 99), ("eighty eight", 88), ("seventy five", 75), ("sixty five", 65),
        ("fifty five", 55), ("forty five", 45), ("forty-five", 45), ("thirty five", 35),
        ("twenty five", 25), ("twenty one", 21), ("twenty two", 22), ("twenty three", 23),
        ("twenty four", 24), ("twenty six", 26), ("twenty seven", 27), ("twenty eight", 28),
        ("twenty nine", 29), ("two hundred fifty", 250), ("two hundred and fifty", 250),
        ("a hundred", 100), ("one hundred", 100),
        ("thirty", 30), ("forty", 40), ("fifty", 50), ("sixty", 60),
        ("seventy", 70), ("eighty", 80), ("ninety", 90), ("hundred", 100), ("twenty", 20),
        ("twelve", 12), ("thirteen", 13), ("fourteen", 14), ("fifteen", 15),
        ("sixteen", 16), ("seventeen", 17), ("eighteen", 18), ("nineteen", 19),
        ("eleven", 11), ("ten", 10), ("nine", 9), ("eight", 8), ("seven", 7),
        ("six", 6), ("five", 5), ("four", 4), ("three", 3), ("two", 2), ("one", 1), ("zero", 0)
    ]
    private static let englishWords: Set<String> = Set(englishNumbers.flatMap { $0.0.split(separator: " ").map(String.init) })

    /// STT sometimes writes English number words even when the learner spoke the target language.
    private static func foldEnglishNumbers(_ text: String, language: Language) -> String {
        guard language != .tagalog, !text.contains("…") else { return text }
        let present = text.lowercased().split(whereSeparator: { !$0.isLetter && $0 != "-" })
        guard present.contains(where: { englishWords.contains(String($0)) }) else { return text }
        var result = text.lowercased()
        for (phrase, value) in englishNumbers {
            let pattern = "\\b" + NSRegularExpression.escapedPattern(for: phrase) + "\\b"
            result = result.replacingOccurrences(of: pattern, with: " \(value) ", options: .regularExpression)
        }
        return result
    }

    // MARK: - One spelling per number

    /// Variants of the same number or currency, already lowercased and folded.
    private static let variants: [Language: [String: String]] = {
        var pt = ["duas": "dois", "catorze": "quatorze"]
        for h in ["duzent", "trezent", "quatrocent", "quinhent", "seiscent", "setecent", "oitocent", "novecent"] { pt[h + "as"] = h + "os" }
        var es = ["veintiun": "veintiuno", "veintiuna": "veintiuno", "euro": "euros"]
        for h in ["doscient", "trescient", "cuatrocient", "quinient", "seiscient", "setecient", "ochocient", "novecient"] { es[h + "as"] = h + "os" }
        var it = ["euros": "euro"]
        for t in ["vent", "trent", "quarant", "cinquant", "sessant", "settant", "ottant", "novant"] { it[t + "un"] = t + "uno" }
        let de = ["einhundert": "hundert", "eintausend": "tausend", "euros": "euro"]
        let ru = ["две": "два", "одна": "один", "одно": "один"]
        let hi = ["छः": "छह", "छे": "छह", "पांच": "पाँच", "रुपए": "रुपये", "रुपया": "रुपये", "रूपये": "रुपये", "रूपए": "रुपये"]
        let raw: [Language: [String: String]] = [.portuguese: pt, .spanish: es, .italian: it, .german: de, .russian: ru, .hindi: hi]
        var out: [Language: [String: String]] = [:]
        for (language, map) in raw {
            var folded: [String: String] = [:]
            for (k, v) in map {
                folded[SpeechGrade.normalize(k, language: language)] = SpeechGrade.normalize(v, language: language)
            }
            out[language] = folded
        }
        return out
    }()

    static func canonical(_ word: String, language: Language) -> String {
        variants[language]?[word] ?? word
    }

    static func mandarinCanonical(_ word: String) -> String {
        word.replacingOccurrences(of: "两", with: "二")
            .replacingOccurrences(of: "元", with: "块")
            .replacingOccurrences(of: "零零", with: "零")
    }

    static func oneForms(_ language: Language) -> [String] {
        switch language {
        case .spanish, .italian: return ["un", "una"]
        case .portuguese: return ["uma"]
        case .german: return ["ein", "eine", "einen", "einem", "einer"]
        default: return []
        }
    }

    /// "uno" heard for "un" is the same count when the digit form came through.
    static func sameNumber(_ heard: String, _ target: String, language: Language) -> Bool {
        switch language {
        case .spanish: return (heard == "uno" && (target == "un" || target == "una")) || (heard == "un" && target == "uno")
        case .german: return heard == "eins" && target == "ein"
        default: return false
        }
    }

    // MARK: - Korean

    static let koreanCounters = ["살", "시", "명", "개", "잔", "병", "마리", "권", "장", "그루"]

    /// "3만 2천" is 32000.
    private static func koreanMixed(_ text: String) -> String {
        guard text.contains("만") || text.contains("천") || text.contains("백") else { return text }
        guard let regex = try? NSRegularExpression(pattern: "(?:[0-9]+\\s*[만천백]\\s*)+[0-9]*") else { return text }
        let ns = text as NSString
        var out = text
        for m in regex.matches(in: text, range: NSRange(location: 0, length: ns.length)).reversed() {
            var total = 0, current = 0, chunk = 0
            for ch in ns.substring(with: m.range) {
                if let d = ch.wholeNumberValue, ch.isASCII { current = current * 10 + d }
                else if ch == "백" { chunk += current * 100; current = 0 }
                else if ch == "천" { chunk += current * 1000; current = 0 }
                else if ch == "만" { total += (chunk + current) * 10000; chunk = 0; current = 0 }
            }
            let value = total + chunk + current
            let endsSpace = ns.substring(with: m.range).hasSuffix(" ") ? " " : ""
            out = (out as NSString).replacingCharacters(in: m.range, with: "\(value)\(endsSpace)")
        }
        return out
    }

    static func sinoKorean(_ n: Int) -> String? {
        guard n > 0, n < 100_000_000 else { return nil }
        let digits = ["", "일", "이", "삼", "사", "오", "육", "칠", "팔", "구"]
        func group(_ v: Int) -> String {
            var s = ""
            for (place, mark) in [(1000, "천"), (100, "백"), (10, "십")] {
                let d = (v / place) % 10
                if d > 0 { s += (d == 1 ? "" : digits[d]) + mark }
            }
            return s + digits[v % 10]
        }
        let high = n / 10000, low = n % 10000
        if high == 0 { return group(low) }
        let head = (high == 1 ? "" : group(high)) + "만"
        return low == 0 ? head : "\(head) \(group(low))"
    }

    private static let koreanNumbers: Set<String> = {
        var set = Set<String>()
        for n in 2...99 {
            if let k = AgeWords.koreanAge(n) { set.insert(k) }
            if n >= 10, let k = sinoKorean(n) { set.insert(k) }
        }
        for n in stride(from: 100, through: 900, by: 100) { if let k = sinoKorean(n) { set.insert(k) } }
        for n in stride(from: 1000, through: 9000, by: 1000) { if let k = sinoKorean(n) { set.insert(k) } }
        for n in stride(from: 10000, through: 100000, by: 10000) { if let k = sinoKorean(n) { set.insert(k) } }
        return set
    }()

    static func isKoreanNumber(_ word: String) -> Bool { koreanNumbers.contains(word) }

    static func spell(_ n: Int, language: Language) -> String? {
        if language == .korean { return sinoKorean(n) }
        if language == .mandarin, n >= 10_000, n < 100_000_000 {
            let rest = n % 10_000
            return mandarin(n / 10_000) + "万" + (rest == 0 ? "" : (rest < 1000 ? "零" : "") + mandarin(rest))
        }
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

    private static let hindiWords: [String] = {
        let low = ["शून्य", "एक", "दो", "तीन", "चार", "पाँच", "छह", "सात", "आठ", "नौ", "दस", "ग्यारह", "बारह"]
        let middle = (13...70).map { AgeWords.hindi[$0] ?? "" }
        let high = ["इकहत्तर", "बहत्तर", "तिहत्तर", "चौहत्तर", "पचहत्तर", "छिहत्तर", "सतहत्तर", "अठहत्तर", "उन्यासी", "अस्सी",
                    "इक्यासी", "बयासी", "तिरासी", "चौरासी", "पचासी", "छियासी", "सत्तासी", "अट्ठासी", "नवासी", "नब्बे",
                    "इक्यानबे", "बानबे", "तिरानबे", "चौरानबे", "पचानबे", "छियानबे", "सत्तानबे", "अट्ठानबे", "निन्यानबे"]
        return low + middle + high
    }()

    /// Hindi has a separate word for every number below a hundred.
    private static func hindi(_ n: Int) -> String? {
        if n < 100 { return hindiWords[n] }
        if n == 100 { return "सौ" }
        var parts: [String] = []
        var rest = n
        if rest >= 1000 { parts.append(hindiWords[rest / 1000] + " हज़ार"); rest %= 1000 }
        if rest >= 100 { parts.append(hindiWords[rest / 100] + " सौ"); rest %= 100 }
        if rest > 0 { parts.append(hindiWords[rest]) }
        return parts.joined(separator: " ")
    }
}

/// Builds one utterance out of the recognizer's partial results.
/// After a short pause iOS may start its partial result over inside the same request,
/// so "Tengo" followed by "veintidós años" has to stay one line.
struct TranscriptAssembler {
    private(set) var kept = ""
    private var segment = ""
    private var segmentClosed = false

    var text: String { Self.join(kept, segment) }

    mutating func update(_ partial: String, closesSegment: Bool = false) {
        let piece = partial.trimmingCharacters(in: .whitespacesAndNewlines)
        if !piece.isEmpty {
            if !segment.isEmpty, Self.restarted(from: segment, to: piece) || (segmentClosed && !Self.continues(segment, piece)) {
                kept = Self.join(kept, segment)
            }
            segment = piece
            segmentClosed = closesSegment
        } else if closesSegment {
            segmentClosed = true
        }
    }

    /// The recognition request ended. Whatever it heard stays.
    mutating func endRequest() {
        kept = text
        segment = ""
        segmentClosed = false
    }

    mutating func reset() {
        kept = ""
        segment = ""
        segmentClosed = false
    }

    private static func tokens(_ s: String) -> [String] {
        s.lowercased().split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init)
    }

    private static func continues(_ old: String, _ new: String) -> Bool {
        guard let a = tokens(old).first, let b = tokens(new).first else { return true }
        return a == b || a.hasPrefix(b) || b.hasPrefix(a) || a.first == b.first
    }

    /// A fresh opening word where the old text used to start means an earlier segment was dropped.
    private static func restarted(from old: String, to new: String) -> Bool {
        let before = tokens(old), after = tokens(new)
        guard let a = before.first, let b = after.first, a != b else { return false }
        if a.hasPrefix(b) || b.hasPrefix(a) || a.first == b.first { return false }
        // A revision of a longer line keeps some of its later words.
        let shared = Set(before).intersection(after)
        if !shared.isEmpty { return false }
        // A revision usually resembles the word it replaces. Only a clearly different opening counts.
        let previous = before.joined(separator: ""), next = after.joined(separator: "")
        guard previous.count >= 3 else { return false }
        let common = zip(previous, next).filter { $0 == $1 }.count
        return common * 3 <= min(previous.count, next.count)
    }

    static func join(_ base: String, _ piece: String) -> String {
        let head = base.trimmingCharacters(in: .whitespacesAndNewlines)
        let tail = piece.trimmingCharacters(in: .whitespacesAndNewlines)
        if tail.isEmpty { return head }
        if head.isEmpty { return tail }
        if tail.hasPrefix(head) { return tail }
        return head + " " + tail
    }
}
