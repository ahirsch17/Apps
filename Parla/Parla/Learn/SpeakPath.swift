import Foundation

/// Central registry for the shared curriculum across every supported language.
/// Every language follows the same college-style stage ramp and AP-inspired thematic units,
/// supplying its own localized data and optional linguistic rules.
enum SpeakPath {
    static let repsToPass = 3
    /// Scripted rounds to finish before Call / Text unlock off-script conversation.
    static let scenesBeforeFreeTalk = 4

    /// The learner's details from setup. They fill the "my name is…", "I'm from…" and age lines.
    /// Set by SettingsStore, so every screen reads the same values.
    static var playerName = ""
    static var playerAge = 0
    static var playerHometown = ""

    static func topics(for language: Language) -> [PathTopic] {
        let base = baseTopics(for: language)
        let name = String(playerName.trimmingCharacters(in: .whitespacesAndNewlines).prefix(20))
        let town = String(playerHometown.trimmingCharacters(in: .whitespacesAndNewlines).prefix(30))
        let age = playerAge > 0 ? min(playerAge, 99) : 0
        guard !name.isEmpty || age > 0 || !town.isEmpty else { return base }
        return base.map { $0.personalized(name: name, age: age, hometown: town, language: language) }
    }

    private static func baseTopics(for language: Language) -> [PathTopic] {
        insertFamily(courseTopics(for: language), language: language)
    }

    /// Meeting the family is why many people start, so it comes right after hello and how are you.
    private static func insertFamily(_ topics: [PathTopic], language: Language) -> [PathTopic] {
        guard let feel = topics.firstIndex(where: { $0.id.hasSuffix("-feel") }) else { return topics }
        var out = topics
        out.insert(contentsOf: FamilyTopics.topics(for: language), at: feel + 1)
        return out
    }

    private static func courseTopics(for language: Language) -> [PathTopic] {
        let core: [PathTopic]
        switch language {
        case .spanish: return SpanishPath.topics
        case .portuguese: return PortuguesePath.topics + PortugueseAdvanced.topics
        case .german: core = GermanPath.topics + GermanAdvanced.topics
        case .italian: core = ItalianPath.topics + ItalianAdvanced.topics
        case .tagalog: core = TagalogPath.topics + TagalogAdvanced.topics
        case .korean: core = KoreanPath.topics + KoreanAdvanced.topics
        case .hindi: core = HindiPath.topics + HindiAdvanced.topics
        case .mandarin: core = MandarinPath.topics + MandarinAdvanced.topics
        case .russian: core = RussianPath.topics + RussianAdvanced.topics
        }
        return insertNumberClock(core, language: language)
    }

    /// Prices + clock pattern chapters right after weather, so scratch learners meet number shapes before shopping scenes.
    private static func insertNumberClock(_ topics: [PathTopic], language: Language) -> [PathTopic] {
        let extras = PatternBasics.topics(for: language)
        guard !extras.isEmpty else { return topics }
        if let weatherIdx = topics.firstIndex(where: { $0.id.hasSuffix("-weather") }) {
            var out = topics
            out.insert(contentsOf: extras, at: weatherIdx + 1)
            return out
        }
        return topics + extras
    }

    static func rules(for language: Language) -> LanguageRules {
        switch language {
        case .spanish: return SpanishPath.rules
        case .german: return GermanPath.rules
        case .italian: return ItalianPath.rules
        case .portuguese: return PortuguesePath.rules
        case .tagalog: return TagalogPath.rules
        case .korean: return KoreanPath.rules
        case .hindi: return HindiPath.rules
        case .mandarin: return MandarinPath.rules
        case .russian: return RussianPath.rules
        }
    }

    static func topic(_ id: String, language: Language) -> PathTopic? {
        topics(for: language).first { $0.id == id }
    }

    /// The first lesson's about-you lines, filled with these details, for previewing before they're saved.
    static func aboutYouLines(for language: Language, name: String, age: Int, hometown: String) -> [String] {
        guard let first = baseTopics(for: language).first else { return [] }
        let filled = first.personalized(name: name, age: age, hometown: hometown, language: language)
        return ["-you-name", "-you-age", "-you-from"].compactMap { suffix in
            filled.phrases.first { $0.id.hasSuffix(suffix) }?.line
        }
    }

    static func topics(for language: Language, unit: CurriculumUnit) -> [PathTopic] {
        topics(for: language).filter { $0.unit == unit }
    }

    static func topics(for language: Language, stage: CurriculumStage) -> [PathTopic] {
        topics(for: language).filter { $0.stage == stage }
    }
}

/// Spanish number words for ages, so "Tengo veintitrés años" can be said out loud.
enum SpanishNumber {
    private static let units = [
        "cero", "uno", "dos", "tres", "cuatro", "cinco", "seis", "siete", "ocho", "nueve",
        "diez", "once", "doce", "trece", "catorce", "quince", "dieciséis", "diecisiete", "dieciocho", "diecinueve",
        "veinte", "veintiuno", "veintidós", "veintitrés", "veinticuatro", "veinticinco", "veintiséis", "veintisiete", "veintiocho", "veintinueve"
    ]
    private static let tens = ["", "", "veinte", "treinta", "cuarenta", "cincuenta", "sesenta", "setenta", "ochenta", "noventa"]

    static func word(_ n: Int) -> String {
        let n = min(max(n, 0), 99)
        if n < 30 { return units[n] }
        let unit = n % 10
        return unit == 0 ? tens[n / 10] : "\(tens[n / 10]) y \(units[unit])"
    }

    /// "veintiún años", "treinta y un años", "un año". Uno shortens before a noun, the way Spanish does it.
    static func yearsPhrase(_ age: Int) -> String {
        let n = min(max(age, 1), 99)
        if n == 1 { return "un año" }
        var w = word(n)
        if w.hasSuffix("veintiuno") {
            w = String(w.dropLast("veintiuno".count)) + "veintiún"
        } else if w.hasSuffix("uno") {
            w = String(w.dropLast(1))
        }
        return "\(w) años"
    }
}

extension PathTopic {
    /// Puts the name in place of "…", with a space in front when the blank follows a word ("Me llamo…" becomes "Me llamo Alex").
    private func fillBlank(_ text: String, with value: String) -> String {
        let parts = text.components(separatedBy: "…")
        guard parts.count > 1, !value.isEmpty else { return text }
        var result = parts[0]
        for part in parts.dropFirst() {
            // Chinese runs words together ("我叫Jack"), and Tagalog joins taga- to the place ("Taga-Boston"), so no space there.
            let followsWord = result.last.map { char in
                !char.isWhitespace && char != "-" && !char.unicodeScalars.contains { (0x3400...0x9FFF).contains($0.value) }
            } ?? false
            result += (followsWord ? " " : "") + value + part
        }
        return result
    }

    /// Korean says 이에요 after a final consonant and 예요 after a vowel, so the ending follows how the name sounds in Korean.
    /// Latin names are judged by how they're usually written in Hangul: Jack is 잭이에요, but Alex is 알렉스예요.
    static func koreanCopula(_ line: String, name: String, language: Language) -> String {
        guard language == .korean, !name.isEmpty, line.contains(name + "이에요") else { return line }
        return line.replacingOccurrences(of: name + "이에요", with: name + (koreanEndsInConsonant(name) ? "이에요" : "예요"))
    }

    private static func koreanEndsInConsonant(_ name: String) -> Bool {
        if let last = name.unicodeScalars.last, (0xAC00...0xD7A3).contains(last.value) {
            return (last.value - 0xAC00) % 28 != 0
        }
        let lower = name.lowercased()
        return ["n", "m", "l", "ng", "ck", "b", "p"].contains { lower.hasSuffix($0) }
    }

    /// Later lines that say where the learner is from. Their "…" is the hometown.
    static let hometownLines: Set<String> = ["ap-gram-ser-from", "ap-gram-ser-q1", "ap-lang-world-accent"]

