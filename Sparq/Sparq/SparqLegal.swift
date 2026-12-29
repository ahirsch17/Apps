import SwiftUI

enum SparqLegal {
    static let email = "contact@hirschengineering.dev"

    static let terms: [(String, String)] = [
        ("Agreement", "These terms are between you and Hirsch Engineering, LLC. If you do not agree, do not use Sparq. If you downloaded Sparq from the App Store, Apple’s Licensed Application End User License Agreement also applies. The Sparq privacy policy is part of these terms."),
        ("The app", "Sparq helps students find campus events and people who want company going to them. You are responsible for what you post and for meeting people safely."),
        ("Accounts", "Use your own school sign-in. Do not pretend to be someone else. We may remove an account that harasses people or breaks the law."),
        ("Our content", "Sparq’s code, screens, and design belong to Hirsch Engineering, LLC. Event details you or your school provide stay yours. We give you a personal license to use the app."),
        ("No warranty", "Sparq is provided as is. Events can change or be canceled. To the fullest extent the law allows, we disclaim warranties of merchantability and fitness for a particular purpose."),
        ("Limit of liability", "To the fullest extent the law allows, Hirsch Engineering, LLC is not liable for a missed event, a dispute between students, or indirect damages. While Sparq is free, our total liability for a claim about Sparq is zero, except where the law does not allow that limit."),
        ("Contact", "Hirsch Engineering, LLC · \(email)"),
    ]

    static let privacy: [(String, String)] = [
        ("Effective date", "December 29, 2026"),
        ("Who we are", "Sparq is made by Hirsch Engineering, LLC."),
        ("What Sparq uses", "Sparq uses your school sign-in, the name and year on your student profile, events you save, and messages you send to friends in the app. Others can see how many people saved an event, not who saved it, unless you ask to meet people going."),
        ("What Sparq does not ask for", "Sparq does not ask for your class schedule."),
        ("Where it lives", "In this build, Sparq keeps your account and events with the app’s own service so friends can see shared plans. We do not sell personal information or use it for ads."),
        ("Your choices", "You can sign out. Ask us to delete your account at \(email)."),
        ("Children", "Sparq is for college students. It is not directed at children under 13."),
        ("Contact", "Questions: \(email)"),
    ]
}

struct SparqLegalView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Terms of Use").font(.title2.bold())
                    ForEach(SparqLegal.terms, id: \.0) { section in
                        block(section)
                    }
                    Text("Privacy Policy").font(.title2.bold()).padding(.top, 8)
                    ForEach(SparqLegal.privacy, id: \.0) { section in
                        block(section)
                    }
                }
                .padding(20)
            }
            .background(SparqTheme.screenBackground(colorScheme))
            .navigationTitle("Terms & Privacy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Done") { dismiss() } }
        }
    }

    private func block(_ section: (String, String)) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(section.0).font(.headline)
            Text(section.1)
        }
    }
}
