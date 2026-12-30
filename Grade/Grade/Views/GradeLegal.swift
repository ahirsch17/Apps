import SwiftUI

enum GradeLegal {
    static let email = "contact@hirschengineering.dev"
    static let privacyURL = URL(string: "https://alexis-hirsch.onrender.com/apps/grade/privacy.html")!
    static let termsURL = URL(string: "https://alexis-hirsch.onrender.com/apps/grade/terms.html")!
    static let supportURL = URL(string: "https://alexis-hirsch.onrender.com/apps/grade/support.html")!

    static let terms: [(String, String)] = [
        ("Agreement", "These terms are between you and Hirsch Engineering, LLC. If you do not agree, do not use Grade. If you downloaded Grade from the App Store, Apple’s Licensed Application End User License Agreement also applies. The Grade privacy note below is part of these terms."),
        ("The app", "Grade is a photo and video editor. You choose photos and videos from your library, change color, and save copies. Grade does not upload your media."),
        ("Your media", "You keep all rights to photos and videos you edit. Only edit media you have the right to use. Grade’s looks, code, and design belong to Hirsch Engineering, LLC. We give you a personal license to use the app. Do not copy, modify, reverse engineer, or resell the app."),
        ("No warranty", "Grade is provided as is. Color on a screen can differ from a print or another device. To the fullest extent the law allows, we disclaim warranties of merchantability and fitness for a particular purpose."),
        ("Limit of liability", "To the fullest extent the law allows, Hirsch Engineering, LLC is not liable for lost media, lost edits, or indirect damages. While Grade is free, our total liability for a claim about Grade is zero, except where the law does not allow that limit."),
        ("Changes", "We may update these terms in the app and change the date below."),
        ("Contact", "Hirsch Engineering, LLC · \(email)"),
    ]

    static let privacy: [(String, String)] = [
        ("Effective date", "December 29, 2026"),
        ("Who we are", "Grade is made by Hirsch Engineering, LLC."),
        ("What stays on your device", "Photos, videos, and edits stay on your iPhone unless you save or share them yourself. Auto reads a photo on this iPhone to suggest an edit. Grade has no accounts, ads, analytics, or tracking, and it does not send your media to us."),
        ("Photo access", "iOS asks before Grade reads or saves to your photo library. You can change that in Settings."),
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