    /// The learner's own details go into their lines. Only the wording changes, so grading still works on the same words.
    /// The name goes in everywhere. The hometown goes in wherever the "from" line has a blank, and the age wherever
    /// that language has its number words (AgeWords). Other lines keep their fixed wording.
    func personalized(name: String, age: Int, hometown: String, language: Language) -> PathTopic {
        let town = hometown.isEmpty ? "" : hometown.prefix(1).uppercased() + hometown.dropFirst()
        let fromLine = phrases.first { $0.id.hasSuffix("-you-from") }?.line
        let ageLine = phrases.first { $0.id.hasSuffix("-you-age") || $0.id.hasSuffix("-feel-age") }?.line
        let spokenAge = age > 0 ? AgeWords.line(age, language: language) : nil
        let newPhrases = phrases.map { p -> PathPhrase in
            var english = p.english
            var line = p.line
            var mustHear = p.mustHear
            var gloss = p.gloss
            if p.id.hasSuffix("-you-name") {
                english = fillBlank(english, with: name)
                line = Self.koreanCopula(fillBlank(line, with: name), name: name, language: language)
            } else if p.id.hasSuffix("-you-from") || Self.hometownLines.contains(p.id) {
                english = fillBlank(english, with: town)
                line = fillBlank(line, with: town)
            } else if (p.id.hasSuffix("-you-age") || p.id.hasSuffix("-feel-age")), let spokenAge {
                english = "I'm \(age) years old"
                line = spokenAge
                mustHear = AgeWords.anchor(language) ?? mustHear
                gloss = AgeWords.gloss(age, language: language) ?? gloss
            } else {
                return p
            }
            return PathPhrase(
                id: p.id,
                english: english,
                line: line,
                mustHear: mustHear,
                tip: p.tip,
                cue: p.cue,
                cueEnglish: p.cueEnglish,
                nudge: p.nudge,
                example: p.example,
                gloss: gloss
            )
        }
        let newBeats = beats.map { b -> PathBeat in
            var coach = b.coach
            if b.id.hasSuffix("-you-q1") {
                coach = Self.koreanCopula(fillBlank(coach, with: name), name: name, language: language)
            } else if Self.hometownLines.contains(b.id) || (b.id.contains("-you-q") && b.coach == fromLine) {
                coach = fillBlank(coach, with: town)
            } else if let spokenAge, let ageLine, b.coach == ageLine {
                coach = spokenAge
            } else {
                return b
            }
            return PathBeat(
                id: b.id,
                ask: b.ask,
                askEnglish: b.askEnglish,
                accept: b.accept,
                coach: coach,
                storyContext: b.storyContext,
                nudge: b.nudge,
                rephrase: b.rephrase,
                example: b.example,
                confirmsBack: b.confirmsBack,
                coachEnglish: b.coachEnglish,
                askSpeaker: b.askSpeaker,
                askCast: b.askCast,
                sceneOverlay: b.sceneOverlay
            )
        }
        return PathTopic(
            id: id,
            title: title,
            emoji: emoji,
            unit: unit,
            stage: stage,
            situation: situation,
            summaryLines: phrases.contains { Self.hometownLines.contains($0.id) } ? fillBlank(summaryLines, with: town) : summaryLines,
            sceneAsset: sceneAsset,
            phrases: newPhrases,
            beats: newBeats
        )
    }
}

/// "Tenho vinte e três anos", "Ho ventitré anni", "Ich bin dreiundzwanzig Jahre alt": the age line said as words.
/// Nil for languages whose age line stays fixed.
enum AgeWords {
    static func line(_ age: Int, language: Language) -> String? {
        let n = min(max(age, 1), 99)
        switch language {
        case .spanish: return "Tengo " + SpanishNumber.yearsPhrase(n)
        case .portuguese: return n == 1 ? "Tenho um ano" : "Tenho \(portuguese(n)) anos"
        case .italian: return n == 1 ? "Ho un anno" : "Ho \(italian(n)) anni"
        case .german: return n == 1 ? "Ich bin ein Jahr alt" : "Ich bin \(german(n)) Jahre alt"
        case .russian: return NumberWords.spell(n, language: .russian).map { "Мне \($0) \(russianYears(n))" }
        case .mandarin: return n == 2 ? "我今年两岁" : NumberWords.spell(n, language: .mandarin).map { "我今年\($0)岁" }
        case .korean: return koreanAge(n).map { "저는 \($0) 살이에요" }
        case .hindi: return hindi[n].map { "मैं \($0) साल का हूँ" }
        case .tagalog: return tagalogAge(n).map { "\($0) taong gulang ako" }
        }
    }

    /// The word every age line keeps, whatever the number. Lines whose taught number would be wrong for the learner use it.
    static func anchor(_ language: Language) -> [String]? {
        switch language {
        case .russian: return ["мне"]
        case .mandarin: return ["岁"]
        case .korean: return ["살"]
        case .hindi: return ["साल"]
        case .tagalog: return ["gulang"]
        default: return nil
        }
    }

    /// Which chunk is the number vs “years old” — shown under the card so scratch learners aren't guessing.
    static func gloss(_ age: Int, language: Language) -> String? {
        let n = min(max(age, 1), 99)
        let num = NumberWords.spell(n, language: language) ?? "\(n)"
        switch language {
        case .spanish:
            return "Tengo = I have · \(num) = \(n) · años = years"
        case .portuguese:
            return n == 1
                ? "Tenho = I have · um = 1 · ano = year"
                : "Tenho = I have · \(num) = \(n) · anos = years"
        case .italian:
            return n == 1
                ? "Ho = I have · un = 1 · anno = year"
                : "Ho = I have · \(num) = \(n) · anni = years"
        case .german:
            return n == 1
                ? "Ich bin = I am · ein = 1 · Jahr = year · alt = old"
                : "Ich bin = I am · \(num) = \(n) · Jahre = years · alt = old"
        case .russian:
            return "Мне = to me · \(num) = \(n) · \(russianYears(n)) = year(s)"
        case .mandarin:
            let count = n == 2 ? "两" : num
            return "我 = I · 今年 = this year · \(count) = \(n) · 岁 = years old"
        case .korean:
            guard let native = koreanAge(n) else { return "저는 = I · \(n) · 살이에요 = years old" }
            return "저는 = I · \(native) = \(n) · 살이에요 = years old"
        case .hindi:
            guard let h = hindi[n] else { return nil }
            return "मैं = I · \(h) = \(n) · साल = years · का हूँ = am (masculine)"
        case .tagalog:
            guard let t = tagalogAge(n) else { return nil }
            // tagalogAge already includes linker forms like "Dalawampung"
            return "\(t) = \(n) · taong gulang = years old · ako = I"
        }
    }

    /// Один год, два года, пять лет: the noun follows the last digit, and 11 to 14 always take лет.
    private static func russianYears(_ n: Int) -> String {
        let last = n % 10, lastTwo = n % 100
        if (11...14).contains(lastTwo) { return "лет" }
        if last == 1 { return "год" }
        if (2...4).contains(last) { return "года" }
        return "лет"
    }

    /// Tagalog numbers joined to "taong gulang" with the linker: -ng after a vowel, na after a consonant.
    /// Dalawampu't limang taong gulang, apatnapu't anim na taong gulang.
    private static func tagalogAge(_ n: Int) -> String? {
        let units = ["", "isa", "dalawa", "tatlo", "apat", "lima", "anim", "pito", "walo", "siyam"]
        let teens = ["sampu", "labing-isa", "labindalawa", "labintatlo", "labing-apat", "labinlima", "labing-anim", "labimpito", "labingwalo", "labinsiyam"]
        let tens = ["", "", "dalawampu", "tatlumpu", "apatnapu", "limampu", "animnapu", "pitumpu", "walumpu", "siyamnapu"]
        guard (1...99).contains(n) else { return nil }
        let number: String
        switch n {
        case 1...9: number = units[n]
        case 10...19: number = teens[n - 10]
        default: number = n % 10 == 0 ? tens[n / 10] : "\(tens[n / 10])'t \(units[n % 10])"
        }
        let linked = "aeiou".contains(number.last ?? "x") ? number + "ng" : number + " na"
        return linked.prefix(1).uppercased() + linked.dropFirst()
    }

