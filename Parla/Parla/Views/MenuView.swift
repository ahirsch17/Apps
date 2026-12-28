import SwiftUI

/// Everything besides the next conversation and your room lives behind one menu.
enum MenuDestination: String, Hashable {
    case place, journey, talk, me, settings, ai
}

/// The one sheet that opens from your place. It starts on the menu and pushes from there.
struct MenuSheet: View {
    let onDone: () -> Void
    let start: [MenuDestination]
    @State private var path: [MenuDestination] = []

    init(start: [MenuDestination] = [], onDone: @escaping () -> Void) {
        self.onDone = onDone
        self.start = start
        _path = State(initialValue: start)
    }

    var body: some View {
        NavigationStack(path: $path) {
            MenuHome()
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done", action: onDone)
                            .font(Parla.uiBold(16))
                    }
                }
                .navigationDestination(for: MenuDestination.self) { destination in
                    switch destination {
                    case .place: HomeView()
                    case .journey: PathOverviewView(compact: true)
                    case .talk: TalkMenuView(onDone: onDone)
                    case .me: ProfileView(mode: .me)
                    case .settings: ProfileView(mode: .settings)
                    case .ai: ProfileView(mode: .settings, openAI: true)
                    }
                }
        }
    }
}

private struct MenuHome: View {
    @EnvironmentObject private var settings: SettingsStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                header
                VStack(spacing: 0) {
                door(.journey, icon: "map.fill", title: "Journey", subtitle: journeyLine)
                Divider().padding(.leading, 56)
                door(.talk, icon: "bubble.left.and.bubble.right.fill", title: "Talk freely", subtitle: talkLine)
                Divider().padding(.leading, 56)
                door(.me, icon: "person.fill", title: "Me", subtitle: meLine)
                Divider().padding(.leading, 56)
                door(.settings, icon: "gearshape.fill", title: "Settings", subtitle: settingsLine)
                }
                .background(Parla.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .padding(20)
            .padding(.bottom, 28)
        }
        .background(Parla.bg.ignoresSafeArea())
        .navigationTitle("Menu")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        HStack(spacing: 14) {
            CharacterBust(spec: settings.playerLook, expression: .happy)
                .frame(width: 60, height: 60)
                .background(Parla.accentSoft)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.white, lineWidth: 2))
            VStack(alignment: .leading, spacing: 2) {
                Text(settings.playerName.isEmpty ? "You" : settings.playerName)
                    .font(Parla.display(22))
                    .foregroundStyle(Parla.ink)
                Text(settings.streakLabel)
                    .font(Parla.ui(14))
                    .foregroundStyle(Parla.muted)
            }
            Spacer()
        }
        .padding(.bottom, 4)
    }

    private func door(_ destination: MenuDestination, icon: String, title: String, subtitle: String) -> some View {
        NavigationLink(value: destination) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                .accessibilityHidden(true)
                    .font(.system(size: 20))
                    .foregroundStyle(Parla.accent)
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(Parla.uiBold(17))
                        .foregroundStyle(Parla.ink)
                    Text(subtitle)
                        .font(Parla.ui(14))
                        .foregroundStyle(Parla.muted)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Parla.faint)
            }
            .padding(14)
            .frame(minHeight: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var journeyLine: String {
        settings.currentChapter.map { "Next: \($0.title)" } ?? "Every chapter is done"
    }

    private var talkLine: String {
        if settings.freeTalkUnlocked { return settings.canUseAI ? "Chat, Talk and Deep talk" : "Optional AI conversations" }
        let left = max(SpeakPath.scenesBeforeFreeTalk - settings.passedScenes.count, 0)
        return "Opens after \(left) more conversation\(left == 1 ? "" : "s")"
    }

    private var meLine: String {
        "Your look and streak"
    }

    private var settingsLine: String {
        "Language, voice and help"
    }
}

/// Chat, Talk and Deep talk in one place, each saying clearly what it needs.
struct TalkMenuView: View {
    @EnvironmentObject private var settings: SettingsStore
    var onDone: () -> Void = {}
    @State private var showAISettings = false

    private enum Access {
        case ready
        case needsKey
        case needsConsent
        case locked(String)
    }

    @State private var consent = AIDataConsent.isGranted

    private var keyAccess: Access {
        if !settings.hasAPIKey { return .needsKey }
        return consent ? .ready : .needsConsent
    }

    private var freeAccess: Access {
        if !settings.freeTalkUnlocked {
            let left = max(SpeakPath.scenesBeforeFreeTalk - settings.passedScenes.count, 0)
            return .locked("Opens after \(left) more conversation\(left == 1 ? "" : "s")")
        }
        return keyAccess
    }

    private var deepAccess: Access {
        if !settings.deepUnlocked {
            let topics = SpeakPath.topics(for: settings.language)
            let passed = topics.filter { settings.passedScenes.contains($0.id) }.count
            return .locked("Opens when every topic is passed: \(passed) of \(topics.count)")
        }
        return keyAccess
    }

