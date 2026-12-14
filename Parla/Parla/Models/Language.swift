import Foundation
import Speech
import SwiftUI

enum PlayerGender: String, CaseIterable, Identifiable, Codable {
    case girl, boy

    var id: String { rawValue }

    var label: String {
        switch self {
        case .girl: return "Girl"
        case .boy: return "Boy"
        }
    }

    var subjectPronoun: String {
        switch self {
        case .girl: return "she"
        case .boy: return "he"
        }
    }

    var objectPronoun: String {
        switch self {
        case .girl: return "her"
        case .boy: return "him"
        }
    }

    var possessive: String {
        switch self {
        case .girl: return "her"
        case .boy: return "his"
        }
    }

    /// Adjective / participle ending when referring to the learner in Romance languages.
    var romanceEnding: String {
        switch self {
        case .girl: return "a"
        case .boy: return "o"
        }
    }

    var relationshipNoun: String {
        switch self {
        case .girl: return "woman"
        case .boy: return "man"
        }
    }
}

/// Who the learner is becoming, illustrated self-insert picked at welcome.
enum PlayerAvatar: String, CaseIterable, Identifiable, Codable {
    case girlWhiteSlim = "girl_white_slim"
    case girlWhiteSoft = "girl_white_soft"
    case girlBlack = "girl_black"
    case girlAsian = "girl_asian"
    case boyWhiteSlim = "boy_white_slim"
    case boyWhiteSoft = "boy_white_soft"
    case boyBlack = "boy_black"
    case boyAsian = "boy_asian"

    var id: String { rawValue }

    var gender: PlayerGender {
        switch self {
        case .girlWhiteSlim, .girlWhiteSoft, .girlBlack, .girlAsian: return .girl
        case .boyWhiteSlim, .boyWhiteSoft, .boyBlack, .boyAsian: return .boy
        }
    }

    var displayName: String {
        switch self {
        case .girlWhiteSlim: return "Lena"
        case .girlWhiteSoft: return "Sol"
        case .girlBlack: return "Nia"
        case .girlAsian: return "Mei"
        case .boyWhiteSlim: return "Leo"
        case .boyWhiteSoft: return "Sam"
        case .boyBlack: return "Jay"
        case .boyAsian: return "Ken"
        }
    }

    var blurb: String {
        switch self {
        case .girlWhiteSlim, .boyWhiteSlim: return "Light restart. Ready to listen."
        case .girlWhiteSoft, .boyWhiteSoft: return "Warm comeback. Ready to talk."
        case .girlBlack, .boyBlack: return "Steady reset. Here for the real talk."
        case .girlAsian, .boyAsian: return "Quiet bold. Hungry for the next place."
        }
    }

    var assetName: String { "player_\(rawValue)" }

    var tint: Color {
        switch self {
        case .girlWhiteSlim, .boyWhiteSlim: return Color(red: 0.35, green: 0.62, blue: 0.68)
        case .girlWhiteSoft, .boyWhiteSoft: return Color(red: 0.92, green: 0.55, blue: 0.48)
        case .girlBlack, .boyBlack: return Color(red: 0.35, green: 0.48, blue: 0.42)
        case .girlAsian, .boyAsian: return Color(red: 0.55, green: 0.42, blue: 0.62)
        }
    }

    static func avatars(for gender: PlayerGender) -> [PlayerAvatar] {
        allCases.filter { $0.gender == gender }
    }

    /// Map legacy River/Sol/Nova picks + unknown values.
    static func migrated(from raw: String?) -> PlayerAvatar {
        guard let raw, !raw.isEmpty else { return .girlWhiteSoft }
        if let exact = PlayerAvatar(rawValue: raw) { return exact }
        switch raw {
        case "river": return .girlWhiteSlim
        case "sol": return .girlWhiteSoft
        case "nova": return .girlAsian
        default: return .girlWhiteSoft
        }
    }

