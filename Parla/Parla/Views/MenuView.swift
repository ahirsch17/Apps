import SwiftUI

/// Everything besides your place and work lives behind one menu.
enum MenuDestination: String, Hashable {
    case place, journey, talk, me, settings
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
                    case .talk: TalkMenuView()
                    case .me: ProfileView(mode: .me)
                    case .settings: ProfileView(mode: .settings)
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
                door(.journey, icon: "map.fill", title: "Journey", subtitle: journeyLine)
                door(.talk, icon: "bubble.left.and.bubble.right.fill", title: "Talk freely", subtitle: talkLine)
                door(.me, icon: "person.fill", title: "Me", subtitle: meLine)
                door(.settings, icon: "gearshape.fill", title: "Settings", subtitle: settingsLine)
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
                Text("\(settings.moneyLabel) · \(settings.streakLabel)")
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
                    .font(.system(size: 20))
                    .foregroundStyle(Parla.accent)
                    .frame(width: 48, height: 48)
                    .background(Parla.accentSoft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(Parla.uiBold(17))
                        .foregroundStyle(Parla.ink)
                    Text(subtitle)
                        .font(Parla.ui(13))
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
            .background(Parla.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Parla.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var journeyLine: String {
        settings.currentChapter.map { "Your story so far. Next: \($0.title)" } ?? "Every chapter is done"
    }

    private var talkLine: String {
        if settings.freeTalkUnlocked { return "Chat, Talk and Deep talk" }
        let left = max(SpeakPath.scenesBeforeFreeTalk - settings.passedScenes.count, 0)
        return "Opens after \(left) more place\(left == 1 ? "" : "s")"
    }

    private var meLine: String {
        "Your look, streak and \(settings.character.name)"
    }

    private var settingsLine: String {
        "\(settings.language.flag) \(settings.language.displayName) · level, key, help"
    }
}

/// Chat, Talk and Deep talk in one place, each saying clearly what it needs.
struct TalkMenuView: View {
    @EnvironmentObject private var settings: SettingsStore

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
            return .locked("Opens after \(left) more place\(left == 1 ? "" : "s")")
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
                Text("Talk off the script, with \(settings.character.name), using what you have learned.")
                    .font(Parla.ui(14))
                    .foregroundStyle(Parla.muted)
                    .fixedSize(horizontal: false, vertical: true)

                row(icon: "text.bubble.fill", title: "Chat", subtitle: "One line at a time", access: freeAccess) {
                    TextHomeView(onNeedKey: {})
                }
                row(icon: "waveform", title: "Talk", subtitle: "Hands-free conversation", access: freeAccess) {
                    CallHomeView(onNeedKey: {})
                }
                row(icon: "brain.head.profile", title: "Deep talk", subtitle: "Big questions, \(ratedCount) of \(DeepLibrary.topics.count) rated", access: deepAccess) {
                    DeepTalkView(onNeedKey: {})
                }
            }
            .padding(20)
        }
        .background(Parla.bg.ignoresSafeArea())
        .navigationTitle("Talk freely")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { consent = AIDataConsent.isGranted }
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
            NavigationLink(value: MenuDestination.settings) {
                rowBody(icon: icon, title: title, subtitle: "Optional. Set up Free talk in Settings", trailing: "chevron.right", dim: false)
            }
            .buttonStyle(.plain)
        case .needsConsent:
            NavigationLink(value: MenuDestination.settings) {
                rowBody(icon: icon, title: title, subtitle: "Turn on \u{201C}Send to OpenAI\u{201D} in Settings to use this", trailing: "hand.raised.fill", dim: false)
            }
            .buttonStyle(.plain)
        case .locked(let reason):
            rowBody(icon: icon, title: title, subtitle: reason, trailing: "lock.fill", dim: true)
        }
    }

    private func rowBody(icon: String, title: String, subtitle: String, trailing: String, dim: Bool) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(Parla.accent)
                .frame(width: 48, height: 48)
                .background(Parla.accentSoft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Parla.uiBold(17))
                    .foregroundStyle(Parla.ink)
                Text(subtitle)
                    .font(Parla.ui(13))
                    .foregroundStyle(Parla.muted)
                    .multilineTextAlignment(.leading)
            }
            Spacer(minLength: 8)
            Image(systemName: trailing)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Parla.faint)
        }
        .padding(14)
        .background(Parla.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Parla.line, lineWidth: 1))
        .opacity(dim ? 0.55 : 1)
    }
}
