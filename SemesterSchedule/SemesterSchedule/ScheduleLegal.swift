import SwiftUI

enum ScheduleLegalPage: String, Identifiable {
    case privacy
    case terms
    case support

    var id: String { rawValue }

    var title: String {
        switch self {
        case .privacy: return "Privacy"
        case .terms: return "Terms of Use"
        case .support: return "Support"
        }
    }

    var url: URL {
        switch self {
        case .privacy: return URL(string: "https://hirschengineering.dev/apps/schedule/privacy.html")!
        case .terms: return URL(string: "https://hirschengineering.dev/apps/schedule/terms.html")!
        case .support: return URL(string: "https://hirschengineering.dev/apps/schedule/support.html")!
        }
    }

    var sections: [(String, String)] {
        switch self {
        case .privacy:
            return [
                ("Who we are", "Schedule is made by Hirsch Engineering, LLC. This policy explains what happens to information when you use the app."),
                ("What stays on your iPhone", "Schedule has no accounts, no ads, no analytics, and no tracking. The schedule text you paste or open is read on your iPhone. Hirsch Engineering, LLC does not receive it."),
                ("Calendar", "Schedule asks for full calendar access when you add the classes you reviewed. iOS requires that access so Schedule can list the calendars you can edit. It writes only the meetings you leave selected to the calendar you pick. It does not read your other events."),
                ("Sharing a calendar file", "If you share a calendar file, iOS passes that file to the app you choose. That app's own privacy practices apply."),
                ("Files", "A file you open is read on your iPhone so Schedule can look for class meetings. The file is not uploaded."),
                ("Links", "Opening the privacy policy, terms, support page, or company site opens a web page. The site may record standard technical information, such as your IP address."),
                ("Children", "Schedule does not knowingly collect personal information from anyone, including children."),
                ("Your choices", "You can decline calendar access and still review a schedule. Events already added stay in your calendar until you delete them there. Deleting Schedule removes the app from your iPhone."),
                ("Changes", "If this policy changes, we will update it in the app and on the website and revise the effective date."),
                ("Contact", "Questions about privacy can be sent to Hirsch Engineering, LLC at contact@hirschengineering.dev. If you email us, we receive that message, including your email address, and use it only to reply."),
            ]
        case .terms:
            return [
                ("Agreement", "These terms are between you and Hirsch Engineering, LLC. By using Schedule you agree to them. If you do not agree, do not use Schedule. If you downloaded Schedule from the App Store, Apple's Licensed Application End User License Agreement also applies. The Schedule privacy policy is part of these terms. Descriptions, screenshots, and website text explain Schedule. They do not add a promise beyond these terms. If they differ from these terms, these terms control."),
                ("The app", "Schedule reads class meeting times from text you paste or open, lets you review them, and can add the meetings you approve to a calendar. It is a personal tool. It is not a school system, an official record, or a registration service."),
                ("Check the result", "School pages differ, and a paste can be incomplete or wrong. You are responsible for checking each class, day, time, and place before you add it, and for checking it again against your school's official schedule. Do not rely on Schedule as the only record of where you need to be."),
                ("Your calendar", "Schedule adds only the meetings you leave selected. You can edit or delete those events in your calendar afterward. You are responsible for the calendars you choose and for events already on those calendars."),
                ("Your content", "The text and files you open stay yours. You are responsible for having the right to use them. We do not claim ownership of your schedule."),
                ("Schools", "Schedule is not affiliated with, sponsored by, or endorsed by any school, registrar, or student-information provider."),
                ("Our content", "Schedule, including its code and design, belongs to Hirsch Engineering, LLC. We give you a personal, non-commercial, revocable license to use the app. Do not copy, modify, reverse engineer, or resell the app, except where the law does not allow that restriction. The license ends if you break these terms."),
                ("Acceptable use", "Do not use Schedule to break the law, to interfere with the app, or to misuse someone else's information."),
                ("No warranty", "Schedule is provided \"as is\" and \"as available.\" To the fullest extent the law allows, we disclaim all warranties, including merchantability, fitness for a particular purpose, and accuracy. We do not promise that Schedule will read every schedule correctly, or that it will always be available."),
                ("Limit of liability", "To the fullest extent the law allows, Hirsch Engineering, LLC is not liable for any indirect, incidental, special, consequential, exemplary, or punitive damages, or for lost data, lost profits, a missed class, or a registration problem, even if we were told they were possible. Our total liability for any claim relating to Schedule is limited to the amount you paid us for Schedule in the 12 months before the claim. While Schedule is free, that amount is zero. Some places do not allow these limits. In those places, our liability is limited to the smallest amount the law allows. Nothing in these terms limits liability for fraud, willful misconduct, or any other liability that the law does not allow us to limit."),
                ("Claims caused by your use", "If a claim is brought against Hirsch Engineering, LLC because you misused Schedule, broke these terms, or broke the law, you agree to cover the reasonable costs of that claim, to the extent the law allows. This does not apply to a claim caused by our fraud or willful misconduct."),
                ("Ending", "You can stop using Schedule at any time by deleting it. We may stop offering Schedule, or end your license, if you misuse it."),
                ("Changes", "We may update these terms. We will change the effective date and publish the new version. Continuing to use Schedule after that means you accept the updated terms."),
                ("Other terms", "If one part of these terms cannot be enforced, the rest still applies. If we do not enforce a term right away, we can still enforce it later. These terms and the privacy policy are the full agreement between you and us about Schedule."),
                ("Governing law", "These terms are governed by the laws of the Commonwealth of Virginia, without regard to conflict-of-law rules. Disputes will be resolved in the state or federal courts located in Virginia, except where consumer law gives you the right to bring a claim where you live."),
                ("Contact", "Hirsch Engineering, LLC, contact@hirschengineering.dev."),
            ]
        case .support:
            return [
                ("Help", "Email contact@hirschengineering.dev and include your iPhone model and iOS version."),
                ("Paste", "Open your school's schedule page, copy the text, then tap Paste my schedule. A screenshot is not enough. If the text is messy, open Type or paste text and edit it, or add the class by hand."),
                ("Calendar", "If nothing is added, allow calendar access in Settings, and pick a calendar you can edit. You can also share a calendar file and open it in another calendar app."),
                ("Wrong class", "Turn a class off, change its days, or edit the title, time, and place before you add it. Check the result against your school's schedule."),
            ]
        }
    }
}

struct ScheduleLegalView: View {
    let page: ScheduleLegalPage
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Effective December 30, 2026")
                        .font(ScheduleTheme.font(14, .medium))
                        .foregroundStyle(ScheduleTheme.inkMuted)
                    ForEach(page.sections, id: \.0) { section in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(section.0)
                                .font(ScheduleTheme.font(17, .bold))
                                .foregroundStyle(ScheduleTheme.ink)
                            Text(section.1)
                                .font(ScheduleTheme.font(15, .regular))
                                .foregroundStyle(ScheduleTheme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Link("View online", destination: page.url)
                        .font(ScheduleTheme.font(15, .semibold))
                        .padding(.top, 4)
                    Link("Hirsch Engineering", destination: URL(string: "https://hirschengineering.dev/")!)
                        .font(ScheduleTheme.font(15, .semibold))
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(ScheduleTheme.mist.ignoresSafeArea())
            .navigationTitle(page.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .tint(ScheduleTheme.teal)
    }
}
