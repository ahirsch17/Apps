import Foundation

/// How a line sounds, in Latin letters, for languages with their own script.
/// Written the way people text it ("masisseoyo", "mera naam"), not letter by letter.
enum Reading {
    private static var cache: [String: String] = [:]

    static func of(_ line: String, language: Language) -> String? {
        guard hasOwnScript(language), line.unicodeScalars.contains(where: { $0.properties.isAlphabetic && $0.value > 0x36F }) else { return nil }
        let key = language.rawValue + line
        if let hit = cache[key] { return hit }
        let out: String
        switch language {
        case .korean: out = words(line, korean)
        case .hindi: out = words(line, hindi)
        case .russian: out = words(line, russian)
        case .mandarin: out = mandarin(line)
        default: return nil
        }
        cache[key] = out
        return out
    }

    static func hasOwnScript(_ language: Language) -> Bool {
        [.korean, .hindi, .russian, .mandarin].contains(language)
    }

    /// Runs `sound` over each word and keeps everything between them.
    private static func words(_ line: String, _ sound: (String) -> String) -> String {
        var out = "", word = ""
        func flush() { if !word.isEmpty { out += sound(word); word = "" } }
        for ch in line {
            if ch.unicodeScalars.contains(where: { $0.properties.isAlphabetic }) { word.append(ch) } else {
                flush()
                out += ch == "।" ? "." : String(ch)
            }
        }
        flush()
        return out
    }

    // MARK: Korean

    private static let onsets = ["g", "kk", "n", "d", "tt", "r", "m", "b", "pp", "s", "ss", "", "j", "jj", "ch", "k", "t", "p", "h"]
    private static let vowels = ["a", "ae", "ya", "yae", "eo", "e", "yeo", "ye", "o", "wa", "wae", "oe", "yo", "u", "wo", "we", "wi", "yu", "eu", "ui", "i"]
    /// Final consonants: how each sounds closed, what stays and what moves on when a vowel follows.
    private static let codas: [(closed: String, stays: String, moves: String)] = [
        ("", "", ""), ("k", "", "g"), ("k", "", "kk"), ("k", "k", "s"), ("n", "", "n"), ("n", "n", "j"), ("n", "", "n"),
        ("t", "", "d"), ("l", "", "r"), ("k", "l", "g"), ("m", "l", "m"), ("l", "l", "b"), ("l", "l", "s"), ("l", "l", "t"),
        ("p", "l", "p"), ("l", "", "r"), ("m", "", "m"), ("p", "", "b"), ("p", "p", "s"), ("t", "", "s"), ("t", "", "ss"),
        ("ng", "ng", ""), ("t", "", "j"), ("t", "", "ch"), ("k", "", "k"), ("t", "", "t"), ("p", "", "p"), ("", "", "")
    ]

    private static func korean(_ word: String) -> String {
        var parts: [(l: Int, v: Int, t: Int)] = []
        for scalar in word.precomposedStringWithCanonicalMapping.unicodeScalars {
            guard (0xAC00...0xD7A3).contains(scalar.value) else { return word }
            let n = Int(scalar.value) - 0xAC00
            parts.append((n / 588, n % 588 / 28, n % 28))
        }
        var out = ""
        var carried: String?
        for (i, part) in parts.enumerated() {
            out += (carried ?? onsets[part.l]) + vowels[part.v]
            carried = nil
            guard part.t > 0 else { continue }
            var coda = codas[part.t].closed
            guard i + 1 < parts.count else { out += part.t == 27 ? "t" : coda; continue }
            let next = parts[i + 1]
            let breathy = [6, 15, 27].contains(part.t)
            switch next.l {
            case 11: // a vowel: the final sound slides over
                coda = codas[part.t].stays
                carried = codas[part.t].moves
                if next.v == 20, part.t == 7 { carried = "j" }
                if next.v == 20, part.t == 25 { carried = "ch" }
            case 2, 6: // before n and m, stops turn nasal
                coda = ["k": "ng", "t": "n", "p": "m"][coda] ?? coda
                if part.t == 27 { coda = "n" }
                if coda == "l", next.l == 2 { carried = "l" }
            case 5: // r
                if coda == "l" || coda == "n" { coda = "l"; carried = "l" } else if !coda.isEmpty {
                    coda = ["k": "ng", "t": "n", "p": "m"][coda] ?? coda
                    carried = "n"
                }
            case 18: // h melts into the stop before it
                if let strong = ["k": "k", "p": "p"][coda] { coda = ""; carried = strong }
                else if coda == "t" { coda = ""; carried = [22, 23].contains(part.t) ? "ch" : "t" }
            default:
                if breathy {
                    if let strong = [0: "k", 3: "t", 12: "ch"][next.l] { carried = strong }
                    if next.l == 9 { carried = "ss" }
                }
            }
            out += coda
        }
        return out
    }

