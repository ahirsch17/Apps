import SwiftUI
import UIKit

/// Lines you've learned, one at a time: read the English, say it out loud.
struct ReviewView: View {
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var phrasebook: PhrasebookStore
    @StateObject private var speech = SpeechRecognitionService()
    @StateObject private var tts = SpeechSynthesisService()
    @Environment(\.scenePhase) private var scenePhase
    /// Called with what the session paid.
    var onDone: (Int) -> Void

    private enum Mood { case asking, right, showing }

    @State private var deck: [SavedPhrase] = []
    @State private var index = 0
    @State private var results: [Bool] = []
    @State private var mood: Mood = .asking
    @State private var listening = false
    @State private var typing = false
    @State private var typed = ""
    @State private var blanks = 0
    @State private var tries = 0
    @State private var earned: Int?
    @State private var step = 0
    @FocusState private var typingFocused: Bool

    private var lang: Language { settings.language }
    private var card: SavedPhrase? { deck.indices.contains(index) ? deck[index] : nil }
    private var landed: Int { results.filter { $0 }.count }

    var body: some View {
        ZStack {
            SceneBackdrop(sceneKey: "scene_terrace").ignoresSafeArea()
            VStack(spacing: 0) {
                topBar
                Spacer(minLength: 8)
                TalkingCharacter(spec: Cast.guide(for: lang, stage: settings.relationshipStage), expression: face, speaking: tts.isSpeaking)
                    .frame(maxHeight: 340)
                if earned == nil { questionCard } else { doneCard }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
        .task { await begin() }
        .onChange(of: speech.transcript) { _, text in
            // Take a right answer the moment it's heard.
            guard listening, mood != .right, let card, passes(text, card) else { return }
            speech.commitUtterance()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { hush() } else if earned == nil, card != nil, !typing, mood != .right { listen() }
        }
        .onDisappear {
            hush()
            speech.onUtteranceComplete = nil
            speech.onListenFailed = nil
        }
    }

    private var face: Expression {
        if earned != nil { return landed * 2 >= results.count ? .laugh : .happy }
        switch mood {
        case .asking: return .happy
        case .right: return .laugh
        case .showing: return .thinking
        }
    }

    // MARK: Pieces

    private var topBar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 5) {
                ForEach(deck.indices, id: \.self) { i in
                    Capsule()
                        .fill(results.indices.contains(i) ? (results[i] ? Parla.successOnDark : Parla.turnOnDark) : .white.opacity(0.3))
                        .frame(height: 6)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("\(results.count) of \(deck.count) done")
            Button { finishEarly() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(.black.opacity(0.32), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close")
        }
        .padding(.top, 8)
    }

    private var questionCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let card {
                Text(card.prompt)
                    .font(Parla.display(28))
                    .foregroundStyle(Parla.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if mood != .asking {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(card.phrase)
                            .font(Parla.uiBold(22))
                            .foregroundStyle(mood == .right ? Parla.success : Parla.turn)
                        ReadingText(line: card.phrase, language: lang, onPhoto: false)
                        if !card.note.isEmpty {
                            Text(card.note).font(Parla.ui(15)).foregroundStyle(Parla.muted)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                if typing { typeRow } else { micRow }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Parla.surface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .animation(.easeOut(duration: 0.2), value: mood)
        .animation(.easeOut(duration: 0.2), value: index)
    }

    private var micRow: some View {
        HStack(spacing: 12) {
            Image(systemName: mood == .right ? "checkmark" : tts.isSpeaking ? "speaker.wave.2.fill" : "mic.fill")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 58, height: 58)
                .background(mood == .right ? Parla.success : listening ? Parla.turn : Parla.faint, in: Circle())
                .scaleEffect(listening && !speech.transcript.isEmpty ? 1.08 : 1)
                .animation(.spring(response: 0.3, dampingFraction: 0.5), value: speech.transcript)
                .accessibilityHidden(true)
            Text(micText)
                .font(Parla.uiBold(17))
                .foregroundStyle(Parla.ink)
                .lineLimit(2)
            Spacer(minLength: 0)
            if mood == .asking {
                iconButton("keyboard", "Type instead") { useKeyboard() }
                iconButton("eye", "Show me") { reveal() }
            } else if mood == .showing {
                iconButton("forward.fill", "Next") { settle(false) }
            }
        }
        .frame(minHeight: 58)
    }

    private var micText: String {
        if mood == .right { return "Got it" }
        if tts.isSpeaking { return "Listen" }
        if listening { return speech.transcript.isEmpty ? (mood == .showing ? "Now you" : "Say it") : speech.transcript }
        return "One second"
    }

    private var typeRow: some View {
        HStack(spacing: 10) {
            TextField("In \(lang.displayName)", text: $typed)
                .font(Parla.ui(18))
                .foregroundStyle(Parla.ink)
                .autocorrectionDisabled()
                .focused($typingFocused)
                .submitLabel(.done)
                .onSubmit { checkTyped() }
                .padding(.horizontal, 14)
                .frame(minHeight: 50)
                .background(Parla.canvas, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            if mood == .asking { iconButton("eye", "Show me") { reveal() } }
            if mood == .showing { iconButton("forward.fill", "Next") { settle(false) } }
        }
    }

    private func iconButton(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Parla.accent)
                .frame(width: 48, height: 48)
                .background(Parla.accentSoft, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private var doneCard: some View {
        VStack(spacing: 14) {
            Text("\(landed) of \(results.count)")
                .font(Parla.display(46))
                .foregroundStyle(Parla.success)
            Text(landed == results.count ? "All still yours." : "The rest come back in ten minutes.")
                .font(Parla.ui(17))
                .foregroundStyle(Parla.muted)
            Button(earned.map { $0 > 0 ? "Take \(Money.label($0))" : "Done" } ?? "Done") { onDone(earned ?? 0) }
                .buttonStyle(PrimaryButton(tint: Parla.success))
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .background(Parla.surface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    // MARK: Flow

    private func begin() async {
        guard deck.isEmpty else { return }
        deck = phrasebook.dueDeck(for: lang, limit: 10)
        guard !deck.isEmpty else { onDone(0); return }
        #if DEBUG
        if DebugLaunch.phase != nil { listening = true; return }
        #endif
        if lang.needsCloudSpeech && !CloudSpeech.isReady {
            typing = true
        } else {
            await speech.requestPermissions(for: lang)
            speech.prepare(for: lang)
            if !speech.isAuthorized { typing = true }
        }
        ask()
    }

    private func ask() {
        hush()
        mood = .asking
        blanks = 0
        tries = 0
        typed = ""
        if typing { typingFocused = true } else { listen() }
    }

    private func listen() {
        guard !listening, !typing, let card else { return }
        let id = step
        speech.transcript = ""
        speech.onUtteranceComplete = { text in
            Task { @MainActor in
                guard id == step else { return }
                listening = false
                answer(text)
            }
        }
        speech.onListenFailed = { _ in
            Task { @MainActor in
                guard id == step else { return }
                listening = false
                answer("")
            }
        }
        Task { @MainActor in
            do {
                try await speech.startListening(style: .drill, hints: [spoken(card.phrase)])
                guard id == step else { speech.stopListening(cancel: true, releaseSession: false); return }
                listening = true
            } catch {
                guard id == step else { return }
                typing = true
                typingFocused = true
            }
        }
    }

    private func answer(_ text: String) {
        guard mood != .right, let card else { return }
        if passes(text, card) {
            settle(mood == .asking)
        } else if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            blanks += 1
            if blanks >= 2 { mood == .asking ? reveal() : settle(false) } else { again() }
        } else if mood == .asking {
            reveal()
        } else {
            tries += 1
            if tries >= 2 { settle(false) } else { reveal() }
        }
    }

    private func again() {
        let id = step
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 300_000_000)
            if id == step { listen() }
        }
    }

    /// Shows the line, says it, then listens for you to say it back.
    private func reveal() {
        guard let card else { return }
        hush()
        mood = .showing
        blanks = 0
        typed = ""
        let id = step
        tts.speak(spoken(card.phrase), language: lang, slow: tries > 0, pace: settings.relationshipStage) {
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 250_000_000)
                if id == step { listen() }
            }
        }
    }

    /// Moves on. Only a line you got without help counts as remembered.
    private func settle(_ remembered: Bool) {
        guard let card, results.count == index else { return }
        hush()
        let id = step
        phrasebook.record(card.id, remembered: remembered)
        withAnimation { results.append(remembered) }
        mood = remembered ? .right : mood
        UINotificationFeedbackGenerator().notificationOccurred(remembered ? .success : .warning)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: remembered ? 900_000_000 : 350_000_000)
            guard id == step else { return }
            if index + 1 < deck.count { index += 1; ask() } else { finish() }
        }
    }

    private func checkTyped() {
        let text = typed
        guard !text.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        answer(text)
        typingFocused = true
    }

    private func useKeyboard() {
        hush()
        typing = true
        typingFocused = true
    }

    private func finish() {
        hush()
        typingFocused = false
        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) { earned = settings.collectReview(landed: landed) }
    }

    private func finishEarly() {
        if earned == nil, landed > 0 { finish() } else { hush(); onDone(earned ?? 0) }
    }

    private func hush() {
        step += 1
        listening = false
        speech.stopListening(cancel: true, releaseSession: false)
        tts.stop(invokeFinish: false)
    }

    private func spoken(_ line: String) -> String { SpeechGrade.forSpeaker(line, language: lang) }

    private func passes(_ text: String, _ card: SavedPhrase) -> Bool {
        SpeechGrade.credits(text, line: card.phrase, language: lang)
    }
}
