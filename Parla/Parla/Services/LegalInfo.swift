import Foundation

/// Business details and legal pages. Fill in the bracketed fields once before release.
/// Every legal screen in the app and the copies in `docs/` use these.
enum LegalInfo {
    static let appName = "Parla"
    /// Full legal name of the person or company that offers Parla.
    static let operatorName = "[Your legal name or company]"
    static let operatorAddress = "[Mailing address]"
    static let supportEmail = "[support email]"
    static let effectiveDate = "[Effective date]"
    /// Governing law and where disputes are heard, for the Terms.
    static let governingLaw = "[State or country]"
    /// Parla is for this age and up. Anyone younger is stopped at the age question and nothing is saved.
    static let minimumAge = 13
    static let openAIPricing = "https://openai.com/api/pricing"
    static let openAIPolicies = "https://openai.com/policies"

    /// True until the placeholders are replaced. Debug builds show a warning.
    static var isDraft: Bool { operatorName.hasPrefix("[") || supportEmail.hasPrefix("[") }
}

/// One heading with its paragraphs. A paragraph starting with "•" is a bullet.
struct LegalSection: Identifiable {
    let id = UUID()
    let title: String
    let body: [String]
}

enum LegalPage: String, CaseIterable, Identifiable {
    case privacy, terms, refunds, cookies, business

    var id: String { rawValue }

    var title: String {
        switch self {
        case .privacy: return "Privacy policy"
        case .terms: return "Terms of use"
        case .refunds: return "Refunds"
        case .cookies: return "Cookies"
        case .business: return "Business and support"
        }
    }

    var sections: [LegalSection] {
        switch self {
        case .privacy: return LegalText.privacy
        case .terms: return LegalText.terms
        case .refunds: return LegalText.refunds
        case .cookies: return LegalText.cookies
        case .business: return LegalText.business
        }
    }
}

