import SwiftUI

enum Legal {
    static let name = "Masknight"
    static let acceptedKey = "ayes.acceptedLegal"
    static let version = "2026-12-29.2"
    static let privacyURL = URL(string: "https://alexis-hirsch.onrender.com/apps/masknight/privacy.html")!
    static let termsURL = URL(string: "https://alexis-hirsch.onrender.com/apps/masknight/terms.html")!
    static let supportURL = URL(string: "https://alexis-hirsch.onrender.com/apps/masknight/support.html")!
    static let eulaURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!

    static var accepted: Bool {
        get { UserDefaults.standard.string(forKey: acceptedKey) == version }
        set { UserDefaults.standard.set(newValue ? version : "", forKey: acceptedKey) }
    }

    static let terms: [(String, String)] = [
        ("Agreement", "These terms are between you and Hirsch Engineering, LLC. Masknight asks you to tap I agree before you play. If you do not agree, do not use Masknight. If you downloaded Masknight from the App Store, Apple’s Licensed Application End User License Agreement also applies. The Masknight privacy policy is part of these terms. Descriptions, screenshots, and website text explain the game. They do not add a promise beyond these terms. If they differ from these terms, these terms control."),
        ("The game", "Masknight is a free party game for 5 to 10 people sharing one phone. The app works offline and has no accounts. We do not watch games and we do not moderate what players say."),
        ("Who can play", "If you are under 13, use Masknight with a parent or guardian. The person who starts the game is responsible for making sure the group may play."),
        ("Players", "You are responsible for names typed on the phone and for how you treat the other players. Do not use Masknight to harass anyone or to break the law. Disputes between players are between those players."),
        ("Our content", "Masknight, including its code, rules text, role names, artwork, and design, belongs to Hirsch Engineering, LLC. The rules and names were made for this game. We give you a personal, non-commercial, revocable license to use the app for play. Do not copy, modify, reverse engineer, or resell the app or its content, except where the law does not allow that restriction. The license ends if you break these terms. Masknight is an original game from Hirsch Engineering, LLC. It is not affiliated with, sponsored by, or endorsed by any other publisher."),
        ("No warranty", "Masknight is provided “as is” and “as available.” To the fullest extent the law allows, we disclaim all warranties, including merchantability, fitness for a particular purpose, and uninterrupted play."),
        ("Limit of liability", "To the fullest extent the law allows, Hirsch Engineering, LLC is not liable for any indirect, incidental, special, consequential, exemplary, or punitive damages, or for lost data, lost profits, or a dispute between players, even if we were told they were possible. Our total liability for any claim relating to Masknight is limited to the amount you paid us for Masknight in the 12 months before the claim. While Masknight is free, that amount is zero. Some places do not allow these limits. In those places, our liability is limited to the smallest amount the law allows. Nothing in these terms limits liability for fraud, willful misconduct, or any other liability that the law does not allow us to limit."),
        ("Claims caused by your use", "If a claim is brought against Hirsch Engineering, LLC because you misused Masknight, broke these terms, or broke the law, you agree to cover the reasonable costs of that claim, to the extent the law allows. This does not apply to a claim caused by our fraud or willful misconduct."),
        ("Ending", "You can stop using Masknight at any time by deleting it. We may stop offering Masknight, or end your license, if you misuse it."),
        ("Changes", "We may update these terms. We will change the effective date and publish the new version. The app will ask you to agree again when the terms change. Continuing to use Masknight after that means you accept the updated terms."),
        ("Other terms", "If one part of these terms cannot be enforced, the rest still applies. If we do not enforce a term right away, we can still enforce it later. These terms and the privacy policy are the full agreement between you and us about Masknight."),
        ("Governing law", "These terms are governed by the laws of the Commonwealth of Virginia, without regard to conflict-of-law rules. Disputes will be resolved in the state or federal courts located in Virginia, except where consumer law gives you the right to bring a claim where you live."),
        ("Contact", "Hirsch Engineering, LLC · contact@hirschengineering.dev · https://hirschengineering.dev/"),
    ]

    static let privacy: [(String, String)] = [
        ("Effective date", "December 28, 2026"),
        ("Who we are", "Masknight is made by Hirsch Engineering, LLC. This policy explains how the app handles information."),
        ("What the app does not collect", "Masknight does not collect, store on our servers, share, or sell any personal information. The app has no accounts, no advertising, no analytics, and no tracking."),
        ("Names", "Names you type stay on this phone for the current game. They are not sent anywhere."),
        ("What stays on your device", "The app saves the current game and your agreement to these terms on this phone. Deleting the app removes them."),
        ("Children", "Masknight does not collect personal information from anyone, including children."),
        ("Links", "Opening the privacy policy, terms, support page, or company site opens a web page. The site may record standard technical information, such as your IP address."),
        ("Contacting us", "If you email us, we receive that message, including your email address, and use it only to reply to you."),
        ("Contact", "Hirsch Engineering, LLC · contact@hirschengineering.dev"),
    ]
}

struct AgreementView: View {
    var onAgree: () -> Void
    @State private var page: LegalPage?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Image("HomeMark")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 72, height: 72)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .accessibilityHidden(true)
                Text("Before you play").font(Theme.title(32)).foregroundStyle(Theme.paper)
                Text("Masknight is a party game for people in the same room. Names stay on this phone. The game does not collect personal information.")
                    .font(Theme.body(17)).foregroundStyle(Theme.paper)
                Text("Tap I agree to accept the Terms of Use and the Privacy Policy. If you do not agree, do not use Masknight.")
                    .font(Theme.body(17)).foregroundStyle(Theme.gold)
                Button("Terms of Use") { page = .terms }.buttonStyle(CouncilButton(fill: Theme.panel, text: Theme.paper))
                Button("Privacy Policy") { page = .privacy }.buttonStyle(CouncilButton(fill: Theme.panel, text: Theme.paper))
                Button("I agree") {
                    Legal.accepted = true
                    onAgree()
                }
                .buttonStyle(CouncilButton())
                .accessibilityIdentifier("agree")
            }
            .padding(24)
        }
        .sheet(item: $page) { LegalSheet(page: $0) }
    }
}

enum LegalPage: String, Identifiable {
    case terms, privacy
    var id: String { rawValue }
    var title: String { self == .terms ? "Terms of Use" : "Privacy Policy" }
    var sections: [(String, String)] { self == .terms ? Legal.terms : Legal.privacy }
}

struct LegalSheet: View {
    let page: LegalPage
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(page.sections, id: \.0) { section in
                        Text(section.0).font(Theme.strong(17)).foregroundStyle(Theme.gold)
                        Text(section.1).font(Theme.body(16)).foregroundStyle(Theme.paper)
                    }
                }
                .padding(20)
            }
            .background(Theme.room)
            .navigationTitle(page.title)
            .toolbar { Button("Done") { dismiss() } }
        }
    }
}