    /// Ages use native Korean numbers in their counter forms: 스무 살, 스물세 살, 서른한 살.
    private static func koreanAge(_ n: Int) -> String? {
        let units = ["", "한", "두", "세", "네", "다섯", "여섯", "일곱", "여덟", "아홉"]
        let tens = ["", "열", "스물", "서른", "마흔", "쉰", "예순", "일흔", "여든", "아흔"]
        guard (1...99).contains(n) else { return nil }
        if n == 20 { return "스무" }
        return tens[n / 10] + units[n % 10]
    }

    /// Hindi has its own word for every number. These are the ages a learner is likely to be.
    private static let hindi: [Int: String] = [
        13: "तेरह", 14: "चौदह", 15: "पंद्रह", 16: "सोलह", 17: "सत्रह", 18: "अठारह", 19: "उन्नीस", 20: "बीस",
        21: "इक्कीस", 22: "बाईस", 23: "तेईस", 24: "चौबीस", 25: "पच्चीस", 26: "छब्बीस", 27: "सत्ताईस", 28: "अट्ठाईस", 29: "उनतीस", 30: "तीस",
        31: "इकतीस", 32: "बत्तीस", 33: "तैंतीस", 34: "चौंतीस", 35: "पैंतीस", 36: "छत्तीस", 37: "सैंतीस", 38: "अड़तीस", 39: "उनतालीस", 40: "चालीस",
        41: "इकतालीस", 42: "बयालीस", 43: "तैंतालीस", 44: "चवालीस", 45: "पैंतालीस", 46: "छियालीस", 47: "सैंतालीस", 48: "अड़तालीस", 49: "उनचास", 50: "पचास",
        51: "इक्यावन", 52: "बावन", 53: "तिरपन", 54: "चौवन", 55: "पचपन", 56: "छप्पन", 57: "सत्तावन", 58: "अट्ठावन", 59: "उनसठ", 60: "साठ",
        61: "इकसठ", 62: "बासठ", 63: "तिरसठ", 64: "चौंसठ", 65: "पैंसठ", 66: "छियासठ", 67: "सड़सठ", 68: "अड़सठ", 69: "उनहत्तर", 70: "सत्तर"
    ]

    private static func portuguese(_ n: Int) -> String {
        let units = ["zero", "um", "dois", "três", "quatro", "cinco", "seis", "sete", "oito", "nove", "dez", "onze", "doze",
                     "treze", "catorze", "quinze", "dezesseis", "dezessete", "dezoito", "dezenove"]
        let tens = ["", "", "vinte", "trinta", "quarenta", "cinquenta", "sessenta", "setenta", "oitenta", "noventa"]
        if n < 20 { return units[n] }
        let u = n % 10
        return u == 0 ? tens[n / 10] : "\(tens[n / 10]) e \(units[u])"
    }

    /// Ventuno and ventotto drop the vowel, and ventitré takes an accent. Before "anni", -uno shortens to -un.
    private static func italian(_ n: Int) -> String {
        let units = ["zero", "uno", "due", "tre", "quattro", "cinque", "sei", "sette", "otto", "nove", "dieci", "undici", "dodici",
                     "tredici", "quattordici", "quindici", "sedici", "diciassette", "diciotto", "diciannove"]
        let tens = ["", "", "venti", "trenta", "quaranta", "cinquanta", "sessanta", "settanta", "ottanta", "novanta"]
        if n < 20 { return units[n] }
        let ten = tens[n / 10]
        switch n % 10 {
        case 0: return ten
        case 1: return String(ten.dropLast()) + "un"
        case 3: return ten + "tré"
        case 8: return String(ten.dropLast()) + "otto"
        default: return ten + units[n % 10]
        }
    }

    /// Ones come before tens: dreiundzwanzig. Eins becomes ein inside a compound.
    private static func german(_ n: Int) -> String {
        let units = ["null", "eins", "zwei", "drei", "vier", "fünf", "sechs", "sieben", "acht", "neun", "zehn", "elf", "zwölf",
                     "dreizehn", "vierzehn", "fünfzehn", "sechzehn", "siebzehn", "achtzehn", "neunzehn"]
        let tens = ["", "", "zwanzig", "dreißig", "vierzig", "fünfzig", "sechzig", "siebzig", "achtzig", "neunzig"]
        if n < 20 { return units[n] }
        let u = n % 10
        if u == 0 { return tens[n / 10] }
        return (u == 1 ? "ein" : units[u]) + "und" + tens[n / 10]
    }
}

/// Number, price, and clock pattern chapters for languages that don't already have Spanish/Portuguese survival.
/// Cards teach the shape; scene beats use different amounts/hours so the learner transfers the pattern.
enum PatternBasics {
    static func topics(for language: Language) -> [PathTopic] {
        switch language {
        case .german: return [germanPrices, germanClock]
        case .italian: return [italianPrices, italianClock]
        case .tagalog: return [tagalogPrices, tagalogClock]
        case .korean: return [koreanPrices, koreanClock]
        case .hindi: return [hindiPrices, hindiClock]
        case .mandarin: return [mandarinPrices, mandarinClock]
        case .russian: return [russianPrices, russianClock]
        case .spanish, .portuguese: return []
        }
    }

    // MARK: - Helpers

    private static func p(
        _ id: String,
        _ english: String,
        _ line: String,
        _ mustHear: [String],
        tip: String = "",
        cue: String = "",
        cueEnglish: String = "",
        nudge: String = "",
        gloss: String = ""
    ) -> PathPhrase {
        PathPhrase(
            id: id, english: english, line: line, mustHear: mustHear,
            tip: tip, cue: cue, cueEnglish: cueEnglish, nudge: nudge, gloss: gloss
        )
    }

    private static func b(
        _ id: String,
        _ ask: String,
        _ askEnglish: String,
        _ accept: [String],
        _ coach: String,
        nudge: String = "",
        confirms: Bool = false
    ) -> PathBeat {
        PathBeat(
            id: id, ask: ask, askEnglish: askEnglish, accept: accept, coach: coach,
            nudge: nudge, confirmsBack: confirms
        )
    }

    private static func t(
        _ id: String,
        _ title: String,
        _ emoji: String,
        situation: String,
        lines: String,
        scene: String,
        phrases: [PathPhrase],
        beats: [PathBeat]
    ) -> PathTopic {
        PathTopic(
            id: id, title: title, emoji: emoji, unit: .foundation, stage: .survive,
            tense: situation, tensePlain: lines, sceneAsset: scene,
            phrases: phrases, beats: beats
        )
    }

    // MARK: - German