enum LegalText {
    static let privacy: [LegalSection] = [
        LegalSection(title: "The short version", body: [
            "Parla has no accounts and no servers of ours. Your progress, name, age, hometown, look and in-game money stay on your iPhone.",
            "• Your typed and spoken words go to OpenAI only if you turn on \u{201C}Send to OpenAI\u{201D} in Settings. It is off until you turn it on.",
            "• No ads, no analytics or crash-reporting SDKs, no tracking across apps or websites, and we don't sell data.",
            "• Settings > Erase all my data removes everything Parla stores on your iPhone.",
        ]),
        LegalSection(title: "What stays on your iPhone", body: [
            "• Your first name, age and hometown. They fill in lesson lines such as \u{201C}Me llamo…\u{201D}.",
            "• Your language, level, lesson progress, streaks, look, and game progress (money, home, friends).",
            "• Your OpenAI API key, in the iOS Keychain.",
            "• Your choices, such as whether Parla sends to OpenAI and whether replies are spoken.",
        ]),
        LegalSection(title: "What goes to OpenAI, and only when you turn it on", body: [
            "When \u{201C}Send to OpenAI\u{201D} is on, Parla sends the following to OpenAI, using your own API key: the words you type in Chat, Talk and Deep talk; the words you say that iOS turns into text; for Tagalog only, a short recording of your voice, which OpenAI turns into text (see Speech recognition); the lesson lines and recent conversation needed to get a reply; and your answers in practice scenes, so the tutor can judge them.",
            "OpenAI handles this under its own privacy policy and terms (\(LegalInfo.openAIPolicies)). Its API data policies can include short-term retention for abuse monitoring.",
            "Lesson practice works without this. Cards and grading run on your iPhone.",
            "Turning it off stops all sending straight away.",
        ]),
        LegalSection(title: "Speech recognition", body: [
            "iOS turns your voice into text. Depending on the language and your iPhone settings, that happens on your iPhone or on Apple's servers, under Apple's privacy policy. Parla listens only during a speaking session, and iOS shows the microphone indicator while it's on.",
            "Tagalog is the exception. iOS has no Tagalog recognizer, so when you practice Tagalog and have turned on \u{201C}Send to OpenAI\u{201D}, Parla records what you say during that exercise and sends the audio to OpenAI's speech-to-text service, using your own API key, to get the text back. The recording is held in memory only while it is sent and is never saved by Parla. Without your key and your consent, Parla does not record or send anything for Tagalog. OpenAI handles that audio under its own policies.",
        ]),
        LegalSection(title: "Voices", body: [
            "The voices you hear are made on your iPhone. The first time you learn a language, Parla downloads its voice files (about 60 to 130 MB) from GitHub, which sees your IP address like any website does. Nothing about you or your speech is sent with that download.",
        ]),
        LegalSection(title: "Children", body: [
            "Parla is for people aged \(LegalInfo.minimumAge) and up. If you enter an age under \(LegalInfo.minimumAge), Parla stops there and saves nothing.",
            "If you are under 18, please read this with a parent or guardian.",
            "We don't knowingly collect data from children under \(LegalInfo.minimumAge). If we learn we have, we will delete it.",
        ]),
        LegalSection(title: "Your choices and deletion", body: [
            "• Turn off \u{201C}Send to OpenAI\u{201D} in Settings at any time.",
            "• Remove your key in Settings.",
            "• Erase all my data in Settings deletes everything above from this iPhone, including the key in the Keychain.",
            "• Deleting Parla removes its storage from the phone. If your iPhone is backed up, the backup keeps a copy until the backup is deleted.",
            "• We hold no copy of your data, so we can't retrieve or delete it for you. For data at OpenAI, use OpenAI's privacy process.",
            "• To ask us anything about your data, email \(LegalInfo.supportEmail). We reply within 30 days.",
        ]),
        LegalSection(title: "Security", body: [
            "Your key is stored in the iOS Keychain. Requests to OpenAI use encrypted HTTPS. Parla has no servers that store your data.",
        ]),
        LegalSection(title: "Your rights", body: [
            "We don't sell or share personal information, and we don't use it for targeted advertising. Because we don't hold your data, you exercise access, correction and deletion on your iPhone, with the Erase option above. Under laws such as the GDPR, UK GDPR and CCPA, you can also contact us about any request.",
        ]),
        LegalSection(title: "Changes", body: [
            "If we change this policy, we'll update the date and show a notice in the app for important changes.",
        ]),
        LegalSection(title: "Contact", body: [
            "\(LegalInfo.operatorName)\n\(LegalInfo.operatorAddress)\n\(LegalInfo.supportEmail)",
            "Effective \(LegalInfo.effectiveDate).",
        ]),
    ]

