import Foundation

/// Business details and legal pages.
/// Every legal screen in the app and the copies in `docs/` use these.
enum LegalInfo {
    static let appName = "Parla"
    /// Full legal name of the company that offers Parla.
    static let operatorName = "Hirsch Engineering, LLC"
    static let supportEmail = "contact@hirschengineering.dev"
    static let effectiveDate = "December 28, 2026"
    /// Governing law for the Terms.
    static let governingLaw = "Virginia"
    static let privacyURL = "https://hirschengineering.dev/apps/parla/privacy.html"
    static let supportURL = "https://hirschengineering.dev/apps/parla/support.html"
    /// Parla is for this age and up. Anyone younger is stopped at the age question and their details are not saved.
    static let minimumAge = 13
    static let openAIPricing = "https://openai.com/api/pricing"
    static let openAIPolicies = "https://openai.com/policies"
}

/// One heading with its paragraphs. A paragraph starting with "•" is a bullet.
struct LegalSection: Identifiable {
    let id = UUID()
    let title: String
    let body: [String]
}

enum LegalPage: String, CaseIterable, Identifiable {
    case privacy, terms, refunds, cookies, licenses, business

    var id: String { rawValue }

    var title: String {
        switch self {
        case .privacy: return "Privacy policy"
        case .terms: return "Terms of use"
        case .refunds: return "Refunds"
        case .cookies: return "Cookies"
        case .licenses: return "Open-source licenses"
        case .business: return "Business and support"
        }
    }

    var sections: [LegalSection] {
        switch self {
        case .privacy: return LegalText.privacy
        case .terms: return LegalText.terms
        case .refunds: return LegalText.refunds
        case .cookies: return LegalText.cookies
        case .licenses: return LegalText.licenses
        case .business: return LegalText.business
        }
    }
}

/// Full license texts bundled in the app.
struct LicenseFile: Identifiable {
    let title: String
    let file: String
    var id: String { file }

    static let all: [LicenseFile] = [
        LicenseFile(title: "Apache License 2.0", file: "Apache-2.0"),
        LicenseFile(title: "ONNX Runtime (MIT)", file: "ONNXRuntime-MIT"),
        LicenseFile(title: "ONNX Runtime third-party notices", file: "ONNXRuntime-ThirdPartyNotices"),
        LicenseFile(title: "Supertonic 3 model (Open RAIL-M)", file: "Supertonic-OpenRAIL-M"),
        LicenseFile(title: "Supertonic code (MIT)", file: "Supertonic-MIT"),
        LicenseFile(title: "JSON for Modern C++ (MIT)", file: "nlohmann-json-MIT"),
        LicenseFile(title: "KISS FFT (BSD 3-Clause)", file: "kissfft-BSD"),
        LicenseFile(title: "utf8proc", file: "utf8proc"),
        LicenseFile(title: "DM Serif Display (SIL OFL 1.1)", file: "DMSerifDisplay-OFL"),
        LicenseFile(title: "Be Vietnam Pro (SIL OFL 1.1)", file: "BeVietnamPro-OFL"),
    ]

    func text(in bundle: Bundle = .main) -> String? {
        guard let url = bundle.url(forResource: file, withExtension: "txt") else { return nil }
        return try? String(contentsOf: url, encoding: .utf8)
    }
}

