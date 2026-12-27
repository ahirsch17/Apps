import SwiftUI

/// Shown before a lesson in a language iPhone can't hear on its own. It says why a key is needed,
/// and the learner opts in to sending their speech to OpenAI. Nothing is sent until they do.
struct CloudSpeechSetupSheet: View {
    @EnvironmentObject private var settings: SettingsStore
    let language: Language
    var onReady: () -> Void
    var onCancel: () -> Void

    @State private var keyDraft = ""
    @State private var agree = AIDataConsent.isGranted
    @State private var showKey = false

    private var hasKey: Bool { settings.hasAPIKey || !keyDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    private var ready: Bool { hasKey && agree }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("\(language.displayName) needs one more step")
                    .font(Parla.display(26))
                    .foregroundStyle(Parla.ink)

                Text("iPhone can’t listen to \(language.displayName) on its own, and every lesson is spoken. So Parla sends what you say in \(language.displayName), and nothing else, to OpenAI, which turns it into text so Parla can check it. The other languages stay on your phone.")
                    .font(Parla.ui(15))
                    .foregroundStyle(Parla.muted)
                    .lineSpacing(3)

                VStack(alignment: .leading, spacing: 6) {
                    Label("Your own OpenAI key", systemImage: "key.fill")
                        .font(Parla.uiBold(15))
                        .foregroundStyle(Parla.ink)
                    Text("OpenAI bills your account for the speech, about a cent or two per minute at current prices. Parla charges nothing. The key stays in your iPhone’s Keychain.")
                        .font(Parla.ui(13))
                        .foregroundStyle(Parla.muted)
                }

                if settings.hasAPIKey {
                    Label("Key saved", systemImage: "checkmark.circle.fill")
                        .font(Parla.ui(15))
                        .foregroundStyle(Parla.success)
                } else {
                    HStack {
                        Group {
                            if showKey { TextField("sk-…", text: $keyDraft) } else { SecureField("sk-…", text: $keyDraft) }
                        }
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .font(.system(size: 15, design: .monospaced))
                        Button { showKey.toggle() } label: {
                            Image(systemName: showKey ? "eye.slash" : "eye").foregroundStyle(Parla.muted)
                        }
                        .accessibilityLabel(showKey ? "Hide key" : "Show key")
                    }
                    .padding(12)
                    .background(Parla.canvas)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    Link("Get a key at platform.openai.com", destination: URL(string: "https://platform.openai.com/api-keys")!)
                        .font(Parla.ui(14))
                }

                Toggle(isOn: $agree) {
                    Text("Send my \(language.displayName) speech to OpenAI to be turned into text. Off until I turn it on.")
                        .font(Parla.ui(14))
                        .foregroundStyle(Parla.ink)
                }
                .tint(Parla.accent)

                Text("The characters\u{2019} voices are made on your iPhone. Nothing about them goes to OpenAI.")
                    .font(Parla.ui(13))
                    .foregroundStyle(Parla.faint)

                if let error = settings.keychainError {
                    Text("Couldn’t save key: \(error)")
                        .font(Parla.ui(14))
                        .foregroundStyle(Parla.danger)
                }

                Button("Save and start") {
                    let trimmed = keyDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmed.isEmpty { settings.apiKey = trimmed }
                    AIDataConsent.set(agree)
                    if CloudSpeech.isReady { onReady() }
                }
                .buttonStyle(PrimaryButton())
                .disabled(!ready)

                Button("Not now", action: onCancel)
                    .font(Parla.ui(15))
                    .foregroundStyle(Parla.muted)
                    .buttonStyle(QuietButton())
                    .frame(maxWidth: .infinity)
            }
            .padding(24)
        }
        .background(Parla.surface)
        .presentationDetents([.large])
    }
}
