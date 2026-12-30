import SwiftUI

enum PaceLegal {
    static let email = "contact@hirschengineering.dev"
    static let privacyURL = URL(string: "https://alexis-hirsch.onrender.com/apps/paceplan/privacy.html")!
    static let termsURL = URL(string: "https://alexis-hirsch.onrender.com/apps/paceplan/terms.html")!
    static let supportURL = URL(string: "https://alexis-hirsch.onrender.com/apps/paceplan/support.html")!
    static let independence = "Paceplan is an independent planner. It is not affiliated with, sponsored by, or endorsed by HYROX. HYROX is a trademark of its owner and is used only to describe the race this planner is for."

    static let terms: [(String, String)] = [
        ("Agreement", "These terms are between you and Hirsch Engineering, LLC. If you do not agree, do not use Paceplan. If you downloaded Paceplan from the App Store, Apple’s Licensed Application End User License Agreement also applies."),
        ("The planner", "Paceplan helps you plan split times for a fitness race and follow that plan on your iPhone and Apple Watch. Times are estimates. They are not coaching, medical advice, or an official race result."),
        ("Independence", independence),
        ("Your plan", "Plans stay on your devices. You are responsible for checking current race rules and for training safely."),
        ("Our content", "Paceplan’s code, screens, and design belong to Hirsch Engineering, LLC. We give you a personal license to use the app. Do not copy, modify, reverse engineer, or resell it."),
        ("No warranty", "Paceplan is provided as is. To the fullest extent the law allows, we disclaim warranties of merchantability and fitness for a particular purpose."),
        ("Limit of liability", "To the fullest extent the law allows, Hirsch Engineering, LLC is not liable for a missed goal, an injury, or indirect damages. While Paceplan is free, our total liability for a claim about it is zero, except where the law does not allow that limit."),
        ("Contact", "Hirsch Engineering, LLC · \(email)"),
    ]

    static let privacy: [(String, String)] = [
        ("Effective date", "December 29, 2026"),
        ("Who we are", "Paceplan is made by Hirsch Engineering, LLC."),
        ("What stays on your devices", "Your race plan stays on your iPhone and Apple Watch. Paceplan has no accounts, ads, analytics, or tracking, and it does not send your plan to us."),
        ("Health and workout", "If you start a workout from the watch, Apple’s workout features keep the session running. That data stays with Apple Health on your devices under your Health settings. Paceplan does not receive it."),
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
