import SwiftUI

enum PaceLegal {
    static let email = "contact@hirschengineering.dev"
    static let independence = "HyroxPace is an independent planner. It is not affiliated with, sponsored by, or endorsed by HYROX. HYROX is a trademark of its owner and is used only to describe the race this planner is for."

    static let terms: [(String, String)] = [
        ("Agreement", "These terms are between you and Hirsch Engineering, LLC. If you do not agree, do not use HyroxPace. If you downloaded HyroxPace from the App Store, Apple’s Licensed Application End User License Agreement also applies."),
        ("The planner", "HyroxPace helps you plan split times for a fitness race and follow that plan on your iPhone and Apple Watch. Times are estimates. They are not coaching, medical advice, or an official race result."),
        ("Independence", independence),
        ("Your plan", "Plans stay on your devices. You are responsible for checking current race rules and for training safely."),
        ("Our content", "HyroxPace’s code, screens, and design belong to Hirsch Engineering, LLC. We give you a personal license to use the app. Do not copy, modify, reverse engineer, or resell it."),
        ("No warranty", "HyroxPace is provided as is. To the fullest extent the law allows, we disclaim warranties of merchantability and fitness for a particular purpose."),
        ("Limit of liability", "To the fullest extent the law allows, Hirsch Engineering, LLC is not liable for a missed goal, an injury, or indirect damages. While HyroxPace is free, our total liability for a claim about it is zero, except where the law does not allow that limit."),
        ("Contact", "Hirsch Engineering, LLC · \(email)"),
    ]

    static let privacy: [(String, String)] = [
        ("Effective date", "December 29, 2026"),
        ("Who we are", "HyroxPace is made by Hirsch Engineering, LLC."),
        ("What stays on your devices", "Your race plan stays on your iPhone and Apple Watch. HyroxPace has no accounts, ads, analytics, or tracking, and it does not send your plan to us."),
        ("Health and workout", "If you start a workout from the watch, Apple’s workout features keep the session running. That data stays with Apple Health on your devices under your Health settings. HyroxPace does not receive it."),
        ("Children", "HyroxPace does not collect personal information from anyone, including children."),
        ("Contact", "Questions: \(email)"),
    ]
}

struct PaceLegalView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(PaceLegal.independence).font(.footnote).foregroundStyle(.secondary)
                    Text("Terms of Use").font(.title2.bold())
                    ForEach(PaceLegal.terms, id: \.0) { section in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(section.0).font(.headline)
                            Text(section.1)
                        }
                    }
                    Text("Privacy").font(.title2.bold()).padding(.top, 8)
                    ForEach(PaceLegal.privacy, id: \.0) { section in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(section.0).font(.headline)
                            Text(section.1)
                        }
                    }
                }
                .padding(20)
            }
            .navigationTitle("Terms & Privacy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Done") { dismiss() } }
        }
    }
}