    static let terms: [LegalSection] = [
        LegalSection(title: "Agreement", body: [
            "By using Parla you agree to these terms. If you don't agree, please don't use Parla.",
        ]),
        LegalSection(title: "Age", body: [
            "Parla is for people aged \(LegalInfo.minimumAge) and up. If you are under 18, a parent or guardian should agree to these terms with you.",
        ]),
        LegalSection(title: "Price and AI costs", body: [
            "Parla is free and has no in-app purchases.",
            "AI tutor features use your own OpenAI API key. OpenAI bills your OpenAI account for what you use, at its own prices (\(LegalInfo.openAIPricing)). We don't charge for those requests.",
        ]),
        LegalSection(title: "Practice, not guarantees", body: [
            "Parla is a practice tool. Tutor replies and feedback are generated by AI or by simple rules, and they can be wrong. Parla is not a certified course, a test-prep service, or a promise of fluency or any result.",
        ]),
        LegalSection(title: "Your key", body: [
            "Keep your OpenAI key private. You are responsible for any use made with it, and for keeping your OpenAI account in good standing.",
        ]),
        LegalSection(title: "Acceptable use", body: [
            "Don't use Parla to harass anyone, to break the law, or to try to get into its systems or other people's data. Don't copy or resell the app or its content.",
        ]),
        LegalSection(title: "Our content", body: [
            "Parla's app, text, lessons, characters, illustrations and design belong to \(LegalInfo.operatorName). You may use them for your own learning.",
        ]),
        LegalSection(title: "Third-party services", body: [
            "Apple (speech recognition on iOS) and OpenAI (tutor replies, and speech recognition for Tagalog) provide parts of Parla. Their own terms apply to those services.",
        ]),
        LegalSection(title: "Voice credits", body: [
            "Voices: Supertonic 3 by Supertone Inc. The model is licensed under the OpenRAIL-M license (huggingface.co/Supertone/supertonic-3), which forbids using it to impersonate people, deceive, or harm others; those limits apply to you too. Its code is MIT licensed.",
            "Mandarin voice: Piper \u{201C}chaowen\u{201D}, released under CC0.",
            "Speech engine: sherpa-onnx (Apache 2.0) and ONNX Runtime (MIT).",
        ]),
        LegalSection(title: "No warranty", body: [
            "Parla is provided \u{201C}as is\u{201D}. To the extent the law allows, we disclaim warranties of any kind.",
        ]),
        LegalSection(title: "Limit of liability", body: [
            "To the extent the law allows, we are not liable for indirect or consequential losses. Our total liability is limited to the amount you paid us for Parla, which is nothing while Parla is free. Some places don't allow these limits, so they may not apply to you.",
        ]),
        LegalSection(title: "Ending", body: [
            "You can stop using Parla at any time by deleting it. Erase all my data in Settings removes your data from the phone.",
        ]),
        LegalSection(title: "Changes", body: [
            "We may update these terms. We'll change the date and tell you in the app about important changes. Continuing to use Parla after that means you accept them.",
        ]),
        LegalSection(title: "Governing law", body: [
            "These terms are governed by the laws of \(LegalInfo.governingLaw), without regard to conflict-of-law rules.",
        ]),
        LegalSection(title: "Contact", body: [
            "\(LegalInfo.operatorName) · \(LegalInfo.supportEmail)",
            "Effective \(LegalInfo.effectiveDate).",
        ]),
    ]

    static let refunds: [LegalSection] = [
        LegalSection(title: "Parla is free", body: [
            "Parla has no in-app purchases or subscriptions, so there is nothing to refund from us.",
        ]),
        LegalSection(title: "If we ever sell something", body: [
            "We'll update this page before any paid feature starts. App Store purchases are refunded by Apple. Request a refund at reportaproblem.apple.com.",
        ]),
        LegalSection(title: "OpenAI charges", body: [
            "AI tutor features use your own OpenAI account, so OpenAI bills you and handles billing questions and refunds under its own policies (\(LegalInfo.openAIPolicies)).",
        ]),
    ]

    static let cookies: [LegalSection] = [
        LegalSection(title: "The app", body: [
            "Parla doesn't use cookies, web trackers or similar technologies. It stores your progress and choices on your iPhone, as described in the privacy policy.",
        ]),
        LegalSection(title: "Advertising and analytics", body: [
            "Parla shows no ads and has no analytics, so there is no tracking to consent to. For that reason there is no cookie banner in the app.",
        ]),
        LegalSection(title: "Websites", body: [
            "If we publish a website for Parla, it will set only the cookies it needs to work, with no analytics or advertising cookies. If that changes, a consent banner will appear before any non-essential cookie is set.",
        ]),
    ]

    static let business: [LegalSection] = [
        LegalSection(title: "Who runs Parla", body: [
            LegalInfo.operatorName,
            LegalInfo.operatorAddress,
        ]),
        LegalSection(title: "Support", body: [
            "Email \(LegalInfo.supportEmail) for questions, data requests or problems. We reply within 30 days.",
        ]),
        LegalSection(title: "Dates", body: [
            "Effective \(LegalInfo.effectiveDate).",
        ]),
    ]
}