    // MARK: Hindi

    private static let hindiConsonants: [Character: String] = [
        "क": "k", "ख": "kh", "ग": "g", "घ": "gh", "ङ": "n", "च": "ch", "छ": "chh", "ज": "j", "झ": "jh", "ञ": "n",
        "ट": "t", "ठ": "th", "ड": "d", "ढ": "dh", "ण": "n", "त": "t", "थ": "th", "द": "d", "ध": "dh", "न": "n",
        "प": "p", "फ": "ph", "ब": "b", "भ": "bh", "म": "m", "य": "y", "र": "r", "ल": "l", "व": "v",
        "श": "sh", "ष": "sh", "स": "s", "ह": "h"
    ]
    private static let hindiDotted: [Character: String] = ["क": "k", "ख": "kh", "ग": "g", "ज": "z", "ड": "r", "ढ": "rh", "फ": "f"]
    private static let hindiVowels: [Character: String] = [
        "अ": "a", "आ": "aa", "इ": "i", "ई": "ee", "उ": "u", "ऊ": "oo", "ऋ": "ri", "ए": "e", "ऐ": "ai", "ओ": "o", "औ": "au", "ऑ": "o",
        "ा": "aa", "ि": "i", "ी": "ee", "ु": "u", "ू": "oo", "ृ": "ri", "े": "e", "ै": "ai", "ो": "o", "ौ": "au", "ॉ": "o"
    ]
    private static let hindiSpecial = [
        "में": "mein", "मैं": "main", "नहीं": "nahin", "यह": "yeh", "वह": "woh", "ये": "ye", "वे": "ve", "हूँ": "hoon", "हूं": "hoon",
        "क्या": "kya", "न": "na", "व": "va", "बहन": "behen", "पहले": "pehle", "पहली": "pehli", "हम": "hum", "वो": "vo", "चीयर्स": "cheers", "हाय": "hi", "कहकर": "kehkar", "कहना": "kehna", "रहना": "rehna"
    ]

    private static func hindi(_ word: String) -> String {
        if let known = hindiSpecial[word] { return known }
        struct Beat { var onset: String; var count: Int; var vowel: String?; var nasal = false; var dropped = false }
        var beats: [Beat] = []
        var open = false // the last consonant was joined to the next one
        let chars = word.precomposedStringWithCanonicalMapping.unicodeScalars.map(Character.init)
        var i = 0
        while i < chars.count {
            let ch = chars[i]
            if var sound = hindiConsonants[ch] {
                if i + 1 < chars.count, chars[i + 1] == "\u{093C}" { sound = hindiDotted[ch] ?? sound; i += 1 }
                if open, !beats.isEmpty { beats[beats.count - 1].onset += sound; beats[beats.count - 1].count += 1 }
                else { beats.append(Beat(onset: sound, count: 1, vowel: nil)) }
                open = false
            } else if var vowel = hindiVowels[ch] {
                // "liye", "gaye": a y slips in between the two vowels.
                if ch == "ए", !beats.isEmpty { vowel = "ye" }
                let sign = ("\u{093E}"..."\u{094C}").contains(ch)
                if sign, !beats.isEmpty { beats[beats.count - 1].vowel = vowel } else { beats.append(Beat(onset: "", count: 0, vowel: vowel)) }
            } else if ch == "\u{094D}" {
                open = true
            } else if ch == "\u{0902}" || ch == "\u{0901}" {
                if !beats.isEmpty { beats[beats.count - 1].nasal = true }
            } else if ch.isASCII { return word }
            i += 1
        }
        // The unwritten "a" is silent at the end of a word, and in the middle between two sounded beats.
        if beats.count > 1, let last = beats.last, last.vowel == nil, !last.nasal { beats[beats.count - 1].dropped = true }
        if beats.count > 2 {
            for i in stride(from: beats.count - 2, through: 1, by: -1)
            where beats[i].vowel == nil && !beats[i].nasal && beats[i].count == 1 && beats[i + 1].count == 1 && !beats[i + 1].dropped && !beats[i - 1].nasal {
                beats[i].dropped = true
            }
        }
        var out = ""
        for (i, beat) in beats.enumerated() {
            out += beat.onset
            guard !beat.dropped else { continue }
            var vowel = beat.vowel ?? "a"
            if i == beats.count - 1, !beat.nasal, beats.count > 1 { vowel = ["aa": "a", "ee": "i", "oo": "u"][vowel] ?? vowel }
            if beats.count == 1, !beat.nasal, vowel == "ee" { vowel = "i" }
            out += vowel
            if beat.nasal {
                let next = i + 1 < beats.count ? beats[i + 1].onset : ""
                out += next.hasPrefix("p") || next.hasPrefix("b") || next.hasPrefix("m") ? "m" : "n"
            }
        }
        return out.replacingOccurrences(of: "chchh", with: "cch")
    }