enum LegalText {
    static let privacy: [LegalSection] = [
        LegalSection(title: "The short version", body: [
            "Parla is made by \(LegalInfo.operatorName). Parla has no accounts and no servers of ours. Your progress, name, age, hometown, look and in-game money are stored on your iPhone.",
            "• Nothing is sent to OpenAI unless you add your own OpenAI key and allow \u{201C}Share with OpenAI\u{201D} in Settings. It is off until you allow it.",
            "• No ads, no analytics or crash-reporting SDKs, no tracking across apps or websites, and we don't sell data.",
            "• Settings > Erase all my data removes everything Parla stores on your iPhone.",
        ]),
        LegalSection(title: "What stays on your iPhone", body: [
            "• Your first name, age and hometown. They fill in lesson lines such as \u{201C}Me llamo…\u{201D}.",
            "• Your language, lesson progress, review phrases, streaks, character look and gender, and game progress (money, home, friends).",
            "• Your OpenAI API key, if you add one, in the iOS Keychain on this device only.",
            "• Your settings, such as whether you share with OpenAI and whether voices may download over cellular.",
            "• Natural voice files, if you download them.",
        ]),
        LegalSection(title: "What goes to OpenAI, and only when you allow it", body: [
            "AI conversations are optional. Before anything is sent, Parla asks for your permission and explains what will be shared. If you allow it, then when you use Chat, Talk, Deep talk or an AI tip, Parla sends the following to OpenAI using your own API key:",
            "• The words you type, and the words you say after iOS turns them into text.",
            "• The recent conversation and any corrections from it.",
            "• Lesson lines you have learned, which can include your name, age and hometown.",
            "• Your character's gender, so replies use the right grammar.",
            "• Your story progress, level, chosen topic, the language you want explanations in, and your last practice note.",
            "OpenAI handles this under its own privacy policy and terms (\(LegalInfo.openAIPolicies)). Its API data policies can include short-term retention for abuse monitoring.",
            "Lessons work without this. Lesson grading runs on your iPhone.",
            "Turning \u{201C}Share with OpenAI\u{201D} off, or removing your key, stops any further sending.",
        ]),
        LegalSection(title: "Speech recognition", body: [
            "iOS turns your voice into text. Depending on the language and your iPhone settings, that happens on your iPhone or on Apple's servers, under Apple's privacy policy. Parla listens only during a speaking session, and iOS shows the microphone indicator while it's on. Parla does not save recordings of your voice.",
        ]),
        LegalSection(title: "Voices", body: [
            "The voices you hear are generated on your iPhone. Parla can download natural voice files: about 129 MB from GitHub for most languages, or about 65 MB from Hugging Face and GitHub for Mandarin. By default this happens only on Wi-Fi. You can allow cellular downloads in Settings.",
            "Like any website, these hosts see your IP address when files are downloaded. Nothing about you or your speech is sent with that download. Until a natural voice is ready, Parla uses the voice built into iOS.",
        ]),
        LegalSection(title: "Support and reports", body: [
            "If you email us or report an AI reply, your email app opens a draft that you can review before sending. We receive only what you choose to send, and we use it to respond and improve Parla.",
        ]),
        LegalSection(title: "Children", body: [
            "Parla is for people aged \(LegalInfo.minimumAge) and up. If you enter an age under \(LegalInfo.minimumAge), Parla stops there and does not save your name, age or hometown.",
            "If you are under 18, please read this with a parent or guardian.",
            "We don't knowingly collect data from children under \(LegalInfo.minimumAge). If we learn we have, we will delete it.",
        ]),
        LegalSection(title: "Your choices and deletion", body: [
            "• Turn off \u{201C}Share with OpenAI\u{201D} in Settings at any time.",
            "• Remove your key in Settings.",
            "• Erase all my data in Settings deletes everything listed above from this iPhone, including downloaded voices and the key in the Keychain.",
            "• Deleting Parla removes its storage from the phone. iOS may keep Keychain items after an app is deleted, so use Erase all my data first. If your iPhone is backed up, the backup keeps a copy until the backup is deleted.",
            "• We hold no copy of your app data, so we can't retrieve or delete it for you. For data at OpenAI, use OpenAI's privacy process.",
            "• To ask us anything about your data, email \(LegalInfo.supportEmail). We reply within 30 days.",
        ]),
        LegalSection(title: "Security", body: [
            "Your key is stored in the iOS Keychain. Requests to OpenAI and voice downloads use encrypted HTTPS. Parla has no servers that store your data.",
        ]),
        LegalSection(title: "Your rights", body: [
            "We don't sell or share personal information, and we don't use it for targeted advertising. Because we don't hold your app data, you exercise access, correction and deletion on your iPhone, with the Erase option above. Under laws such as the GDPR, UK GDPR and CCPA, you can also contact us about any request.",
        ]),
        LegalSection(title: "Changes", body: [
            "If we change this policy, we'll update the effective date and publish the new version in the app and at \(LegalInfo.privacyURL).",
        ]),
        LegalSection(title: "Contact", body: [
            "\(LegalInfo.operatorName)\n\(LegalInfo.supportEmail)",
            "Effective \(LegalInfo.effectiveDate).",
        ]),
    ]