    private static let germanPrices = t(
        "de-sv-prices", "Prices at the stall", "💶",
        situation: "Learn how German prices are built. Cards show the pattern; the scene uses different amounts",
        lines: "Was kostet das? Zweiunddreißig Euro? Das ist teuer. Haben Sie etwas Günstigeres?",
        scene: "scene_stall",
        phrases: [
            p("de-sv-price-ask", "How much is it?", "Was kostet das?", ["kostet"],
              tip: "Was kostet…? for one thing. Several: Was kosten die…?",
              cue: "Diese Jacke ist aus Leder.", cueEnglish: "This jacket is leather.",
              gloss: "Was = what · kostet = costs · das = that"),
            p("de-sv-price-pattern", "Thirty-two euros? (pattern)", "Zweiunddreißig Euro?", ["zweiunddreissig", "euro"],
              tip: "German flips ones and tens: zwei-und-dreißig = two-and-thirty. Swap the digits: fünfundvierzig, achtundsechzig — same shape.",
              cue: "Das kostet zweiunddreißig Euro.", cueEnglish: "That costs thirty-two euros.",
              gloss: "zwei = 2 · und = and · dreißig = 30 · Euro = euros"),
            p("de-sv-price-hundert", "A hundred euros? (pattern)", "Hundert Euro?", ["hundert", "euro"],
              tip: "Hundert = 100. Then hundertzwanzig, hundertfünfzig…",
              cue: "Das macht hundert Euro.", cueEnglish: "That comes to a hundred euros.",
              gloss: "Hundert = 100 · Euro = euros"),
            p("de-sv-price-teuer", "That's expensive", "Das ist teuer", ["teuer"],
              tip: "Teuer = expensive. Opposite: günstig / billig.",
              cue: "Das kostet dreihundert Euro.", cueEnglish: "That costs three hundred euros.",
              gloss: "Das = that · ist = is · teuer = expensive"),
            p("de-sv-price-cheaper", "Do you have anything cheaper?", "Haben Sie etwas Günstigeres?", ["gunstigeres", "etwas"],
              tip: "Haben Sie…? is polite with shop staff.",
              cue: "Es ist sehr gute Qualität.", cueEnglish: "It's very good quality.",
              gloss: "Haben Sie = do you have · etwas = something · Günstigeres = cheaper")
        ],
        beats: [
            b("de-sv-price-q1", "Schau, diese Jacke ist aus Leder.", "Look, this jacket is leather.",
              ["was+kostet"], "Was kostet das?", nudge: "Ask the price."),
            b("de-sv-price-q2", "Das kostet fünfundvierzig Euro.", "That costs forty-five euros.",
              ["funfundvierzig"], "Fünfundvierzig Euro?",
              nudge: "Same flip pattern as zweiunddreißig — say this price back.", confirms: true),
            b("de-sv-price-q3", "Die Wolljacke kostet hundertfünfzig Euro.", "The wool one is a hundred fifty euros.",
              ["hundertfunfzig"], "Hundertfünfzig Euro?",
              nudge: "Hundert + the rest — say it back.", confirms: true),
            b("de-sv-price-q4", "Und der Mantel kostet dreihundert Euro.", "And the coat costs three hundred euros.",
              ["dreihundert", "teuer"], "Dreihundert Euro?, or Das ist teuer", confirms: true),
            b("de-sv-price-q5", "Es ist sehr gute Qualität.", "It's very good quality.",
              ["gunstigeres", "etwas"], "Haben Sie etwas Günstigeres?",
              nudge: "Ask for something cheaper.")
        ]
    )

    private static let germanClock = t(
        "de-sv-clock", "Telling the time", "🕐",
        situation: "Learn the clock patterns, then use them when someone asks what time it is",
        lines: "Wie spät ist es? Es ist halb sechs. Um wie viel Uhr gehst du? Ich gehe um sechs.",
        scene: "scene_plaza",
        phrases: [
            p("de-sv-clock-ask", "What time is it?", "Wie spät ist es?", ["spat", "wie"],
              tip: "Everyday ask. Also: Wie viel Uhr ist es?",
              gloss: "Wie = how · spät = late · ist es = is it"),
            p("de-sv-clock-hour", "It's two o'clock (pattern)", "Es ist zwei Uhr", ["zwei", "uhr"],
              tip: "Es ist + hour + Uhr. Swap the hour: drei Uhr, acht Uhr…",
              cue: "Wie spät ist es?", cueEnglish: "What time is it?",
              gloss: "Es ist = it is · zwei = 2 · Uhr = o'clock"),
            p("de-sv-clock-halb", "It's half past five (pattern)", "Es ist halb sechs", ["halb", "sechs"],
              tip: "Halb sechs = half toward six = 5:30. German looks ahead to the next hour.",
              cue: "Wie spät ist es?", cueEnglish: "What time is it?",
              gloss: "Es ist = it is · halb = half (to) · sechs = 6"),
            p("de-sv-clock-at", "At seven (pattern)", "Um sieben Uhr", ["um", "sieben"],
              tip: "Um + hour answers Wann…? / Um wie viel Uhr…?",
              cue: "Um wie viel Uhr treffen wir uns?", cueEnglish: "What time shall we meet?",
              gloss: "Um = at · sieben = 7 · Uhr = o'clock"),
            p("de-sv-clock-leave", "I get off at five (pattern)", "Ich gehe um fünf", ["gehe", "funf"],
              tip: "Ich gehe um… = I leave / get off at… Swap the hour.",
              cue: "Um wie viel Uhr gehst du von der Arbeit?", cueEnglish: "What time do you get off work?",
              gloss: "Ich gehe = I go/leave · um = at · fünf = 5")
        ],
        beats: [
            b("de-sv-clock-q1", "Oh, wir kommen zu spät.", "Oh, we're running late.",
              ["wie+spat", "wie+viel"], "Wie spät ist es?", nudge: "Ask what time it is."),
            b("de-sv-clock-q2", "Wie spät ist es?", "What time is it?",
              ["halb+funf", "halb"], "Es ist halb fünf",
              nudge: "Same halb pattern — half toward five = 4:30."),
            b("de-sv-clock-q3", "Um wie viel Uhr gehst du von der Arbeit?", "What time do you get off work?",
              ["um+sechs", "gehe"], "Ich gehe um sechs",
              nudge: "You get off at six — Ich gehe um…"),
            b("de-sv-clock-q4", "Perfekt. Um wie viel Uhr treffen wir uns dann?", "Perfect. What time shall we meet then?",
              ["um+acht"], "Um acht Uhr",
              nudge: "Pick eight — Um + hour.")
        ]
    )

    // MARK: - Italian

    private static let italianPrices = t(
        "it-sv-prices", "Prices at the stall", "💶",
        situation: "Learn how Italian prices are built. Cards show the pattern; the scene uses different amounts",
        lines: "Quanto costa? Trentadue euro? È molto caro. Ha qualcosa di più economico?",
        scene: "scene_stall",
        phrases: [
            p("it-sv-price-ask", "How much is it?", "Quanto costa?", ["quanto", "costa"],
              tip: "One thing: costa. Several: costano.",
              cue: "Questa giacca è di pelle.", cueEnglish: "This jacket is leather.",
              gloss: "Quanto = how much · costa = costs"),
            p("it-sv-price-pattern", "Thirty-two euros? (pattern)", "Trentadue euro?", ["trentadue", "euro"],
              tip: "Tens glue to ones: trenta+due. Same for quarantacinque, sessantotto…",
              cue: "Costa trentadue euro.", cueEnglish: "It costs thirty-two euros.",
              gloss: "trenta = 30 · due = 2 · euro = euros"),
            p("it-sv-price-cento", "A hundred euros? (pattern)", "Cento euro?", ["cento", "euro"],
              tip: "Cento = 100. Then centoventi, centocinquanta…",
              cue: "Sono cento euro.", cueEnglish: "That's a hundred euros.",
              gloss: "Cento = 100 · euro = euros"),
            p("it-sv-price-caro", "It's very expensive", "È molto caro", ["molto", "caro"],
              tip: "Caro / cara matches the thing. Opposite: economico / a buon prezzo.",
              cue: "Costa trecento euro.", cueEnglish: "It costs three hundred euros.",
              gloss: "È = it is · molto = very · caro = expensive"),
            p("it-sv-price-cheaper", "Do you have anything cheaper?", "Ha qualcosa di più economico?", ["economico", "qualcosa"],
              tip: "Ha…? is polite with shop staff.",
              cue: "È di ottima qualità.", cueEnglish: "It's excellent quality.",
              gloss: "Ha = do you have · qualcosa = something · più economico = cheaper")
        ],
        beats: [
            b("it-sv-price-q1", "Guarda, questa giacca è di pelle.", "Look, this jacket is leather.",
              ["quanto+costa"], "Quanto costa?", nudge: "Ask the price."),
            b("it-sv-price-q2", "Costa quarantacinque euro.", "It costs forty-five euros.",
              ["quarantacinque"], "Quarantacinque euro?",
              nudge: "Same glued pattern — say this price back.", confirms: true),
            b("it-sv-price-q3", "Quella di lana costa centocinquanta euro.", "The wool one is a hundred fifty euros.",
              ["centocinquanta"], "Centocinquanta euro?",
              nudge: "Cento + the rest — say it back.", confirms: true),
            b("it-sv-price-q4", "E il cappotto costa trecento euro.", "And the coat costs three hundred euros.",
              ["trecento", "caro"], "Trecento euro?, or È molto caro", confirms: true),
            b("it-sv-price-q5", "È di ottima qualità.", "It's excellent quality.",
              ["economico"], "Ha qualcosa di più economico?",
              nudge: "Ask for something cheaper.")
        ]
    )