    // MARK: Russian

    private static let cyrillic: [Character: String] = [
        "а": "a", "б": "b", "в": "v", "г": "g", "д": "d", "е": "e", "ё": "yo", "ж": "zh", "з": "z", "и": "i", "й": "y", "к": "k",
        "л": "l", "м": "m", "н": "n", "о": "o", "п": "p", "р": "r", "с": "s", "т": "t", "у": "u", "ф": "f", "х": "kh", "ц": "ts",
        "ч": "ch", "ш": "sh", "щ": "shch", "ъ": "", "ы": "y", "ь": "", "э": "e", "ю": "yu", "я": "ya"
    ]
    private static let russianSpecial = [
        "что": "shto", "чтобы": "shtoby", "конечно": "koneshno", "сегодня": "sevodnya", "здравствуйте": "zdrastvuyte",
        "его": "yevo", "много": "mnogo", "немного": "nemnogo", "дорого": "dorogo", "скучно": "skushno", "пожалуйста": "pozhalusta"
    ]

    private static func russian(_ word: String) -> String {
        let low = word.lowercased()
        var out = ""
        if let known = russianSpecial[low] { out = known } else {
            var body = low, tail = ""
            for (end, sound) in [("ться", "tsa"), ("тся", "tsa"), ("ого", "ovo"), ("его", "evo")] where body.count > end.count && body.hasSuffix(end) {
                body = String(body.dropLast(end.count)); tail = sound
                break
            }
            var before: Character = "а"
            for ch in body {
                guard let sound = cyrillic[ch] else { return word }
                if ch == "е", "аеёиоуыэюяьъ".contains(before) { out += "ye" }
                else if ch == "ё", "жшчщ".contains(before) { out += "o" }
                else { out += sound }
                before = ch
            }
            out += tail
        }
        return word.first?.isUppercase == true ? out.prefix(1).uppercased() + out.dropFirst() : out
    }

    // MARK: Chinese

    private static let pinyinFixes = [
        "zhègè": "zhège", "nàgè": "nàge", "piányí": "piányi", "rènshì": "rènshi", "xièxiè": "xièxie", "bàbà": "bàba", "māmā": "māma",
        "péngyǒu": "péngyou", "nánpéngyǒu": "nánpéngyou", "nǚpéngyǒu": "nǚpéngyou", "xǐhuān": "xǐhuan", "nǎér": "nǎr", "zhèér": "zhèr", "nàér": "nàr",
        "yīdiǎnér": "yìdiǎnr", "diǎnér": "diǎnr", "hàochī": "hǎochī", "hàohē": "hǎohē", "yìsī": "yìsi", "shìqíng": "shìqing", "yīdiǎn": "yìdiǎn", "yīqǐ": "yìqǐ", "gēgē": "gēge", "jiějiě": "jiějie", "dìdì": "dìdi", "mèimèi": "mèimei",
        "nǎinǎi": "nǎinai", "yéyé": "yéye", "nǎlǐ": "nǎli", "duōshǎo": "duōshao", "shénme": "shénme", "míngzì": "míngzi", "háizǐ": "háizi",
        "tàitài": "tàitai", "kèqì": "kèqi", "piàoliàng": "piàoliang", "wǎnshàng": "wǎnshang", "zǎoshàng": "zǎoshang"
    ]
    private static let marks: [Character: String] = ["，": ",", "。": ".", "？": "?", "！": "!", "、": ",", "；": ";", "：": ":"]

    private static func mandarin(_ line: String) -> String {
        let text = line as NSString
        let tokens = CFStringTokenizerCreate(
            nil, text, CFRange(location: 0, length: text.length), kCFStringTokenizerUnitWordBoundary, Locale(identifier: "zh-Hans") as CFLocale
        )
        var out = ""
        while !CFStringTokenizerAdvanceToNextToken(tokens).isEmpty {
            let range = CFStringTokenizerGetCurrentTokenRange(tokens)
            let raw = text.substring(with: NSRange(location: range.location, length: range.length))
            if raw.count == 1, let ch = raw.first, !ch.isLetter {
                out += marks[ch] ?? raw
                continue
            }
            var sound = raw
            if !raw.allSatisfy(\.isASCII),
               let latin = CFStringTokenizerCopyCurrentTokenAttribute(tokens, kCFStringTokenizerAttributeLatinTranscription) as? String {
                sound = ["还": "hái", "一": "yì", "个": "ge"][raw] ?? pinyinFixes[latin] ?? latin
            }
            if let last = out.last, last != " " { out += " " }
            out += sound
        }
        return out.prefix(1).uppercased() + out.dropFirst()
    }
}