    static let terms: [LegalSection] = [
        LegalSection(title: "Agreement", body: [
            "These terms are between you and \(LegalInfo.operatorName). By using Parla you agree to them. If you don't agree, please don't use Parla. If you downloaded Parla from the App Store, Apple’s Licensed Application End User License Agreement also applies. The Parla privacy policy is part of these terms. Descriptions, screenshots, and website text explain Parla. They do not add a promise beyond these terms. If they differ from these terms, these terms control.",
        ]),
        LegalSection(title: "Age", body: [
            "Parla is for people aged \(LegalInfo.minimumAge) and up. If you are under 18, a parent or guardian should agree to these terms with you.",
        ]),
        LegalSection(title: "Price and AI costs", body: [
            "Parla is free and has no in-app purchases. In-game money has no real-world value.",
            "AI conversations use your own OpenAI API key. OpenAI bills your OpenAI account for what you use, at its own prices (\(LegalInfo.openAIPricing)). We don't charge for those requests, and we are not responsible for OpenAI’s charges, limits, or outages.",
        ]),
        LegalSection(title: "Practice, not guarantees", body: [
            "Parla is a practice tool. Tutor replies and feedback are generated by AI or by simple rules, and they can be wrong. Parla is not a certified course, a test-prep service, or a promise of fluency or any result. Do not rely on Parla for a grade, a test, a visa, a job, or any legal, medical, or financial decision.",
            "Characters in Parla are fictional. Their voices are machine generated, and replies in Chat, Talk and Deep talk are generated by AI. You can report a bad AI reply with the flag button in a conversation.",
        ]),
        LegalSection(title: "Your key", body: [
            "Keep your OpenAI key private. You are responsible for any use made with it, and for keeping your OpenAI account in good standing.",
        ]),
        LegalSection(title: "Acceptable use", body: [
            "Don't use Parla to harass anyone, to break the law, or to try to get into its systems or other people's data. Don't copy or resell the app or its content.",
        ]),
        LegalSection(title: "Our content", body: [
            "Parla's app, text, lessons, characters, illustrations and design belong to \(LegalInfo.operatorName). We give you a personal, revocable license to use them for your own learning. Do not copy, modify, reverse engineer, or resell the app or its content, except where the law does not allow that restriction. The license ends if you break these terms. Open-source components remain under their own licenses.",
        ]),
        LegalSection(title: "Third-party services", body: [
            "Apple (speech recognition on iOS), OpenAI (optional AI conversations), and GitHub and Hugging Face (voice downloads) provide parts of Parla. Their own terms apply to those services. Those companies are not responsible for Parla.",
        ]),
        LegalSection(title: "Voice model use restrictions", body: [
            "Parla's natural voices use the Supertonic 3 model by Supertone Inc., licensed under the BigScience Open RAIL-M License. A copy of that license is in Settings > Privacy, terms and licenses > Open-source licenses. The model is subject to the use-based restrictions in paragraph 5 of that license, and you agree to comply with them.",
            "You agree not to use the Model or Derivatives of the Model:",
            "• (a) In any way that violates any applicable national, federal, state, local or international law or regulation;",
            "• (b) For the purpose of exploiting, harming or attempting to exploit or harm minors in any way;",
            "• (c) To generate or disseminate verifiably false information and/or content with the purpose of harming others;",
            "• (d) To generate or disseminate personal identifiable information that can be used to harm an individual;",
            "• (e) To generate or disseminate information and/or content (e.g. images, code, posts, articles), and place the information and/or content in any context (e.g. bot generating tweets) without expressly and intelligibly disclaiming that the information and/or content is machine generated;",
            "• (f) To defame, disparage or otherwise harass others;",
            "• (g) To impersonate or attempt to impersonate (e.g. deepfakes) others without their consent;",
            "• (h) For fully automated decision making that adversely impacts an individual’s legal rights or otherwise creates or modifies a binding, enforceable obligation;",
            "• (i) For any use intended to or which has the effect of discriminating against or harming individuals or groups based on online or offline social behavior or known or predicted personal or personality characteristics;",
            "• (j) To exploit any of the vulnerabilities of a specific group of persons based on their age, social, physical or mental characteristics, in order to materially distort the behavior of a person pertaining to that group in a manner that causes or is likely to cause that person or another person physical or psychological harm;",
            "• (k) For any use intended to or which has the effect of discriminating against individuals or groups based on legally protected characteristics or categories;",
            "• (l) To provide medical advice and medical results interpretation;",
            "• (m) To generate or disseminate information for the purpose to be used for administration of justice, law enforcement, immigration or asylum processes, such as predicting an individual will commit fraud/crime commitment (e.g. by text profiling, drawing causal relationships between assertions made in documents, indiscriminate and arbitrarily-targeted use).",
        ]),
        LegalSection(title: "No warranty", body: [
            "Parla is provided \u{201C}as is\u{201D} and \u{201C}as available.\u{201D} To the fullest extent the law allows, we disclaim all warranties, including merchantability, fitness for a particular purpose, and accuracy of lessons, grades, or AI replies.",
        ]),
        LegalSection(title: "Limit of liability", body: [
            "To the fullest extent the law allows, Hirsch Engineering, LLC is not liable for any indirect, incidental, special, consequential, exemplary, or punitive damages, or for lost data, lost profits, OpenAI charges, or a wrong lesson or AI reply, even if we were told they were possible. Our total liability for any claim relating to Parla is limited to the amount you paid us for Parla in the 12 months before the claim. While Parla is free, that amount is zero. Some places don't allow these limits. In those places, our liability is limited to the smallest amount the law allows. Nothing in these terms limits liability for fraud, willful misconduct, or any other liability that the law does not allow us to limit.",
        ]),
        LegalSection(title: "Claims caused by your use", body: [
            "If a claim is brought against Hirsch Engineering, LLC because you misused Parla, broke these terms, or broke the law, you agree to cover the reasonable costs of that claim, to the extent the law allows. This does not apply to a claim caused by our fraud or willful misconduct.",
        ]),
        LegalSection(title: "Ending", body: [
            "You can stop using Parla at any time by deleting it. Erase all my data in Settings removes your data from the phone. We may stop offering Parla, or end your license, if you misuse it.",
        ]),
        LegalSection(title: "Changes", body: [
            "We may update these terms. We'll change the effective date and publish the new version in the app. Continuing to use Parla after that means you accept them.",
        ]),
        LegalSection(title: "Other terms", body: [
            "If one part of these terms cannot be enforced, the rest still applies. If we do not enforce a term right away, we can still enforce it later. These terms and the privacy policy are the full agreement between you and us about Parla.",
        ]),
        LegalSection(title: "Governing law", body: [
            "These terms are governed by the laws of the Commonwealth of \(LegalInfo.governingLaw), without regard to conflict-of-law rules. Disputes will be resolved in the state or federal courts located in Virginia, except where consumer law gives you the right to bring a claim where you live.",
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
            "AI conversations use your own OpenAI account, so OpenAI bills you and handles billing questions and refunds under its own policies (\(LegalInfo.openAIPolicies)).",
        ]),
    ]