    /// Prompt line so the tutor uses matching pronouns and grammatical gender agreement.
    func storyPrompt(for language: Language = .spanish) -> String {
        let g = gender
        let genderRule: String
        switch language {
        case .spanish:
            genderRule = "In Spanish, match learner gender (e.g. cansad\(g.romanceEnding), list\(g.romanceEnding))."
        case .italian:
            genderRule = "In Italian, match learner gender (e.g. stanc\(g.romanceEnding), pront\(g.romanceEnding))."
        case .portuguese:
            genderRule = "In Portuguese, match learner gender (e.g. cansad\(g.romanceEnding), obrigad\(g.romanceEnding) said by the learner, pront\(g.romanceEnding))."
        case .hindi:
            genderRule = "In Hindi, match learner verb and adjective gender (\(g == .girl ? "feminine -ी endings like आई/थकी" : "masculine -आ endings like आया/थका"))."
        case .russian:
            genderRule = "In Russian, match learner past-tense and adjective gender (\(g == .girl ? "feminine -а endings like устала/приехала" : "masculine endings like устал/приехал"))."
        default:
            genderRule = "Use natural agreement matching a \(g.relationshipNoun) learner."
        }
        return """
        Learner self-insert: \(displayName) (\(g.relationshipNoun)). \
        Refer to them as \(g.subjectPronoun)/\(g.objectPronoun); possessive \(g.possessive). \
        \(genderRule) \
        Story may later include marriage and kids, leave room for that later, and never assume a spouse or children unless the learner brings it up.
        """
    }

    var storyPrompt: String { storyPrompt(for: .spanish) }
}

enum Language: String, CaseIterable, Identifiable, Codable {
    case spanish = "es"
    case german = "de"
    case italian = "it"
    case portuguese = "pt"
    case tagalog = "fil"
    case korean = "ko"
    case hindi = "hi"
    case mandarin = "zh"
    case russian = "ru"

    var id: String { rawValue }

    /// Whether iPhone speech recognition can hear this language. Every lesson is spoken, so without it there's no course.
    var canListen: Bool {
        // Tagalog has no iPhone recognizer, so OpenAI hears it with the learner's key.
        if needsCloudSpeech { return true }
        if SFSpeechRecognizer(locale: Locale(identifier: localeID)) != nil { return true }
        return self == .tagalog && SFSpeechRecognizer(locale: Locale(identifier: "tl-PH")) != nil
    }

    var displayName: String {
        switch self {
        case .spanish: return "Spanish"
        case .german: return "German"
        case .italian: return "Italian"
        case .portuguese: return "Portuguese"
        case .tagalog: return "Tagalog"
        case .korean: return "Korean"
        case .hindi: return "Hindi"
        case .mandarin: return "Mandarin"
        case .russian: return "Russian"
        }
    }

    var flag: String {
        switch self {
        case .spanish: return "🇪🇸"
        case .german: return "🇩🇪"
        case .italian: return "🇮🇹"
        case .portuguese: return "🇧🇷"
        case .tagalog: return "🇵🇭"
        case .korean: return "🇰🇷"
        case .hindi: return "🇮🇳"
        case .mandarin: return "🇨🇳"
        case .russian: return "🇷🇺"
        }
    }

    var localeID: String {
        switch self {
        case .spanish: return "es-ES"
        case .german: return "de-DE"
        case .italian: return "it-IT"
        case .portuguese: return "pt-BR"
        case .tagalog: return "fil-PH"
        case .korean: return "ko-KR"
        case .hindi: return "hi-IN"
        case .mandarin: return "zh-CN"
        case .russian: return "ru-RU"
        }
    }

    var langLabel: String {
        switch self {
        case .spanish: return "Spanish (español)"
        case .german: return "German (Deutsch)"
        case .italian: return "Italian (italiano)"
        case .portuguese: return "Brazilian Portuguese (português)"
        case .tagalog: return "Tagalog (Filipino)"
        case .korean: return "Korean (한국어)"
        case .hindi: return "Hindi (हिन्दी)"
        case .mandarin: return "Mandarin (中文)"
        case .russian: return "Russian (русский)"
        }
    }

    /// True for languages where words are not separated by ASCII spaces.
    var usesNonSpacedScript: Bool {
        self == .mandarin
    }
}

struct TutorCharacter: Identifiable, Hashable {
    let id: String
    let name: String
    let emoji: String
    let language: Language
    let vibe: String
    let colorHex: UInt
    let assetPrefix: String

    var color: Color { Color(hex: colorHex) }

    func assetName(for stage: CharacterStage) -> String {
        "\(assetPrefix)_\(stage.rawValue)"
    }

    static func forLanguage(_ language: Language) -> TutorCharacter {
        all.first { $0.language == language } ?? all[0]
    }

