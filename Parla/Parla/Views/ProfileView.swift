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
    @State private var editingDetails = false
    @State private var showLanguages = false
    @State private var confirmErase = false
    @State private var confirmConsent = false

    private var chapter: StoryChapter? { settings.storyChapter }

    var body: some View {
        Group {
            ScrollView {
                VStack(alignment: .leading, spacing: 36) {
                    switch mode {
                    case .me:
                        habitCard
                        detailsCard
                        guideCard
                    case .settings:
                        preferencesCard
                        privacyCard
                        eraseCard
                    }
                }
                .padding(.horizontal, Parla.gutter)
                .padding(.top, 16)
                .padding(.bottom, 40)
            }
            .background(Parla.bg.ignoresSafeArea())
            .navigationTitle(mode == .me ? "Me" : "Settings")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                keyDraft = settings.apiKey
                aiConsent = AIDataConsent.isGranted
                showFreeTalk = openAI || settings.hasAPIKey
            }
            .sheet(isPresented: $showLanguages) {
                LanguageSwitcher().environmentObject(settings)
            }
            .sheet(isPresented: $editingDetails) {
                PlayerDetailsView(header: nil, onDone: { editingDetails = false })
                    .environmentObject(settings)
                    .padding(.top, 16)
                    .background(Parla.canvas)
            }
            .fullScreenCover(isPresented: $editingLook) {
                LookPickerView()
                    .environmentObject(settings)
            }
        }
    }

    private var habitCard: some View {
        VStack(spacing: 12) {
            Button { editingLook = true } label: {
                CharacterBust(spec: settings.playerLook, expression: .happy)
                    .frame(width: 112, height: 112)
                    .background(Parla.wash)
                    .clipShape(Circle())
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: "pencil")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Parla.ink)
                            .frame(width: 32, height: 32)
                            .background(Parla.surface, in: Circle())
                            .overlay(Circle().strokeBorder(Parla.canvas, lineWidth: 2))
                    }
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Edit look")
            Text(settings.playerName.isEmpty ? "You" : settings.playerName)
                .font(Parla.phrase(settings.playerName, 32))
                .foregroundStyle(Parla.ink)
            Text("\(settings.streakLabel)  ·  Confidence \(settings.confidence)")
                .font(Parla.ui(15))
                .foregroundStyle(Parla.muted)
        }
        .frame(maxWidth: .infinity)
        .multilineTextAlignment(.center)
    }

    private var detailsCard: some View {
        VStack(spacing: 0) {
            Button { editingDetails = true } label: {
                PlainRow(title: "About you", value: "\(settings.playerAge) · \(settings.playerHometown)")
            }
            .accessibilityHint("Edit details")
            Hairline()
            Button { showLanguages = true } label: {
                PlainRow(title: "Your languages", value: settings.myLanguages.map(\.displayName).joined(separator: ", "))
            }
            Hairline()
            Button { editingLook = true } label: {
                PlainRow(title: "Your character", value: settings.playerAvatar.gender.label)
            }
        }
        .buttonStyle(.plain)
    }

    private var guideCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 16) {
                TutorMark(
                    name: settings.character.name,
                    size: 60,
                    assetName: chapter?.characterAsset ?? settings.character.assetName(for: settings.relationshipStage),
                    stage: settings.relationshipStage
                )
                VStack(alignment: .leading, spacing: 4) {
                    Text(settings.character.name)
                        .font(Parla.display(22))
                        .foregroundStyle(Parla.ink)
                    Text(settings.relationshipLabel)
                        .font(Parla.ui(14))
                        .foregroundStyle(Parla.muted)
                }
            }
            ProgressMeter(
                done: settings.passedScenes.count,
                total: max(SpeakPath.topics(for: settings.language).count, 1),
                label: "Places unlocked"
            )
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .parlaCard()
    }

    private var preferencesCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { showLanguages = true } label: {
                PlainRow(title: "Languages", value: settings.myLanguages.map(\.flag).joined(separator: " "))
            }
            .buttonStyle(.plain)
            .accessibilityValue(settings.myLanguages.map(\.displayName).joined(separator: ", "))
            Hairline()
            VoiceStatusRow(language: settings.language)
                .padding(.vertical, 18)
            Hairline()
            keyCard
        }
    }

    private var keyCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { showFreeTalk.toggle() }
            } label: {
                PlainRow(title: "AI conversations", value: aiStatus, trailing: showFreeTalk ? "chevron.up" : "chevron.down")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("AI conversations (optional)")
            .accessibilityValue(aiStatus)

            if showFreeTalk {
                freeTalkSetup
                    .padding(.vertical, 12)
                    .transition(.opacity)
            }
        }
    }

    private var aiStatus: String {
        if !settings.hasAPIKey { return "Optional" }
        return aiConsent ? "On" : "Off"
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
            .background(Parla.wash)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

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
        VStack(alignment: .leading, spacing: 0) {
            Text("Help and legal")
                .font(Parla.display(20))
                .foregroundStyle(Parla.ink)
                .padding(.bottom, 6)
                .accessibilityAddTraits(.isHeader)
            NavigationLink {
                LegalIndexView()
            } label: {
                PlainRow(title: "Privacy, terms and licenses")
            }
            .buttonStyle(.plain)
            Hairline()
            Link(destination: URL(string: LegalInfo.supportURL)!) {
                PlainRow(title: "Support", trailing: "arrow.up.right")
            }
            Hairline()
            Link(destination: URL(string: "mailto:\(LegalInfo.supportEmail)")!) {
                PlainRow(title: "Email us", trailing: "arrow.up.right")
            }
            .accessibilityValue(LegalInfo.supportEmail)
            Text("Your progress stays on this iPhone.")
                .font(Parla.ui(13))
                .foregroundStyle(Parla.muted)
                .padding(.top, 8)
        }
    }

    private var eraseCard: some View {
        Button("Erase all my data", role: .destructive) {
            confirmErase = true
        }
        .font(Parla.caption(15))
        .foregroundStyle(Parla.danger)
        .buttonStyle(QuietButton(alignment: .leading))
        .confirmationDialog("Erase everything in Parla?", isPresented: $confirmErase, titleVisibility: .visible) {
            Button("Erase all my data", role: .destructive) { settings.eraseEverything() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This removes your progress, details, settings, downloaded voices and OpenAI key from this iPhone. It can't be undone. Your OpenAI account and any data already sent to OpenAI are not affected.")
        }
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