    private var ratedCount: Int {
        DeepLibrary.topics.filter { settings.deep.ratings[settings.deepKey($0.id)] != nil }.count
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Optional AI conversations with \(settings.character.name). These use your own OpenAI key. Every lesson works without one.")
                    .font(Parla.ui(14))
                    .foregroundStyle(Parla.muted)
                    .fixedSize(horizontal: false, vertical: true)

                row(icon: "text.bubble.fill", title: "Chat", subtitle: "One line at a time", access: freeAccess) {
                    TextHomeView(onNeedKey: { showAISettings = true })
                }
                row(icon: "waveform", title: "Talk", subtitle: "Hands-free conversation", access: freeAccess) {
                    CallHomeView(onNeedKey: { showAISettings = true })
                }
                row(icon: "brain.head.profile", title: "Deep talk", subtitle: "Big questions, \(ratedCount) of \(DeepLibrary.topics.count) rated", access: deepAccess) {
                    DeepTalkView(onNeedKey: { showAISettings = true })
                }

                if !settings.hasAPIKey || !consent {
                    Button("Back to my lessons", action: onDone)
                        .buttonStyle(PrimaryButton(filled: false))
                        .padding(.top, 8)
                } else {
                    Text("Replies are generated by AI and can be wrong. Use the flag button in a conversation to report a bad reply.")
                        .font(Parla.ui(13))
                        .foregroundStyle(Parla.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(20)
        }
        .background(Parla.bg.ignoresSafeArea())
        .navigationTitle("Talk freely")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { consent = AIDataConsent.isGranted }
        .navigationDestination(isPresented: $showAISettings) { ProfileView(mode: .settings, openAI: true) }
    }

    @ViewBuilder
    private func row<Destination: View>(icon: String, title: String, subtitle: String, access: Access, @ViewBuilder destination: @escaping () -> Destination) -> some View {
        switch access {
        case .ready:
            NavigationLink {
                destination()
            } label: {
                rowBody(icon: icon, title: title, subtitle: subtitle, trailing: "chevron.right", dim: false)
            }
            .buttonStyle(.plain)
        case .needsKey:
            NavigationLink(value: MenuDestination.ai) {
                rowBody(icon: icon, title: title, subtitle: "Needs your own OpenAI key. Tap to set up.", trailing: "chevron.right", dim: false)
            }
            .buttonStyle(.plain)
        case .needsConsent:
            NavigationLink(value: MenuDestination.ai) {
                rowBody(icon: icon, title: title, subtitle: "Turn on \u{201C}Share with OpenAI\u{201D} to use this", trailing: "hand.raised.fill", dim: false)
            }
            .buttonStyle(.plain)
        case .locked(let reason):
            rowBody(icon: icon, title: title, subtitle: reason, trailing: "lock.fill", dim: true)
        }
    }

    private func rowBody(icon: String, title: String, subtitle: String, trailing: String, dim: Bool) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .accessibilityHidden(true)
                .font(.system(size: 20))
                .foregroundStyle(Parla.accent)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Parla.uiBold(17))
                    .foregroundStyle(Parla.ink)
                Text(subtitle)
                    .font(Parla.ui(14))
                    .foregroundStyle(Parla.muted)
                    .multilineTextAlignment(.leading)
            }
            Spacer(minLength: 8)
            Image(systemName: trailing)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Parla.faint)
        }
        .padding(14)
        .background(Parla.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Parla.line, lineWidth: 1))
        .opacity(dim ? 0.7 : 1)
    }
}

/// Lets the learner flag an AI reply that was wrong, inappropriate or upsetting.
struct ReportReplyButton: View {
    @EnvironmentObject private var conversation: ConversationController
    @EnvironmentObject private var settings: SettingsStore
    @Environment(\.openURL) private var openURL
    @State private var asking = false

    var body: some View {
        Button { asking = true } label: {
            Image(systemName: "flag")
                .foregroundStyle(Parla.muted)
        }
        .accessibilityLabel("Report AI reply")
        .confirmationDialog("Report this AI reply?", isPresented: $asking, titleVisibility: .visible) {
            Button("Email a report") {
                let url = AIReport.mailURL(reply: conversation.lastReply ?? conversation.report?.summary ?? "", language: settings.language)
                conversation.discardSession()
                if let url { openURL(url) }
            }
            Button("End this conversation", role: .destructive) { conversation.discardSession() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Reporting ends this conversation. Emailing opens a draft to \(LegalInfo.supportEmail) with the reply, which you can review before sending.")
        }
    }
}

enum AIReport {
    static func mailURL(reply: String, language: Language) -> URL? {
        var parts = URLComponents()
        parts.scheme = "mailto"
        parts.path = LegalInfo.supportEmail
        parts.queryItems = [
            URLQueryItem(name: "subject", value: "Parla AI reply report"),
            URLQueryItem(name: "body", value: "Language: \(language.displayName)\n\nAI reply:\n\(reply.prefix(1500))\n\nWhat was wrong:\n")
        ]
        return parts.url
    }
}