    static let all: [TutorCharacter] = [
        .init(
            id: "sofia",
            name: "Sofía",
            emoji: "👩",
            language: .spanish,
            vibe: "Warm, grounded, the stranger who becomes your ally.",
            colorHex: 0x2E8C94,
            assetPrefix: "char_sofia"
        ),
        .init(
            id: "anna",
            name: "Anna",
            emoji: "👩‍💼",
            language: .german,
            vibe: "Clear, encouraging, a little dry humor.",
            colorHex: 0x2563EB,
            assetPrefix: "char_de"
        ),
        .init(
            id: "giulia",
            name: "Giulia",
            emoji: "👩‍🎨",
            language: .italian,
            vibe: "Expressive, lively, celebrates every try.",
            colorHex: 0xE11D48,
            assetPrefix: "char_it"
        ),
        .init(
            id: "julia",
            name: "Júlia",
            emoji: "👩‍🍳",
            language: .portuguese,
            vibe: "Warm, funny, teases you kindly and cheers every try.",
            colorHex: 0x16A34A,
            assetPrefix: "char_pt"
        ),
        .init(
            id: "maya",
            name: "Maya",
            emoji: "👩‍🚀",
            language: .tagalog,
            vibe: "Friendly, chill, keeps things light.",
            colorHex: 0xEA580C,
            assetPrefix: "char_fil"
        ),
        .init(
            id: "jiyeon",
            name: "Jiyeon",
            emoji: "👩‍💻",
            language: .korean,
            vibe: "Thoughtful, sharp, honest when something sounds off.",
            colorHex: 0x0F766E,
            assetPrefix: "char_ko"
        ),
        .init(
            id: "priya",
            name: "Priya",
            emoji: "👩‍🎨",
            language: .hindi,
            vibe: "Curious, expressive, listens closely to what you mean.",
            colorHex: 0xD97706,
            assetPrefix: "char_hi"
        ),
        .init(
            id: "lin",
            name: "Lin",
            emoji: "👩‍🏫",
            language: .mandarin,
            vibe: "Direct, patient, rewards real effort with real warmth.",
            colorHex: 0xDC2626,
            assetPrefix: "char_zh"
        ),
        .init(
            id: "katya",
            name: "Katya",
            emoji: "👩‍🎤",
            language: .russian,
            vibe: "Candid, perceptive, notices if you stop paying attention.",
            colorHex: 0x4F46E5,
            assetPrefix: "char_ru"
        )
    ]
}

extension Color {
    init(hex: UInt) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}

/// The language the learner already speaks. It never changes the lessons' menus or prompts, only which language
/// the guide uses when it explains something, and it hides that language from the list of languages to learn.
enum NativeLanguage: String, CaseIterable, Identifiable {
    case english = "en", spanish = "es", german = "de", italian = "it", portuguese = "pt"
    case tagalog = "fil", korean = "ko", hindi = "hi", mandarin = "zh", russian = "ru", other

    var id: String { rawValue }

    var name: String {
        switch self {
        case .english: return "English"
        case .spanish: return "Spanish"
        case .german: return "German"
        case .italian: return "Italian"
        case .portuguese: return "Portuguese"
        case .tagalog: return "Tagalog"
        case .korean: return "Korean"
        case .hindi: return "Hindi"
        case .mandarin: return "Mandarin"
        case .russian: return "Russian"
        case .other: return "Another language"
        }
    }

    var flag: String {
        switch self {
        case .english: return "🇬🇧"
        case .other: return "🌐"
        default: return learnable?.flag ?? "🌐"
        }
    }

    /// The matching language you can learn here, if any. English isn't one yet.
    var learnable: Language? {
        switch self {
        case .english, .other: return nil
        case .spanish: return .spanish
        case .german: return .german
        case .italian: return .italian
        case .portuguese: return .portuguese
        case .tagalog: return .tagalog
        case .korean: return .korean
        case .hindi: return .hindi
        case .mandarin: return .mandarin
        case .russian: return .russian
        }
    }

    /// What the guide's explanations are written in. "Another language" stays English.
    var explanationLanguage: String {
        self == .other ? "English" : name
    }

    /// The phone's first language, if we teach it or it's English. Otherwise English, which is what the lessons use.
    static var deviceDefault: NativeLanguage {
        let code = Locale.preferredLanguages.first.flatMap { Locale(identifier: $0).language.languageCode?.identifier } ?? "en"
        switch code {
        case "tl", "fil": return .tagalog
        case "zh": return .mandarin
        default: return NativeLanguage(rawValue: code) ?? .english
        }
    }

    /// Read by the prompts that ask the model to explain something. Kept in step with the setting.
    nonisolated(unsafe) static var current: NativeLanguage = .english
}