    private static let italianClock = t(
        "it-sv-clock", "Telling the time", "🕐",
        situation: "Learn the clock patterns, then use them when someone asks what time it is",
        lines: "Che ora è? Sono le cinque e mezza. A che ora esci? Esco alle sei.",
        scene: "scene_plaza",
        phrases: [
            p("it-sv-clock-ask", "What time is it?", "Che ora è?", ["che", "ora"],
              tip: "Also: Che ore sono?",
              gloss: "Che = what · ora = hour · è = is"),
            p("it-sv-clock-hour", "It's two o'clock (pattern)", "Sono le due", ["sono", "due"],
              tip: "Sono le + hour for 2–12. One o'clock: È l'una.",
              cue: "Che ora è?", cueEnglish: "What time is it?",
              gloss: "Sono = they are · le = the · due = 2"),
            p("it-sv-clock-mezza", "It's half past three (pattern)", "Sono le tre e mezza", ["tre", "mezza"],
              tip: "E mezza = half past — any hour. Don't lock onto three.",
              cue: "Che ora è?", cueEnglish: "What time is it?",
              gloss: "Sono le = it is · tre = 3 · e = and · mezza = half"),
            p("it-sv-clock-at", "At seven (pattern)", "Alle sette", ["alle", "sette"],
              tip: "Alle + hour answers A che ora…? One o'clock: all'una.",
              cue: "A che ora ci vediamo?", cueEnglish: "What time shall we meet?",
              gloss: "Alle = at the · sette = 7"),
            p("it-sv-clock-leave", "I get off at five (pattern)", "Esco alle cinque", ["esco", "cinque"],
              tip: "Esco alle… = I leave / get off at… Swap the hour.",
              cue: "A che ora esci dal lavoro?", cueEnglish: "What time do you get off work?",
              gloss: "Esco = I leave · alle = at · cinque = 5")
        ],
        beats: [
            b("it-sv-clock-q1", "Oh, stiamo facendo tardi.", "Oh, we're running late.",
              ["che+ora"], "Che ora è?", nudge: "Ask what time it is."),
            b("it-sv-clock-q2", "Che ora è?", "What time is it?",
              ["cinque+mezza", "mezza"], "Sono le cinque e mezza",
              nudge: "Same e mezza pattern — half past five."),
            b("it-sv-clock-q3", "A che ora esci dal lavoro?", "What time do you get off work?",
              ["esco+sei", "alle+sei"], "Esco alle sei",
              nudge: "You get off at six — Esco alle…"),
            b("it-sv-clock-q4", "Perfetto. A che ora ci vediamo allora?", "Perfect. What time shall we meet then?",
              ["alle+otto"], "Alle otto",
              nudge: "Pick eight — Alle + hour.")
        ]
    )

    // MARK: - Tagalog

    private static let tagalogPrices = t(
        "fil-sv-prices", "Prices at the stall", "💶",
        situation: "Learn how Tagalog prices are built. Cards show the pattern; the scene uses different amounts",
        lines: "Magkano ito? Trenta'y dos pesos? Ang mahal. May mas mura ba?",
        scene: "scene_stall",
        phrases: [
            p("fil-sv-price-ask", "How much is this?", "Magkano ito?", ["magkano"],
              tip: "Magkano = how much. Ito = this.",
              cue: "Maganda ang jacket na ito.", cueEnglish: "This jacket is nice.",
              gloss: "Magkano = how much · ito = this"),
            p("fil-sv-price-pattern", "Thirty-two pesos? (pattern)", "Trenta'y dos pesos?", ["trentay", "dos", "pesos"],
              tip: "Spanish-style market numbers are common: trenta'y dos, kuwarenta'y singko. Same shape — swap the digits.",
              cue: "Trenta'y dos pesos ito.", cueEnglish: "This is thirty-two pesos.",
              gloss: "Trenta = 30 · 'y = and · dos = 2 · pesos = pesos"),
            p("fil-sv-price-hundred", "A hundred pesos? (pattern)", "Isang daang pesos?", ["daan", "pesos"],
              tip: "Isang daan = 100. Then isang daan at limampu…",
              cue: "Isang daang pesos.", cueEnglish: "A hundred pesos.",
              gloss: "Isang = one · daan = hundred · pesos = pesos"),
            p("fil-sv-price-mahal", "That's expensive", "Ang mahal naman", ["mahal"],
              tip: "Mahal = expensive. Opposite: mura = cheap.",
              cue: "Tatlong daang pesos.", cueEnglish: "Three hundred pesos.",
              gloss: "Ang = how · mahal = expensive · naman = (emphasis)"),
            p("fil-sv-price-cheaper", "Is there something cheaper?", "May mas mura ba?", ["mura"],
              tip: "May… ba? = is there…?",
              cue: "Maganda ang quality.", cueEnglish: "The quality is good.",
              gloss: "May = there is · mas mura = cheaper · ba = ?")
        ],
        beats: [
            b("fil-sv-price-q1", "Maganda ang jacket na ito.", "This jacket is nice.",
              ["magkano"], "Magkano ito?", nudge: "Ask the price."),
            b("fil-sv-price-q2", "Kuwarenta'y singko pesos.", "Forty-five pesos.",
              ["kuwarenta", "singko", "pesos"], "Kuwarenta'y singko pesos?",
              nudge: "Same trenta'y dos pattern — say this price back.", confirms: true),
            b("fil-sv-price-q3", "Isang daan at limampung pesos.", "A hundred fifty pesos.",
              ["daan+limampu"], "Isang daan at limampu?",
              nudge: "Isang daan + the rest — say it back.", confirms: true),
            b("fil-sv-price-q4", "At ang coat, tatlong daang pesos.", "And the coat is three hundred pesos.",
              ["tatlong", "mahal"], "Tatlong daan?, or Ang mahal naman", confirms: true),
            b("fil-sv-price-q5", "Maganda ang quality.", "The quality is good.",
              ["mura"], "May mas mura ba?",
              nudge: "Ask for something cheaper.")
        ]
    )

    private static let tagalogClock = t(
        "fil-sv-clock", "Telling the time", "🕐",
        situation: "Learn the clock patterns, then use them when someone asks what time it is",
        lines: "Anong oras na? Alas singko y medya. Anong oras ka aalis? Aalis ako alas sais.",
        scene: "scene_plaza",
        phrases: [
            p("fil-sv-clock-ask", "What time is it?", "Anong oras na?", ["oras"],
              tip: "Anong oras…? = what time…?",
              gloss: "Anong = what · oras = hour/time · na = already"),
            p("fil-sv-clock-hour", "It's two o'clock (pattern)", "Alas dos na", ["alas", "dos"],
              tip: "Alas + Spanish hour number. Swap: alas tres, alas otso…",
              cue: "Anong oras na?", cueEnglish: "What time is it?",
              gloss: "Alas = o'clock · dos = 2 · na = already"),
            p("fil-sv-clock-medya", "It's half past five (pattern)", "Alas singko y medya", ["singko", "medya"],
              tip: "Y medya = half past. Same for any hour: alas kuwatro y medya…",
              cue: "Anong oras na?", cueEnglish: "What time is it?",
              gloss: "Alas = o'clock · singko = 5 · y medya = and a half"),
            p("fil-sv-clock-at", "At seven (pattern)", "Alas siyete", ["siyete"],
              tip: "Answers Anong oras…?",
              cue: "Anong oras tayo magkikita?", cueEnglish: "What time shall we meet?",
              gloss: "Alas = at · siyete = 7"),
            p("fil-sv-clock-leave", "I leave at five (pattern)", "Aalis ako alas singko", ["aalis", "singko"],
              tip: "Aalis ako alas… — swap the hour.",
              cue: "Anong oras ka aalis sa work?", cueEnglish: "What time do you leave work?",
              gloss: "Aalis = will leave · ako = I · alas singko = at 5")
        ],
        beats: [
            b("fil-sv-clock-q1", "Uy, late na tayo.", "Hey, we're late.",
              ["anong+oras"], "Anong oras na?", nudge: "Ask what time it is."),
            b("fil-sv-clock-q2", "Anong oras na?", "What time is it?",
              ["singko+medya", "medya"], "Alas singko y medya",
              nudge: "Same y medya pattern — half past five."),
            b("fil-sv-clock-q3", "Anong oras ka aalis sa work?", "What time do you leave work?",
              ["aalis+sais", "alas+sais"], "Aalis ako alas sais",
              nudge: "You leave at six — Aalis ako alas…"),
            b("fil-sv-clock-q4", "Sige. Anong oras tayo magkikita?", "Okay. What time shall we meet?",
              ["alas+otso"], "Alas otso",
              nudge: "Pick eight — Alas + hour.")
        ]
    )

