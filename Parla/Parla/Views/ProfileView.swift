import SwiftUI
import UIKit

/// "Me" is your look, streak and guide. "Settings" is language, level, key and help.
struct ProfileView: View {
    enum Mode { case me, settings }
    var mode: Mode = .me

    @EnvironmentObject private var settings: SettingsStore
    @State private var keyDraft = ""
    @State private var aiConsent = AIDataConsent.isGranted
    @State private var showKey = false
    @State private var saved = false
    @State private var showFreeTalk = false
    @State private var editingLook = false
    @State private var confirmErase = false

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
                        howItWorks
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
                showFreeTalk = settings.hasAPIKey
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
                Text(settings.practicedToday ? "You’re still on the road today." : "One short session keeps the journey alive.")
                    .font(Parla.ui(14))
                    .foregroundStyle(Parla.muted)
                Button("Edit look") { editingLook = true }
                    .font(Parla.uiBold(14))
                    .foregroundStyle(Parla.accent)
                    .padding(.top, 2)
            }
            Spacer()
        }
        .padding(16)
        .background(Parla.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Parla.line, lineWidth: 1)
        )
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
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Parla.line, lineWidth: 1)
        )
    }

    private var preferencesCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            labeledPicker("Language") {
                Picker("Language", selection: $settings.language) {
                    ForEach(Language.allCases.filter { ($0.canListen && $0 != settings.nativeLanguage.learnable) || $0 == settings.language }) { Text("\($0.flag) \($0.displayName)").tag($0) }
                }
                .pickerStyle(.menu)
            }

            labeledPicker("I speak") {
                Picker("I speak", selection: $settings.nativeLanguage) {
                    ForEach(NativeLanguage.allCases.filter { $0.learnable != settings.language || $0 == settings.nativeLanguage }) {
                        Text("\($0.flag) \($0.name)").tag($0)
                    }
                }
                .pickerStyle(.menu)
            }

            labeledPicker("Level cap") {
                Picker("Level cap", selection: $settings.level) {
                    ForEach(ConversationLevel.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.menu)
            }

            Text(settings.level.blurb)
                .font(Parla.ui(13))
                .foregroundStyle(Parla.muted)

            labeledPicker("Topic vibe") {
                Picker("Topic vibe", selection: $settings.topic) {
                    ForEach(ConversationTopic.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.menu)
            }

            Text("Each language keeps its own journey. Free talk stays inside lines you’ve earned.")
                .font(Parla.ui(13))
                .foregroundStyle(Parla.muted)

            VoiceStatusRow(language: settings.language)
        }
        .padding(16)
        .background(Parla.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Parla.line, lineWidth: 1)
        )
    }

    private var keyCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { showFreeTalk.toggle() }
            } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Free talk (optional)")
                            .font(Parla.uiBold(17))
                            .foregroundStyle(Parla.ink)
                        Text(settings.hasAPIKey ? "On. Chat and Talk are ready." : "Lessons don't need this.")
                            .font(Parla.ui(13))
                            .foregroundStyle(settings.hasAPIKey ? Parla.success : Parla.muted)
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
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Parla.line, lineWidth: 1)
        )
    }

    /// Chat, Talk and coaching use the learner's own OpenAI key. Kept folded away, since lessons never need it.
    private var freeTalkSetup: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Talk freely with \(settings.character.name) in Chat and Talk. Needs your own OpenAI key. OpenAI bills you for what you use; Parla charges nothing.")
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
                .accessibilityLabel(showKey ? "Hide key" : "Show key")
            }
            .padding(12)
            .background(Parla.canvas)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            HStack(spacing: 16) {
                Button("Save key") {
                    settings.apiKey = keyDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                    saved = true
                }
                .buttonStyle(PrimaryButton())
                .disabled(keyDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                if settings.hasAPIKey {
                    Button("Remove", role: .destructive) {
                        settings.apiKey = ""
                        keyDraft = ""
                        saved = false
                    }
                    .font(Parla.ui(15))
                }
            }

            if let keychainError = settings.keychainError {
                Text("Couldn’t save key: \(keychainError)")
                    .font(Parla.ui(14))
                    .foregroundStyle(Parla.danger)
            }

            Link("Get a key", destination: URL(string: "https://platform.openai.com/api-keys")!)
                .font(Parla.ui(14))

            Toggle(isOn: $aiConsent) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Send to OpenAI")
                        .font(Parla.ui(15))
                        .foregroundStyle(Parla.ink)
                    Text("What you type and say in Chat and Talk, so replies can come back.")
                        .font(Parla.ui(12))
                        .foregroundStyle(Parla.muted)
                }
            }
            .accessibilityHint("Off by default. Needed for Chat and Talk replies.")
            .tint(Parla.accent)
            .onChange(of: aiConsent) { _, granted in
                AIDataConsent.set(granted)
            }

            Toggle("Speak replies in Chat", isOn: $settings.autoSpeak)
                .font(Parla.ui(15))
                .tint(Parla.accent)
        }
    }

    private var privacyCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Privacy and legal")
                .font(Parla.uiBold(17))
                .foregroundStyle(Parla.ink)
                .padding(.bottom, 6)
            NavigationLink {
                LegalIndexView()
            } label: {
                HStack {
                    Text("Privacy, terms, refunds and cookies")
                        .font(Parla.ui(15))
                        .foregroundStyle(Parla.ink)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Parla.faint)
                        .accessibilityHidden(true)
                }
                .padding(.vertical, 8)
            }
            .buttonStyle(.plain)
            Text("Parla has no accounts and no servers of ours. Everything stays on this iPhone unless you turn on sending to OpenAI.")
                .font(Parla.ui(13))
                .foregroundStyle(Parla.muted)
        }
        .padding(16)
        .background(Parla.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Parla.line, lineWidth: 1)
        )
    }

    private var eraseCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your data")
                .font(Parla.uiBold(17))
                .foregroundStyle(Parla.ink)
            Text("Erase all my data removes your progress, name, age, hometown, look, money, home, settings and OpenAI key from this iPhone. It can't be undone.")
                .font(Parla.ui(13))
                .foregroundStyle(Parla.muted)
            Button("Erase all my data", role: .destructive) {
                confirmErase = true
            }
            .font(Parla.uiBold(15))
            .foregroundStyle(Parla.danger)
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
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Parla.line, lineWidth: 1)
        )
    }

    private var howItWorks: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("How Parla works")
                .font(Parla.uiBold(17))
                .foregroundStyle(Parla.ink)
            labeled("Speak", "You live here, fullscreen with \(settings.character.name). The menu button, top right, is one step back.")
            labeled("Journey", "Where you are now. The long road stays optional.")
            labeled("Talk freely", "Optional. Chat, Talk and Deep talk open as you go.")
            labeled("My place", "Shift pay from your conversations builds up your room.")
        }
        .padding(16)
        .background(Parla.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Parla.line, lineWidth: 1)
        )
    }

    private func labeled(_ t: String, _ b: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(t).font(Parla.uiBold(15)).foregroundStyle(Parla.ink)
            Text(b).font(Parla.ui(14)).foregroundStyle(Parla.muted)
        }
    }

    private func labeledPicker<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        HStack {
            Text(title).font(Parla.ui(15)).foregroundStyle(Parla.ink)
            Spacer()
            content()
        }
    }
}