    static let cookies: [LegalSection] = [
        LegalSection(title: "The app", body: [
            "Parla doesn't use cookies, web trackers or similar technologies. It stores your progress and choices on your iPhone, as described in the privacy policy.",
        ]),
        LegalSection(title: "Advertising and analytics", body: [
            "Parla shows no ads and has no analytics, so there is no tracking to consent to. For that reason there is no cookie banner in the app.",
        ]),
    ]

    static let licenses: [LegalSection] = [
        LegalSection(title: "sherpa-onnx", body: [
            "Copyright (c) Xiaomi Corporation and the sherpa-onnx contributors. Licensed under the Apache License 2.0. https://github.com/k2-fsa/sherpa-onnx",
            "sherpa-onnx includes these components under the Apache License 2.0: kaldi-native-fbank, kaldi-native-io, kaldifst, kaldi-decoder, kaldi-hmm-gmm, simple-sentencepiece, and OpenFst (Copyright 2005-2026 Google LLC).",
            "It also includes JSON for Modern C++ by Niels Lohmann (MIT), KISS FFT by Mark Borgerding (BSD 3-Clause), and utf8proc (MIT and Unicode licenses).",
        ]),
        LegalSection(title: "ONNX Runtime", body: [
            "Copyright (c) Microsoft Corporation. Licensed under the MIT License. https://github.com/microsoft/onnxruntime",
            "ONNX Runtime includes third-party components such as ONNX, Protocol Buffers, Abseil, RE2, Eigen, FlatBuffers, GSL and Darts. Their notices are listed in ONNX Runtime third-party notices.",
        ]),
        LegalSection(title: "Supertonic 3", body: [
            "Copyright (c) 2026 Supertone Inc. The model is licensed under the BigScience Open RAIL-M License, and its sample code under the MIT License. https://huggingface.co/Supertone/supertonic-3",
            "Parla downloads the int8 ONNX conversion published by the sherpa-onnx project. Speech from this model is machine generated.",
        ]),
        LegalSection(title: "Piper Mandarin voice", body: [
            "The Mandarin voice is the Piper \u{201C}chaowen\u{201D} (zh_CN-chaowen-medium) model from the Piper voices collection. https://huggingface.co/rhasspy/piper-voices",
            "Its training dataset is released under CC0 1.0. https://github.com/OHF-Voice/voice-datasets",
            "It was fine-tuned from a base model trained on the Hi-Fi Multi-Speaker English TTS dataset by NVIDIA Corporation (reader 92, Cori Samuel), licensed under CC BY 4.0. https://www.openslr.org/109/ and https://creativecommons.org/licenses/by/4.0/",
            "Parla adds model metadata to the downloaded file so sherpa-onnx can load it.",
            "The Mandarin pronunciation lexicon is published by the sherpa-onnx project and was produced with g2pW (Apache License 2.0). https://github.com/GitYCC/g2pW",
        ]),
        LegalSection(title: "Fonts and artwork", body: [
            "DM Serif Display. Copyright 2014-2018 Adobe (http://www.adobe.com/), with Reserved Font Name 'Source'. Copyright 2019 Google LLC. Licensed under the SIL Open Font License 1.1. https://github.com/google/fonts/tree/main/ofl/dmserifdisplay",
            "Be Vietnam Pro. Copyright 2021 The Be Vietnam Pro Project Authors (https://github.com/bettergui/BeVietnamPro). Licensed under the SIL Open Font License 1.1.",
            "Korean, Hindi, Mandarin and Russian text uses the system fonts provided by iOS. Icons are SF Symbols. The illustrations and the Parla wordmark were made for Parla.",
        ]),
    ]

    static let business: [LegalSection] = [
        LegalSection(title: "Who runs Parla", body: [
            "\(LegalInfo.operatorName)",
        ]),
        LegalSection(title: "Support", body: [
            "Email \(LegalInfo.supportEmail) for questions, data requests or problems. We reply within 30 days.",
            "Support page: \(LegalInfo.supportURL)",
        ]),
        LegalSection(title: "Dates", body: [
            "Effective \(LegalInfo.effectiveDate).",
        ]),
    ]
}