    // MARK: - Korean

    private static let koreanPrices = t(
        "ko-sv-prices", "Prices at the stall", "💶",
        situation: "Learn how Korean prices are built. Cards show the pattern; the scene uses different amounts",
        lines: "얼마예요? 삼만 이천 원요? 너무 비싸요. 더 싼 거 있어요?",
        scene: "scene_stall",
        phrases: [
            p("ko-sv-price-ask", "How much is it?", "얼마예요?", ["얼마"],
              tip: "얼마예요? = how much is it?",
              cue: "이 자켓 가죽이에요.", cueEnglish: "This jacket is leather.",
              gloss: "얼마 = how much · 예요 = is (polite)"),
            p("ko-sv-price-pattern", "Thirty-two thousand won? (pattern)", "삼만 이천 원요?", ["삼만", "이천", "원"],
              tip: "Sino-Korean for money: 만 = 10,000, 천 = 1,000. 삼만 이천 = 32,000. Swap digits the same way.",
              cue: "삼만 이천 원이에요.", cueEnglish: "It's thirty-two thousand won.",
              gloss: "삼 = 3 · 만 = 10,000 · 이 = 2 · 천 = 1,000 · 원 = won"),
            p("ko-sv-price-man", "A hundred thousand won? (pattern)", "십만 원요?", ["십만", "원"],
              tip: "십만 = 100,000. Then 십오만 = 150,000…",
              cue: "십만 원이에요.", cueEnglish: "It's a hundred thousand won.",
              gloss: "십 = 10 · 만 = 10,000 · 원 = won"),
            p("ko-sv-price-expensive", "That's expensive", "너무 비싸요", ["비싸요"],
              tip: "비싸요 = expensive. Opposite: 싸요 = cheap.",
              cue: "삼십만 원이에요.", cueEnglish: "It's three hundred thousand won.",
              gloss: "너무 = too · 비싸요 = expensive"),
            p("ko-sv-price-cheaper", "Do you have anything cheaper?", "더 싼 거 있어요?", ["싼", "있어요"],
              tip: "더 싼 거 = something cheaper.",
              cue: "품질이 좋아요.", cueEnglish: "The quality is good.",
              gloss: "더 = more · 싼 = cheap · 거 = thing · 있어요 = is there")
        ],
        beats: [
            b("ko-sv-price-q1", "이 자켓 가죽이에요.", "This jacket is leather.",
              ["얼마"], "얼마예요?", nudge: "Ask the price."),
            b("ko-sv-price-q2", "사만 오천 원이에요.", "It's forty-five thousand won.",
              ["사만", "오천"], "사만 오천 원요?",
              nudge: "Same 만/천 pattern — say this price back.", confirms: true),
            b("ko-sv-price-q3", "그 울 자켓은 십오만 원이에요.", "That wool jacket is a hundred fifty thousand won.",
              ["십오만"], "십오만 원요?",
              nudge: "십만 + 오만 shape — say it back.", confirms: true),
            b("ko-sv-price-q4", "코트는 삼십만 원이에요.", "The coat is three hundred thousand won.",
              ["삼십만", "비싸"], "삼십만 원요?, or 너무 비싸요", confirms: true),
            b("ko-sv-price-q5", "품질이 좋아요.", "The quality is good.",
              ["싼"], "더 싼 거 있어요?",
              nudge: "Ask for something cheaper.")
        ]
    )

    private static let koreanClock = t(
        "ko-sv-clock", "Telling the time", "🕐",
        situation: "Learn the clock patterns — native numbers for hours, Sino for minutes",
        lines: "지금 몇 시예요? 다섯 시 반이에요. 몇 시에 끝나세요? 여섯 시에 끝나요.",
        scene: "scene_plaza",
        phrases: [
            p("ko-sv-clock-ask", "What time is it?", "지금 몇 시예요?", ["몇", "시"],
              tip: "몇 시예요? = what hour is it?",
              gloss: "지금 = now · 몇 = which/how many · 시 = hour · 예요 = is"),
            p("ko-sv-clock-hour", "It's two o'clock (pattern)", "두 시예요", ["두", "시"],
              tip: "Native Korean for the hour: 한/두/세/네/다섯… + 시. Swap the hour.",
              cue: "지금 몇 시예요?", cueEnglish: "What time is it?",
              gloss: "두 = 2 (native) · 시 = hour · 예요 = is"),
            p("ko-sv-clock-half", "It's half past three (pattern)", "세 시 반이에요", ["세", "반"],
              tip: "시 반 = half past. Any hour: 다섯 시 반…",
              cue: "지금 몇 시예요?", cueEnglish: "What time is it?",
              gloss: "세 = 3 · 시 = hour · 반 = half"),
            p("ko-sv-clock-at", "At seven (pattern)", "일곱 시에", ["일곱"],
              tip: "…시에 answers 몇 시에…?",
              cue: "몇 시에 만나요?", cueEnglish: "What time shall we meet?",
              gloss: "일곱 = 7 · 시에 = at (hour)"),
            p("ko-sv-clock-leave", "I finish at five (pattern)", "다섯 시에 끝나요", ["다섯", "끝나요"],
              tip: "…시에 끝나요 — swap the hour.",
              cue: "몇 시에 일 끝나요?", cueEnglish: "What time do you finish work?",
              gloss: "다섯 = 5 · 시에 = at · 끝나요 = finish")
        ],
        beats: [
            b("ko-sv-clock-q1", "늦겠어요.", "We're going to be late.",
              ["몇+시"], "지금 몇 시예요?", nudge: "Ask what time it is."),
            b("ko-sv-clock-q2", "지금 몇 시예요?", "What time is it?",
              ["다섯+반", "시+반"], "다섯 시 반이에요",
              nudge: "Same 시 반 pattern — half past five."),
            b("ko-sv-clock-q3", "몇 시에 일 끝나요?", "What time do you finish work?",
              ["여섯", "끝나요"], "여섯 시에 끝나요",
              nudge: "You finish at six — …시에 끝나요."),
            b("ko-sv-clock-q4", "좋아요. 몇 시에 만나요?", "Good. What time shall we meet?",
              ["여덟"], "여덟 시에",
              nudge: "Pick eight — …시에.")
        ]
    )

    // MARK: - Hindi

