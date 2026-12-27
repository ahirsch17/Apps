import SwiftUI

struct EventDetailSheet: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    private let opened: CampusEventCard

    @State private var partnerNote = ""
    @State private var experience = ""

    init(event: CampusEventCard) { opened = event }

    private var event: CampusEventCard { viewModel.latest(opened) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(event.title)
                        .font(SparqFont.poster(44))
                        .lineSpacing(-4)
                        .foregroundStyle(event.flyerColor.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(20)
                        .padding(.top, 110)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background { EventFlyer(event: event, symbolScale: 0.52, bleeds: true) }
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .accessibilityAddTraits(.isHeader)

                    VStack(alignment: .leading, spacing: 12) {
                        fact(icon: "clock", text: when)
                        fact(icon: "mappin.and.ellipse", text: event.location)
                        if let repeats = event.recurrenceLabel {
                            fact(icon: "repeat", text: repeats)
                        }
                        if event.interestedCount > 0 {
                            fact(icon: "person.2", text: savedCount)
                        }
                    }

                    if !event.description.isEmpty {
                        Text(event.description)
                            .font(.body)
                    }

                    if event.matchingKind != .none, event.isInterested {
                        Divider()
                        matchingSection
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
            }
            .background(SparqTheme.screenBackground(colorScheme).ignoresSafeArea())
            .safeAreaInset(edge: .bottom) { saveBar }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var when: String {
        [event.dayLabel, event.timeLabel].compactMap { $0 }.joined(separator: ", ")
    }

    private var savedCount: String {
        var text = event.interestedCount == 1 ? "1 student saved this" : "\(event.interestedCount) students saved this"
        if event.showsMatching { text += ", \(event.partnerSeekingCount) \(event.matchingKind.seekingStatLabel)" }
        return text
    }

    private func fact(icon: String, text: String) -> some View {
        Label {
            Text(text).font(.body)
        } icon: {
            Image(systemName: icon).foregroundStyle(SparqTheme.accent)
        }
    }

    private var saveBar: some View {
        VStack(spacing: 8) {
            if event.isInterested {
                Button {
                    Task { await viewModel.toggleSaved(event) }
                } label: {
                    Label("Saved", systemImage: "bookmark.fill")
                }
                .buttonStyle(SparqSecondaryButtonStyle())
                .accessibilityHint("Removes it from your saved events")
            } else {
                Button {
                    Task { await viewModel.toggleSaved(event) }
                } label: {
                    Label("Save", systemImage: "bookmark")
                }
                .buttonStyle(SparqPrimaryButtonStyle())
            }
            Text("Others see how many people saved it, never who.")
                .font(.footnote)
                .foregroundStyle(SparqTheme.muted)
        }
        .sensoryFeedback(.success, trigger: event.isInterested) { _, saved in saved }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(SparqTheme.screenBackground(colorScheme))
    }

    @ViewBuilder
    private var matchingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(event.matchingKind.optInTitle)
                .font(SparqFont.sectionTitle())

            if !event.canViewPartners {
                Text(event.matchingKind.privacyNote)
                    .font(SparqFont.caption())
                    .foregroundStyle(SparqTheme.muted)

                TextField(
                    event.matchingKind == .newcomer ? "Say hi, like: first time going" : "What you need, like: a setter",
                    text: $partnerNote
                )
                .padding(12)
                .background(SparqTheme.surfaceMuted(colorScheme))
                .clipShape(RoundedRectangle(cornerRadius: 10))

                TextField(
                    event.matchingKind == .newcomer ? "How new you are to this" : "Your experience",
                    text: $experience
                )
                .padding(12)
                .background(SparqTheme.surfaceMuted(colorScheme))
                .clipShape(RoundedRectangle(cornerRadius: 10))

                Button {
                    Task { await viewModel.markLookingForPartner(event, note: partnerNote, experience: experience) }
                } label: {
                    Text(event.matchingKind.optInButton)
                }
                .buttonStyle(SparqPrimaryButtonStyle())
                .disabled(partnerNote.isEmpty)
            } else {
                Text(event.matchingKind.seekersSectionTitle)
                    .font(SparqFont.captionMedium())
                    .foregroundStyle(SparqTheme.free)

                ForEach(event.partnerProfiles) { profile in
                    partnerRow(profile)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func partnerRow(_ profile: PartnerSeekingProfile) -> some View {
        HStack(alignment: .top, spacing: 12) {
            FriendAvatarView(name: profile.displayName, friendId: profile.studentId, size: 40)
            VStack(alignment: .leading, spacing: 4) {
                Text("\(profile.displayName), \(profile.year)")
                    .font(SparqFont.secondary().weight(.medium))
                Text(profile.lookingNote)
                    .font(SparqFont.caption())
                Text(profile.experienceNote)
                    .font(SparqFont.caption())
                    .foregroundStyle(SparqTheme.muted)
            }
            Spacer(minLength: 0)
        }
    }
}
