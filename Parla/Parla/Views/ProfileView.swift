import SwiftUI
import UIKit

/// "Me" is your look, streak and guide. "Settings" is language, level, key and help.
struct ProfileView: View {
    enum Mode { case me, settings }
    var mode: Mode = .me
    var openAI = false

    @EnvironmentObject private var settings: SettingsStore
    @State private var keyDraft = ""
    @State private var aiConsent = AIDataConsent.isGranted
    @State private var showKey = false
    @State private var saved = false
    @State private var showFreeTalk = false
    @State private var editingLook = false
    @State private var confirmErase = false
    @State private var confirmConsent = false

    private var chapter: StoryChapter? { settings.storyChapter }

    var body: some View {
        Group {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    switch mode {
                    case .me:
                        habitCard
                        guideCard
                    case .settings:
                        preferencesCard
                        keyCard
                        privacyCard
                        eraseCard
                    }
                }
                .padding(20)
                .padding(.bottom, 28)
            }
            .background(Parla.bg.ignoresSafeArea())
            .navigationTitle(mode == .me ? "Me" : "Settings")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                keyDraft = settings.apiKey
                aiConsent = AIDataConsent.isGranted
                showFreeTalk = openAI || settings.hasAPIKey
            }
            .fullScreenCover(isPresented: $editingLook) {
                LookPickerView()
                    .environmentObject(settings)
            }
        }
    }

    private var habitCard: some View {
        HStack(spacing: 14) {
            CharacterBust(spec: settings.playerLook, expression: .happy)
                .frame(width: 56, height: 56)
                .background(Parla.accentSoft)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.white, lineWidth: 2))
            VStack(alignment: .leading, spacing: 2) {
                Text(settings.streakLabel)
                    .font(Parla.uiBold(16))
                    .foregroundStyle(Parla.ink)
                Text("Confidence \(settings.confidence)")
                    .font(Parla.ui(14))
                    .foregroundStyle(Parla.accent)
                Button("Edit look") { editingLook = true }
                    .font(Parla.uiBold(14))
                    .foregroundStyle(Parla.accent)
                    .buttonStyle(QuietButton(alignment: .leading))
            }
            Spacer()
        }
        .padding(16)
        .background(Parla.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var guideCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                TutorMark(
                    name: settings.character.name,
                    size: 64,
                    assetName: chapter?.characterAsset ?? settings.character.assetName(for: settings.relationshipStage),
                    stage: settings.relationshipStage
                )
                VStack(alignment: .leading, spacing: 4) {
                    Text(settings.character.name)
                        .font(Parla.uiBold(18))
                        .foregroundStyle(Parla.ink)
                    Text(settings.relationshipLabel)
                        .font(Parla.ui(14))
                        .foregroundStyle(Parla.accent)
                    Text(settings.character.vibe)
                        .font(Parla.ui(13))
                        .foregroundStyle(Parla.muted)
                }
            }

            ProgressMeter(
                done: settings.passedScenes.count,
                total: max(SpeakPath.topics(for: settings.language).count, 1),
                label: "Places unlocked"
            )
        }
        .padding(16)
        .background(Parla.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var preferencesCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            labeledPicker("Language") {
                Picker("Language", selection: $settings.language) {
                    ForEach(Language.offered.filter { $0.canListen || $0 == settings.language }) { Text("\($0.flag) \($0.displayName)").tag($0) }
                }
                .pickerStyle(.menu)
            }

            Divider()
                .padding(.vertical, 8)

            VoiceStatusRow(language: settings.language)
        }
        .padding(16)
        .background(Parla.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var keyCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { showFreeTalk.toggle() }
            } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("AI conversations (optional)")
                            .font(Parla.uiBold(17))
                            .foregroundStyle(Parla.ink)
                        Text(aiStatus)
                            .font(Parla.ui(13))
                            .foregroundStyle(settings.hasAPIKey && aiConsent ? Parla.success : Parla.muted)
                    }
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Parla.faint)
                        .rotationEffect(.degrees(showFreeTalk ? 180 : 0))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if showFreeTalk {
                freeTalkSetup
                    .transition(.opacity)
            }
        }
        .padding(16)
        .background(Parla.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var aiStatus: String {
        if !settings.hasAPIKey { return "Uses your own OpenAI key. Lessons don't need this." }
        return aiConsent ? "On. Chat and Talk use OpenAI." : "Off. Turn on sharing with OpenAI to use it."
    }

    /// Chat, Talk and coaching use the learner's own OpenAI key. Kept folded away, since lessons never need it.
    private var freeTalkSetup: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Chat and Talk let you have open-ended conversations with an AI version of \(settings.character.name). They need your own OpenAI API key. OpenAI bills your account for what you use, and Parla charges nothing. AI replies can be wrong.")
                .font(Parla.ui(14))
                .foregroundStyle(Parla.muted)

            HStack {
                Group {
                    if showKey {
                        TextField("Paste your OpenAI key", text: $keyDraft)
                    } else {
                        SecureField("Paste your OpenAI key", text: $keyDraft)
                    }
                }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .font(.system(size: 15, design: .monospaced))

                Button { showKey.toggle() } label: {
                    Image(systemName: showKey ? "eye.slash" : "eye")
                        .foregroundStyle(Parla.muted)
                }
                .buttonStyle(QuietButton())
                .accessibilityLabel(showKey ? "Hide key" : "Show key")
            }
            .padding(12)
            .background(Parla.canvas)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            HStack(spacing: 16) {
                Button("Save key") {
                    settings.apiKey = keyDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                    saved = true
                    if !aiConsent && settings.keychainError == nil { confirmConsent = true }
                }
                .buttonStyle(PrimaryButton())
                .disabled(keyDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                if settings.hasAPIKey {
                    Button("Remove", role: .destructive) {
                        settings.apiKey = ""
                        aiConsent = false
                        keyDraft = ""
                        saved = false
                    }
                    .font(Parla.ui(15))
                    .foregroundStyle(Parla.danger)
                    .buttonStyle(QuietButton())
                }
            }

            if let keychainError = settings.keychainError {
                Text(keychainError)
                    .font(Parla.ui(14))
                    .foregroundStyle(Parla.danger)
            }

            Link("Get a key", destination: URL(string: "https://platform.openai.com/api-keys")!)
                .font(Parla.ui(14))

            Toggle(isOn: Binding(
                get: { aiConsent },
                set: { wanted in
                    if wanted { confirmConsent = true } else { setConsent(false) }
                }
            )) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Share with OpenAI")
                        .font(Parla.ui(15))
                        .foregroundStyle(Parla.ink)
                    Text(settings.hasAPIKey ? "Needed for AI conversations. You can turn this off at any time." : "Save a key first.")
                        .font(Parla.ui(13))
                        .foregroundStyle(Parla.muted)
                }
            }
            .disabled(!settings.hasAPIKey)
            .accessibilityHint("Off by default. Needed for Chat and Talk replies.")
            .tint(Parla.accent)

            if aiConsent {
                Text(AIDataConsent.disclosure)
                    .font(Parla.ui(13))
                    .foregroundStyle(Parla.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if settings.hasAPIKey {
                VStack(alignment: .leading, spacing: 4) {
                    labeledPicker("Difficulty") {
                        Picker("Difficulty", selection: $settings.level) {
                            ForEach(ConversationLevel.allCases) { Text($0.title).tag($0) }
                        }
                        .pickerStyle(.menu)
                    }
                    Text(settings.level.blurb)
                        .font(Parla.ui(13))
                        .foregroundStyle(Parla.muted)
                    labeledPicker("Topic") {
                        Picker("Topic", selection: $settings.topic) {
                            ForEach(ConversationTopic.allCases) { Text($0.title).tag($0) }
                        }
                        .pickerStyle(.menu)
                    }
                    labeledPicker("Explain in") {
                        Picker("Explain in", selection: $settings.nativeLanguage) {
                            ForEach(NativeLanguage.allCases.filter { $0 != .other || settings.nativeLanguage == .other }) {
                                Text("\($0.flag) \($0.name)").tag($0)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    Toggle("Speak replies in Chat", isOn: $settings.autoSpeak)
                        .font(Parla.ui(15))
                        .tint(Parla.accent)
                        .padding(.top, 8)
                }
            }
        }
        .alert("Share with OpenAI?", isPresented: $confirmConsent) {
            Button("Allow") { setConsent(true) }
            Button("Not now", role: .cancel) {}
        } message: {
            Text(AIDataConsent.disclosure)
        }
    }

    private func setConsent(_ granted: Bool) {
        AIDataConsent.set(granted)
        aiConsent = granted
        settings.objectWillChange.send()
    }

    private var privacyCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Help and legal")
                .font(Parla.uiBold(17))
                .foregroundStyle(Parla.ink)
                .padding(.bottom, 6)
            NavigationLink {
                LegalIndexView()
            } label: {
                linkRow("Privacy, terms and licenses", icon: "chevron.right")
            }
            .buttonStyle(.plain)
            Link(destination: URL(string: LegalInfo.privacyURL)!) {
                linkRow("Privacy policy online", icon: "arrow.up.right")
            }
            Link(destination: URL(string: LegalInfo.supportURL)!) {
                linkRow("Support", icon: "arrow.up.right")
            }
            Link(destination: URL(string: "mailto:\(LegalInfo.supportEmail)")!) {
                linkRow("Email \(LegalInfo.supportEmail)", icon: "envelope")
            }
            Text("Your progress stays on this iPhone. Nothing goes to OpenAI unless you turn on sharing.")
                .font(Parla.ui(13))
                .foregroundStyle(Parla.muted)
                .padding(.top, 6)
        }
        .padding(16)
        .background(Parla.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func linkRow(_ title: String, icon: String) -> some View {
        HStack {
            Text(title)
                .font(Parla.ui(15))
                .foregroundStyle(Parla.ink)
                .multilineTextAlignment(.leading)
            Spacer()
            Image(systemName: icon)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Parla.faint)
                .accessibilityHidden(true)
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    private var eraseCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your data")
                .font(Parla.uiBold(17))
                .foregroundStyle(Parla.ink)
            Text("Removes your progress, details, settings, downloaded voices and OpenAI key from this iPhone. It can't be undone.")
                .font(Parla.ui(13))
                .foregroundStyle(Parla.muted)
            Button("Erase all my data", role: .destructive) {
                confirmErase = true
            }
            .font(Parla.uiBold(15))
            .foregroundStyle(Parla.danger)
            .buttonStyle(QuietButton(alignment: .leading))
            .confirmationDialog("Erase everything in Parla?", isPresented: $confirmErase, titleVisibility: .visible) {
                Button("Erase all my data", role: .destructive) { settings.eraseEverything() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This removes everything Parla keeps on this iPhone. Your OpenAI account and any data already sent to OpenAI are not affected.")
            }
        }
        .padding(16)
        .background(Parla.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func labeledPicker<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        // Side by side when both fit on one line, stacked when they don't.
        ViewThatFits(in: .horizontal) {
            HStack {
                Text(title).font(Parla.ui(17)).foregroundStyle(Parla.ink).lineLimit(1)
                Spacer()
                content().fixedSize()
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(Parla.ui(17)).foregroundStyle(Parla.ink)
                content().fixedSize()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: 44)
    }
}
