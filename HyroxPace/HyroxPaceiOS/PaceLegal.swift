import SwiftUI

enum PaceLegal {
    static let email = "contact@hirschengineering.dev"
    static let privacyURL = URL(string: "https://alexis-hirsch.onrender.com/apps/paceplan/privacy.html")!
    static let termsURL = URL(string: "https://alexis-hirsch.onrender.com/apps/paceplan/terms.html")!
    static let supportURL = URL(string: "https://alexis-hirsch.onrender.com/apps/paceplan/support.html")!
    static let independence = "Paceplan is an independent planner. It is not affiliated with, sponsored by, or endorsed by HYROX. HYROX is a trademark of its owner and is used only to describe the race this planner is for."

    static let terms: [(String, String)] = [
        ("Agreement", "These terms are between you and Hirsch Engineering, LLC. By using Paceplan you agree to them. If you do not agree, do not use Paceplan. If you downloaded Paceplan from the App Store, Apple’s Licensed Application End User License Agreement also applies. The Paceplan privacy policy is part of these terms. Descriptions, screenshots, and website text explain Paceplan. They do not add a promise beyond these terms. If they differ from these terms, these terms control."),
        ("The planner", "Paceplan helps you plan split times for a fitness race and follow that plan on your iPhone and Apple Watch. Times are estimates. They are not coaching, medical advice, or an official race result. Paceplan is not a medical device. If you are under 13, use Paceplan with a parent or guardian."),
        ("Independence", independence),
        ("Your plan and your training", "Plans stay on your devices. You are responsible for checking current race rules and for training safely. Exercise carries risk, including injury. You choose whether to train, how hard to go, and when to stop. Check with a doctor before starting a new exercise program. Do not watch the app while driving or in any situation where that is unsafe."),
        ("Our content", "Paceplan’s code, screens, and design belong to Hirsch Engineering, LLC. We give you a personal, non-commercial, revocable license to use the app. Do not copy, modify, reverse engineer, or resell it, except where the law does not allow that restriction. The license ends if you break these terms."),
        ("No warranty", "Paceplan is provided “as is” and “as available.” To the fullest extent the law allows, we disclaim all warranties, including merchantability, fitness for a particular purpose, and accuracy of a planned time."),
        ("Limit of liability", "To the fullest extent the law allows, Hirsch Engineering, LLC is not liable for any indirect, incidental, special, consequential, exemplary, or punitive damages, or for a missed goal, an injury, lost data, or lost profits, even if we were told they were possible. Our total liability for any claim relating to Paceplan is limited to the amount you paid us for Paceplan in the 12 months before the claim. While Paceplan is free, that amount is zero. Some places do not allow these limits. In those places, our liability is limited to the smallest amount the law allows. Nothing in these terms limits liability for fraud, willful misconduct, or any other liability that the law does not allow us to limit."),
        ("Claims caused by your use", "If a claim is brought against Hirsch Engineering, LLC because you misused Paceplan, broke these terms, or broke the law, you agree to cover the reasonable costs of that claim, to the extent the law allows. This does not apply to a claim caused by our fraud or willful misconduct."),
        ("Ending", "You can stop using Paceplan at any time by deleting it. We may stop offering Paceplan, or end your license, if you misuse it."),
        ("Changes", "We may update these terms. We will change the effective date and publish the new version. Continuing to use Paceplan after that means you accept the updated terms."),
        ("Other terms", "If one part of these terms cannot be enforced, the rest still applies. If we do not enforce a term right away, we can still enforce it later. These terms and the privacy policy are the full agreement between you and us about Paceplan."),
        ("Governing law", "These terms are governed by the laws of the Commonwealth of Virginia, without regard to conflict-of-law rules. Disputes will be resolved in the state or federal courts located in Virginia, except where consumer law gives you the right to bring a claim where you live."),
        ("Contact", "Hirsch Engineering, LLC · \(email)"),
    ]

    static let privacy: [(String, String)] = [
        ("Effective date", "December 30, 2026"),
        ("Who we are", "Paceplan is made by Hirsch Engineering, LLC."),
        ("What stays on your devices", "Your race plan stays on your iPhone and Apple Watch. Paceplan has no accounts, ads, analytics, or tracking, and it does not send your plan to us."),
        ("Health and workout", "If you start a workout on the watch, Paceplan asks Health permission to save a workout so the screen can stay on. The workout is saved to Apple Health on your devices. Paceplan does not read heart rate, location, or other Health data, and it does not send that workout to us."),
        ("Children", "Paceplan does not collect personal information from anyone, including children."),
        ("Contact", "Questions: \(email)"),
    ]
}

struct PaceLegalView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text(PaceLegal.independence)
                        .font(.body)
                        .foregroundStyle(.white.opacity(0.78))
                        .fixedSize(horizontal: false, vertical: true)
                    sectionTitle("Terms of Use")
                    ForEach(PaceLegal.terms, id: \.0) { section in
                        legalBlock(section.0, section.1)
                    }
                    sectionTitle("Privacy")
                    ForEach(PaceLegal.privacy, id: \.0) { section in
                        legalBlock(section.0, section.1)
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        Link("Privacy policy", destination: PaceLegal.privacyURL)
                        Link("Terms of use", destination: PaceLegal.termsURL)
                        Link("Support", destination: PaceLegal.supportURL)
                    }
                    .font(.body.weight(.semibold))
                }
                .padding(22)
            }
            .background(Color.black)
            .navigationTitle("Terms & Privacy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Done") { dismiss() } }
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text).font(.title2.weight(.bold)).accessibilityAddTraits(.isHeader)
    }

    private func legalBlock(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline)
            Text(body).font(.body).foregroundStyle(.white.opacity(0.86)).fixedSize(horizontal: false, vertical: true)
        }
    }
}