    private static let hindiPrices = t(
        "hi-sv-prices", "Prices at the stall", "💶",
        situation: "Learn how Hindi prices are built. Cards show the pattern; the scene uses different amounts",
        lines: "यह कितने का है? बत्तीस रुपये? बहुत महँगा है। कुछ सस्ता है?",
        scene: "scene_stall",
        phrases: [
            p("hi-sv-price-ask", "How much is this?", "यह कितने का है?", ["कितने"],
              tip: "कितने का / की = how much (for).",
              cue: "यह जैकेट चमड़े की है।", cueEnglish: "This jacket is leather.",
              gloss: "यह = this · कितने = how much · का = of · है = is"),
            p("hi-sv-price-pattern", "Thirty-two rupees? (pattern)", "बत्तीस रुपये?", ["बत्तीस", "रुपये"],
              tip: "Number + रुपये. Swap the number: पैंतालीस रुपये — same shape.",
              cue: "यह बत्तीस रुपये का है।", cueEnglish: "This is thirty-two rupees.",
              gloss: "बत्तीस = 32 · रुपये = rupees"),
            p("hi-sv-price-hundred", "A hundred rupees? (pattern)", "सौ रुपये?", ["सौ", "रुपये"],
              tip: "सौ = 100. Then एक सौ बीस, एक सौ पचास…",
              cue: "सौ रुपये।", cueEnglish: "A hundred rupees.",
              gloss: "सौ = 100 · रुपये = rupees"),
            p("hi-sv-price-expensive", "That's very expensive", "बहुत महँगा है", ["महँगा"],
              tip: "महँगा / महँगी matches the thing. Opposite: सस्ता / सस्ती.",
              cue: "तीन सौ रुपये।", cueEnglish: "Three hundred rupees.",
              gloss: "बहुत = very · महँगा = expensive · है = is"),
            p("hi-sv-price-cheaper", "Is there something cheaper?", "कुछ सस्ता है?", ["सस्ता"],
              tip: "कुछ सस्ता = something cheap.",
              cue: "क्वालिटी अच्छी है।", cueEnglish: "The quality is good.",
              gloss: "कुछ = something · सस्ता = cheap · है = is")
        ],
        beats: [
            b("hi-sv-price-q1", "यह जैकेट चमड़े की है।", "This jacket is leather.",
              ["कितने"], "यह कितने का है?", nudge: "Ask the price."),
            b("hi-sv-price-q2", "यह पैंतालीस रुपये का है।", "This is forty-five rupees.",
              ["पैंतालीस", "रुपये"], "पैंतालीस रुपये?",
              nudge: "Same number + रुपये — say this price back.", confirms: true),
            b("hi-sv-price-q3", "वाली ऊन की एक सौ पचास रुपये की है।", "The wool one is a hundred fifty rupees.",
              ["सौ+पचास"], "एक सौ पचास?",
              nudge: "सौ + the rest — say it back.", confirms: true),
            b("hi-sv-price-q4", "और कोट तीन सौ रुपये का है।", "And the coat is three hundred rupees.",
              ["तीन+सौ", "महँगा", "महंगा"], "तीन सौ?, or बहुत महँगा है", confirms: true),
            b("hi-sv-price-q5", "क्वालिटी अच्छी है।", "The quality is good.",
              ["सस्ता"], "कुछ सस्ता है?",
              nudge: "Ask for something cheaper.")
        ]
    )

    private static let hindiClock = t(
        "hi-sv-clock", "Telling the time", "🕐",
        situation: "Learn the clock patterns, then use them when someone asks what time it is",
        lines: "क्या समय हुआ? साढ़े पाँच बजे। आप कब निकलते हैं? मैं छह बजे निकलता हूँ।",
        scene: "scene_plaza",
        phrases: [
            p("hi-sv-clock-ask", "What time is it?", "क्या समय हुआ?", ["समय"],
              tip: "Also: कितने बजे हैं?",
              gloss: "क्या = what · समय = time · हुआ = happened/is"),
            p("hi-sv-clock-hour", "It's two o'clock (pattern)", "दो बजे हैं", ["दो", "बजे"],
              tip: "Number + बजे. Swap: तीन बजे, आठ बजे…",
              cue: "क्या समय हुआ?", cueEnglish: "What time is it?",
              gloss: "दो = 2 · बजे = o'clock · हैं = are"),
            p("hi-sv-clock-half", "It's half past three (pattern)", "साढ़े तीन बजे", ["साढ़े", "तीन"],
              tip: "साढ़े + hour = half past. Any hour: साढ़े पाँच…",
              cue: "क्या समय हुआ?", cueEnglish: "What time is it?",
              gloss: "साढ़े = half past · तीन = 3 · बजे = o'clock"),
            p("hi-sv-clock-at", "At seven (pattern)", "सात बजे", ["सात"],
              tip: "Answers कब / कितने बजे…?",
              cue: "हम कितने बजे मिलें?", cueEnglish: "What time shall we meet?",
              gloss: "सात = 7 · बजे = o'clock"),
            p("hi-sv-clock-leave", "I leave at five (pattern)", "मैं पाँच बजे निकलता हूँ", ["पाँच", "निकल"],
              tip: "…बजे निकलता/निकलती हूँ — swap the hour. Use निकलती if you prefer feminine.",
              cue: "आप काम से कब निकलते हैं?", cueEnglish: "What time do you leave work?",
              gloss: "मैं = I · पाँच = 5 · बजे = at · निकलता हूँ = leave")
        ],
        beats: [
            b("hi-sv-clock-q1", "अरे, देर हो रही है।", "Oh, we're getting late.",
              ["समय", "कितने+बजे"], "क्या समय हुआ?", nudge: "Ask what time it is."),
            b("hi-sv-clock-q2", "क्या समय हुआ?", "What time is it?",
              ["साढ़े+पाँच", "साढ़े"], "साढ़े पाँच बजे",
              nudge: "Same साढ़े pattern — half past five."),
            b("hi-sv-clock-q3", "आप काम से कब निकलते हैं?", "What time do you leave work?",
              ["छह", "निकल"], "मैं छह बजे निकलता हूँ",
              nudge: "You leave at six — …बजे निकलता/निकलती हूँ."),
            b("hi-sv-clock-q4", "ठीक है। हम कितने बजे मिलें?", "Okay. What time shall we meet?",
              ["आठ"], "आठ बजे",
              nudge: "Pick eight — …बजे.")
        ]
    )

    // MARK: - Mandarin

    private static let mandarinPrices = t(
        "zh-sv-prices", "Prices at the stall", "💶",
        situation: "Learn how Mandarin prices are built. Cards show the pattern; the scene uses different amounts",
        lines: "多少钱？三十二块？太贵了。有便宜一点的吗？",
        scene: "scene_stall",
        phrases: [
            p("zh-sv-price-ask", "How much is it?", "多少钱？", ["多少", "钱"],
              tip: "多少钱？ = how much money?",
              cue: "这件夹克是皮的。", cueEnglish: "This jacket is leather.",
              gloss: "多少 = how much · 钱 = money"),
            p("zh-sv-price-pattern", "Thirty-two yuan? (pattern)", "三十二块？", ["三十", "二", "块"],
              tip: "十 compounds: 三十 + 二. Swap: 四十五块 — same shape. 块 = yuan (spoken).",
              cue: "三十二块。", cueEnglish: "Thirty-two yuan.",
              gloss: "三 = 3 · 十 = 10 · 二 = 2 · 块 = yuan"),
            p("zh-sv-price-hundred", "A hundred yuan? (pattern)", "一百块？", ["一百", "块"],
              tip: "一百 = 100. Then 一百二十, 一百五十…",
              cue: "一百块。", cueEnglish: "A hundred yuan.",
              gloss: "一 = 1 · 百 = 100 · 块 = yuan"),
            p("zh-sv-price-expensive", "That's too expensive", "太贵了", ["贵"],
              tip: "贵 = expensive. Opposite: 便宜 = cheap.",
              cue: "三百块。", cueEnglish: "Three hundred yuan.",
              gloss: "太 = too · 贵 = expensive · 了 = (particle)"),
            p("zh-sv-price-cheaper", "Do you have something cheaper?", "有便宜一点的吗？", ["便宜"],
              tip: "有…吗？ = do you have…?",
              cue: "质量很好。", cueEnglish: "The quality is very good.",
              gloss: "有 = have · 便宜 = cheap · 一点 = a bit · 的 = one · 吗 = ?")
        ],
        beats: [
            b("zh-sv-price-q1", "这件夹克是皮的。", "This jacket is leather.",
              ["多少+钱"], "多少钱？", nudge: "Ask the price."),
            b("zh-sv-price-q2", "四十五块。", "Forty-five yuan.",
              ["四十五"], "四十五块？",
              nudge: "Same 十 pattern — say this price back.", confirms: true),
            b("zh-sv-price-q3", "那件羊毛的一百五十块。", "That wool one is a hundred fifty yuan.",
              ["一百五十"], "一百五十块？",
              nudge: "一百 + the rest — say it back.", confirms: true),
            b("zh-sv-price-q4", "大衣三百块。", "The coat is three hundred yuan.",
              ["三百", "贵"], "三百块？, or 太贵了", confirms: true),
            b("zh-sv-price-q5", "质量很好。", "The quality is very good.",
              ["便宜"], "有便宜一点的吗？",
              nudge: "Ask for something cheaper.")
        ]
    )

