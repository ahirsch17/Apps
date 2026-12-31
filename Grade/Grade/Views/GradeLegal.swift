import SwiftUI

enum GradeLegal {
    static let email = "contact@hirschengineering.dev"
    static let privacyURL = URL(string: "https://alexis-hirsch.onrender.com/apps/grade/privacy.html")!
    static let termsURL = URL(string: "https://alexis-hirsch.onrender.com/apps/grade/terms.html")!
    static let supportURL = URL(string: "https://alexis-hirsch.onrender.com/apps/grade/support.html")!

    static let terms: [(String, String)] = [
        ("Agreement", "These terms are between you and Hirsch Engineering, LLC. By using Grade you agree to them. If you do not agree, do not use Grade. If you downloaded Grade from the App Store, Apple’s Licensed Application End User License Agreement also applies. The Grade privacy policy is part of these terms. Descriptions, screenshots, and website text explain Grade. They do not add a promise beyond these terms. If they differ from these terms, these terms control."),
        ("The app", "Grade is a photo and video editor. You choose photos and videos, change color, and save copies. Grade does not upload your media. If you are under 13, use Grade with a parent or guardian."),
        ("Your media", "You keep all rights to photos and videos you edit. Only edit media you have the right to use. You are responsible for the copies you save or share. Grade’s looks, code, and design belong to Hirsch Engineering, LLC. We give you a personal, non-commercial, revocable license to use the app. Do not copy, modify, reverse engineer, or resell the app, except where the law does not allow that restriction. The license ends if you break these terms."),
        ("No warranty", "Grade is provided “as is” and “as available.” Color on a screen can differ from a print or another device. To the fullest extent the law allows, we disclaim all warranties, including merchantability, fitness for a particular purpose, and uninterrupted use."),
        ("Limit of liability", "To the fullest extent the law allows, Hirsch Engineering, LLC is not liable for any indirect, incidental, special, consequential, exemplary, or punitive damages, or for lost media, lost edits, lost data, or lost profits, even if we were told they were possible. Our total liability for any claim relating to Grade is limited to the amount you paid us for Grade in the 12 months before the claim. While Grade is free, that amount is zero. Some places do not allow these limits. In those places, our liability is limited to the smallest amount the law allows. Nothing in these terms limits liability for fraud, willful misconduct, or any other liability that the law does not allow us to limit."),
        ("Claims caused by your use", "If a claim is brought against Hirsch Engineering, LLC because you misused Grade, edited media you had no right to use, broke these terms, or broke the law, you agree to cover the reasonable costs of that claim, to the extent the law allows. This does not apply to a claim caused by our fraud or willful misconduct."),
        ("Ending", "You can stop using Grade at any time by deleting it. We may stop offering Grade, or end your license, if you misuse it."),
        ("Changes", "We may update these terms. We will change the effective date and publish the new version. Continuing to use Grade after that means you accept the updated terms."),
        ("Other terms", "If one part of these terms cannot be enforced, the rest still applies. If we do not enforce a term right away, we can still enforce it later. These terms and the privacy policy are the full agreement between you and us about Grade."),
        ("Governing law", "These terms are governed by the laws of the Commonwealth of Virginia, without regard to conflict-of-law rules. Disputes will be resolved in the state or federal courts located in Virginia, except where consumer law gives you the right to bring a claim where you live."),
        ("Contact", "Hirsch Engineering, LLC · \(email)"),
    ]

    static let privacy: [(String, String)] = [
        ("Effective date", "December 30, 2026"),
        ("Who we are", "Grade is made by Hirsch Engineering, LLC."),
        ("What stays on your device", "Photos, videos, and edits stay on your iPhone unless you save or share them yourself. Auto reads a photo on this iPhone to suggest an edit. Grade has no accounts, ads, analytics, or tracking, and it does not send your media to us."),
        ("Photo access", "You choose photos and videos with the system picker. Grade asks for permission to add to Photos only when you save a copy. You can change that in Settings."),
        ("The sample photo", "The sample picture in the app was drawn for Grade."),
        ("Children", "Grade does not collect personal information from anyone, including children."),
        ("Contact", "Questions: \(email)"),
    ]
}

struct GradeLegalView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Terms of Use").font(.title2.bold())
                    ForEach(GradeLegal.terms, id: \.0) { section in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(section.0).font(.headline)
                            Text(section.1)
                        }
                    }
                    Text("Privacy").font(.title2.bold()).padding(.top, 8)
                    ForEach(GradeLegal.privacy, id: \.0) { section in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(section.0).font(.headline)
                            Text(section.1)
                        }
                    }
                    Link("Privacy policy", destination: GradeLegal.privacyURL)
                    Link("Terms of use", destination: GradeLegal.termsURL)
                    Link("Support", destination: GradeLegal.supportURL)
                }
                .padding(20)
            }
            .navigationTitle("Terms & Privacy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Done") { dismiss() } }
        }
    }
}