    private static let mandarinClock = t(
        "zh-sv-clock", "Telling the time", "🕐",
        situation: "Learn the clock patterns, then use them when someone asks what time it is",
        lines: "几点了？五点半。你几点下班？我六点下班。",
        scene: "scene_plaza",
        phrases: [
            p("zh-sv-clock-ask", "What time is it?", "几点了？", ["几点"],
              tip: "几点…？ = what time…?",
              gloss: "几 = how many · 点 = o'clock · 了 = (particle)"),
            p("zh-sv-clock-hour", "It's two o'clock (pattern)", "两点了", ["两", "点"],
              tip: "Number + 点. Use 两 for 2 o'clock (not 二). Swap: 三点, 八点…",
              cue: "几点了？", cueEnglish: "What time is it?",
              gloss: "两 = 2 · 点 = o'clock · 了 = (particle)"),
            p("zh-sv-clock-half", "It's half past three (pattern)", "三点半", ["三", "半"],
              tip: "点半 = half past. Any hour: 五点半…",
              cue: "几点了？", cueEnglish: "What time is it?",
              gloss: "三 = 3 · 点 = o'clock · 半 = half"),
            p("zh-sv-clock-at", "At seven (pattern)", "七点", ["七"],
              tip: "Answers 几点…?",
              cue: "我们几点见？", cueEnglish: "What time shall we meet?",
              gloss: "七 = 7 · 点 = o'clock"),
            p("zh-sv-clock-leave", "I get off at five (pattern)", "我五点下班", ["五", "下班"],
              tip: "…点下班 — swap the hour.",
              cue: "你几点下班？", cueEnglish: "What time do you get off work?",
              gloss: "我 = I · 五 = 5 · 点 = o'clock · 下班 = get off work")
        ],
        beats: [
            b("zh-sv-clock-q1", "哎呀，要迟到了。", "Oh no, we'll be late.",
              ["几点"], "几点了？", nudge: "Ask what time it is."),
            b("zh-sv-clock-q2", "几点了？", "What time is it?",
              ["五点半", "点半"], "五点半",
              nudge: "Same 点半 pattern — half past five."),
            b("zh-sv-clock-q3", "你几点下班？", "What time do you get off work?",
              ["六", "下班"], "我六点下班",
              nudge: "You get off at six — …点下班."),
            b("zh-sv-clock-q4", "好。我们几点见？", "Okay. What time shall we meet?",
              ["八"], "八点",
              nudge: "Pick eight — …点.")
        ]
    )

    // MARK: - Russian

    private static let russianPrices = t(
        "ru-sv-prices", "Prices at the stall", "💶",
        situation: "Learn how Russian prices are built. Cards show the pattern; the scene uses different amounts",
        lines: "Сколько это стоит? Тридцать два рубля? Это дорого. Есть что-нибудь подешевле?",
        scene: "scene_stall",
        phrases: [
            p("ru-sv-price-ask", "How much is this?", "Сколько это стоит?", ["сколько", "стоит"],
              tip: "Сколько стоит…? = how much does … cost?",
              cue: "Эта куртка кожаная.", cueEnglish: "This jacket is leather.",
              gloss: "Сколько = how much · это = this · стоит = costs"),
            p("ru-sv-price-pattern", "Thirty-two rubles? (pattern)", "Тридцать два рубля?", ["тридцать", "два", "рубл"],
              tip: "Tens then ones: тридцать два. Swap: сорок пять — same shape. Ruble endings change with the number.",
              cue: "Тридцать два рубля.", cueEnglish: "Thirty-two rubles.",
              gloss: "Тридцать = 30 · два = 2 · рубля = rubles"),
            p("ru-sv-price-hundred", "A hundred rubles? (pattern)", "Сто рублей?", ["сто", "рубл"],
              tip: "Сто = 100. Then сто двадцать, сто пятьдесят…",
              cue: "Сто рублей.", cueEnglish: "A hundred rubles.",
              gloss: "Сто = 100 · рублей = rubles"),
            p("ru-sv-price-expensive", "That's expensive", "Это дорого", ["дорого"],
              tip: "Дорого = expensive. Opposite: дёшево / недорого.",
              cue: "Триста рублей.", cueEnglish: "Three hundred rubles.",
              gloss: "Это = this · дорого = expensive"),
            p("ru-sv-price-cheaper", "Is there something cheaper?", "Есть что-нибудь подешевле?", ["подешевле"],
              tip: "Есть…? = is there…?",
              cue: "Качество отличное.", cueEnglish: "The quality is excellent.",
              gloss: "Есть = there is · что-нибудь = something · подешевле = cheaper")
        ],
        beats: [
            b("ru-sv-price-q1", "Смотри, эта куртка кожаная.", "Look, this jacket is leather.",
              ["сколько+стоит"], "Сколько это стоит?", nudge: "Ask the price."),
            b("ru-sv-price-q2", "Сорок пять рублей.", "Forty-five rubles.",
              ["сорок+пять"], "Сорок пять рублей?",
              nudge: "Same tens+ones pattern — say this price back.", confirms: true),
            b("ru-sv-price-q3", "Та, шерстяная, сто пятьдесят рублей.", "That wool one is a hundred fifty rubles.",
              ["сто+пятьдесят"], "Сто пятьдесят?",
              nudge: "Сто + the rest — say it back.", confirms: true),
            b("ru-sv-price-q4", "А пальто — триста рублей.", "And the coat is three hundred rubles.",
              ["триста", "дорого"], "Триста?, or Это дорого", confirms: true),
            b("ru-sv-price-q5", "Качество отличное.", "The quality is excellent.",
              ["подешевле"], "Есть что-нибудь подешевле?",
              nudge: "Ask for something cheaper.")
        ]
    )

    private static let russianClock = t(
        "ru-sv-clock", "Telling the time", "🕐",
        situation: "Learn the clock patterns, then use them when someone asks what time it is",
        lines: "Который час? Половина шестого. Во сколько ты заканчиваешь? Я заканчиваю в шесть.",
        scene: "scene_plaza",
        phrases: [
            p("ru-sv-clock-ask", "What time is it?", "Который час?", ["который", "час"],
              tip: "Also: Сколько времени?",
              gloss: "Который = which · час = hour"),
            p("ru-sv-clock-hour", "It's two o'clock (pattern)", "Два часа", ["два", "часа"],
              tip: "Number + час/часа/часов. Swap: три часа, восемь часов…",
              cue: "Который час?", cueEnglish: "What time is it?",
              gloss: "Два = 2 · часа = hours"),
            p("ru-sv-clock-half", "It's half past five (pattern)", "Половина шестого", ["половина", "шестого"],
              tip: "Половина + genitive next hour = half toward that hour (5:30). Same idea as German halb.",
              cue: "Который час?", cueEnglish: "What time is it?",
              gloss: "Половина = half · шестого = of the sixth"),
            p("ru-sv-clock-at", "At seven (pattern)", "В семь", ["семь"],
              tip: "В + hour answers Во сколько…?",
              cue: "Во сколько встретимся?", cueEnglish: "What time shall we meet?",
              gloss: "В = at · семь = 7"),
            p("ru-sv-clock-leave", "I finish at five (pattern)", "Я заканчиваю в пять", ["заканчиваю", "пять"],
              tip: "…в + hour — swap the number.",
              cue: "Во сколько ты заканчиваешь работу?", cueEnglish: "What time do you finish work?",
              gloss: "Я = I · заканчиваю = finish · в = at · пять = 5")
        ],
        beats: [
            b("ru-sv-clock-q1", "Ой, мы опаздываем.", "Oh, we're late.",
              ["который+час", "сколько+времени"], "Который час?", nudge: "Ask what time it is."),
            b("ru-sv-clock-q2", "Который час?", "What time is it?",
              ["половина+пятого", "половина"], "Половина пятого",
              nudge: "Same половина pattern — half toward five = 4:30."),
            b("ru-sv-clock-q3", "Во сколько ты заканчиваешь работу?", "What time do you finish work?",
              ["в+шесть", "заканчиваю"], "Я заканчиваю в шесть",
              nudge: "You finish at six — …в шесть."),
            b("ru-sv-clock-q4", "Отлично. Во сколько встретимся?", "Great. What time shall we meet?",
              ["в+восемь"], "В восемь",
              nudge: "Pick eight — В + hour.")
        ]
    )
}
