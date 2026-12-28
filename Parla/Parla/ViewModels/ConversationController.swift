import Foundation
import UIKit

@MainActor
final class ConversationController: ObservableObject {
    enum Mode { case call, text }
    enum Phase: Equatable {
        case idle
        case connecting
        case tutorSpeaking
        case listening
        case thinking
        case report
    }

    @Published var messages: [ChatMessage] = []
    @Published var phase: Phase = .idle
    @Published var liveTranscript = ""
    @Published var error: String?
    @Published var report: CallReport?
    @Published var turnCount = 0
    /// Corrections for the learner's last turn. Call UI surfaces these without extra chrome.
    @Published var latestCorrections: [Correction] = []
    @Published var mode: Mode = .call
    /// Set while a deep talk session runs. Nil for scripted call and chat.
    @Published var deepTopic: DeepTopic?
    /// The examiner's rating after a deep talk session. Shown on the deep talk screen.
    @Published var deepResult: DeepAssessment?
    /// The examiner call failed. The transcript is kept so the learner can retry the rating.
    @Published var deepAssessFailed = false

    let speech = SpeechRecognitionService()
    let tts = SpeechSynthesisService()
    private let api = OpenAIService()
    private var settings: SettingsStore?
    private var boundLanguage: Language?

    private var callMessages: [ChatMessage] = []
    private var textMessages: [ChatMessage] = []
    private var callTurnCount = 0
    private var textTurnCount = 0
    private var handlingSpeech = false
    /// Stops a second End tap from running a second recap or rating.
    private var isReporting = false
    /// Bumped to invalidate in-flight tutor speech / listen loops (hang up, mode switch).
    private var sessionEpoch = 0
    private var turnBudget: Int { settings?.turnBudget ?? 6 }
    private let haptic = UIImpactFeedbackGenerator(style: .light)

    var character: TutorCharacter { settings?.character ?? .forLanguage(.spanish) }
    var isInCall: Bool { mode == .call && phase != .idle && phase != .report }
    /// Text tab should not yank an active call or deep talk into a new session.
    var isCallBlockingText: Bool { isInCall || deepTopic != nil }

    func bind(_ settings: SettingsStore) {
        self.settings = settings
        speech.onUtteranceComplete = { [weak self] text in
            Task { await self?.handleUserSpeech(text) }
        }
        // A new language is a new town and a new tutor, so the old chat and call don't carry over.
        if let boundLanguage, boundLanguage != settings.language {
            sessionEpoch += 1
            speech.stopListening(cancel: true)
            tts.stop(invokeFinish: true)
            clearDeep()
            callMessages = []
            textMessages = []
            callTurnCount = 0
            textTurnCount = 0
            messages = []
            turnCount = 0
            latestCorrections = []
            liveTranscript = ""
            report = nil
            error = nil
            phase = .idle
        }
        boundLanguage = settings.language
    }

    func prepareAudio() async {
        await speech.requestPermissions(for: settings?.language ?? .spanish)
        speech.prepare(for: settings?.language ?? .spanish)
        haptic.prepare()
    }

    // MARK: - Start / End

    /// Pass a topic for deep talk. A plain call always clears any deep state left behind.
    func startCall(deep: DeepTopic? = nil) async {
        deepTopic = deep
        deepResult = nil
        deepAssessFailed = false
        persistActiveBuffer()
        mode = .call
        messages = callMessages
        turnCount = callTurnCount
        latestCorrections = []
        await beginSession(opening: true)
    }

    func startText() async {
        guard !isCallBlockingText else {
            error = "Finish your other conversation first, then come back to Chat."
            return
        }
        clearDeep()
        persistActiveBuffer()
        mode = .text
        messages = textMessages
        turnCount = textTurnCount
        latestCorrections = []
        await beginSession(opening: true)
    }

    /// Used by Text tab on appear, won't clobber an active call or restart a live text chat.
    func startTextIfNeeded() async {
        if isCallBlockingText { return }
        if mode == .text, phase == .thinking || phase == .tutorSpeaking || phase == .connecting { return }
        if mode == .text, phase == .listening { return }

        if mode != .text {
            clearDeep()
            persistActiveBuffer()
            mode = .text
            messages = textMessages
            turnCount = textTurnCount
            latestCorrections = []
            error = nil
            phase = .idle
        }

        if !messages.isEmpty { return }
        await startText()
    }

    func hangUp() async {
        handlingSpeech = false
        sessionEpoch += 1
        speech.stopListening(cancel: true)
        // Always resume awaiting TTS waiters so hang-up never strands a continuation.
        tts.stop(invokeFinish: true)
        await generateReport()
    }

    /// Talk or Chat left the screen. A live call ends with its recap, and an open chat mic or voice stops.
    func leaveScreen() async {
        if isInCall, deepTopic == nil {
            await hangUp()
            return
        }
        guard mode == .text else { return }
        if phase == .listening {
            sessionEpoch += 1
            speech.stopListening(cancel: true)
            liveTranscript = ""
            phase = .idle
        } else if phase == .tutorSpeaking {
            tts.stop(invokeFinish: true)
        }
    }

    /// Tap-to-jump-in during tutor speech, no extra button.
    func interruptTutor() {
        guard phase == .tutorSpeaking else { return }
        // Finishes the speak await so the normal path starts listening.
        tts.stop(invokeFinish: true)
    }

    /// "Skip / I blanked", send a minimal attempt so learning-by-failing still happens.
    func skipTrySomething() async {
        guard phase == .listening || phase == .tutorSpeaking || (mode == .text && phase == .idle && !messages.isEmpty) else { return }
        sessionEpoch += 1
        tts.stop(invokeFinish: true)
        speech.stopListening(cancel: true)
        await handleUserSpeech("[BLANK] I froze, please give me a simple starter and keep going.")
    }

    /// The most recent AI reply, for reporting.
    var lastReply: String? { messages.last(where: { $0.role == .tutor })?.text }

    /// Ends the conversation without a recap after the learner reports a reply.
    func discardSession() {
        sessionEpoch += 1
        speech.stopListening(cancel: true)
        tts.stop(invokeFinish: true)
        error = nil
        if deepTopic != nil { leaveDeep() } else { dismissReport() }
    }

    func dismissReport() {
        report = nil
        if mode == .call {
            callMessages = []
            callTurnCount = 0
        } else {
            textMessages = []
            textTurnCount = 0
        }
        messages = []
        turnCount = 0
        latestCorrections = []
        phase = .idle
        handlingSpeech = false
    }

    func sendText(_ text: String) async {
        guard !isCallBlockingText else { return }
        speech.stopListening(cancel: true)
        if mode != .text {
            clearDeep()
            persistActiveBuffer()
            mode = .text
            messages = textMessages
            turnCount = textTurnCount
        }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        await handleUserSpeech(trimmed)
    }

    // MARK: - Core loop

    private func persistActiveBuffer() {
        if mode == .call {
            callMessages = messages
            callTurnCount = turnCount
        } else {
            textMessages = messages
            textTurnCount = turnCount
        }
    }

    private func beginSession(opening: Bool) async {
        guard let settings, settings.canUseAI else {
            error = (self.settings?.hasAPIKey == true ? OpenAIError.consentRequired : OpenAIError.missingKey).localizedDescription
            return
        }
        messages = []
        if mode == .call { callMessages = []; callTurnCount = 0 }
        else { textMessages = []; textTurnCount = 0 }
        report = nil
        turnCount = 0
        latestCorrections = []
        error = nil
        handlingSpeech = false
        sessionEpoch += 1
        let epoch = sessionEpoch
        phase = .connecting
        if mode == .call {
            if !speech.isAuthorized { await speech.requestPermissions(for: settings.language) }
            guard speech.isAuthorized else {
                self.error = "Turn on Microphone and Speech Recognition for Parla in iPhone Settings to start Talk, or use Chat to type instead."
                phase = .idle
                return
            }
            speech.prepare(for: settings.language)
        }

        do {
            let opener = isDeepCall
                ? "[SESSION_START]"
                : "[SESSION_START] Greet me briefly as \(character.name) and ask one easy question. Keep it conversational."
            let turn = try await requestTurn(userText: opener)
            guard epoch == sessionEpoch else { return }
            await applyTutor(turn, speak: mode == .call || settings.autoSpeak, epoch: epoch)
        } catch {
            guard epoch == sessionEpoch else { return }
            self.error = error.localizedDescription
            phase = .idle
        }
    }

    private func handleUserSpeech(_ text: String) async {
        guard let settings, settings.canUseAI else { return }
        guard !handlingSpeech else { return }
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else {
            if mode == .call { await resumeListening(epoch: sessionEpoch) }
            else { phase = .idle; liveTranscript = "" }
            return
        }

        handlingSpeech = true
        defer { handlingSpeech = false }

        let epoch = sessionEpoch
        phase = .thinking
        liveTranscript = ""
        latestCorrections = []
        error = nil

        let blank = cleaned.hasPrefix("[BLANK]")
        messages.append(ChatMessage(role: .user, text: blank ? "…" : cleaned))
        turnCount += 1
        persistActiveBuffer()

        do {
            let turn = try await requestTurn(userText: cleaned)
            guard epoch == sessionEpoch else { return }
            await applyTutor(turn, speak: mode == .call || settings.autoSpeak, epoch: epoch)
            if mode == .call, !isDeepCall, turn.shouldWrapUp == true, epoch == sessionEpoch {
                try? await Task.sleep(nanoseconds: 800_000_000)
                guard epoch == sessionEpoch else { return }
                await generateReport()
            }
        } catch {
            guard epoch == sessionEpoch else { return }
            self.error = error.localizedDescription
            phase = mode == .call ? .listening : .idle
            if mode == .call { await resumeListening(epoch: epoch) }
        }
    }

    private func applyTutor(_ turn: TutorTurn, speak: Bool, epoch: Int) async {
        guard epoch == sessionEpoch else { return }
        let corrections = (turn.corrections ?? []).map { $0.asCorrection() }
        if let last = messages.indices.last, messages[last].role == .user, !corrections.isEmpty {
            let m = messages[last]
            messages[last] = ChatMessage(id: m.id, role: m.role, text: m.text, corrections: corrections, createdAt: m.createdAt)
        }
        latestCorrections = mode == .text ? corrections : []
        messages.append(ChatMessage(role: .tutor, text: turn.reply))
        persistActiveBuffer()

        if speak {
            phase = .tutorSpeaking
            let keepCallSession = mode == .call
            await withCheckedContinuation { (cont: CheckedContinuation<Void, Never>) in
                tts.speak(
                    turn.reply,
                    language: settings?.language ?? .spanish,
                    pace: settings?.relationshipStage,
                    configuresSession: !keepCallSession
                ) {
                    cont.resume()
                }
            }
        }

        guard epoch == sessionEpoch else { return }
        if mode == .call && (turn.shouldWrapUp != true || isDeepCall) && phase != .report {
            await resumeListening(epoch: epoch)
        } else if mode == .text {
            phase = .idle
            liveTranscript = ""
        }
    }

    /// Chat waits. They tap Speak when they have read the note.
    func listenForChatTurn() async {
        guard !isCallBlockingText else { return }
        if mode != .text {
            clearDeep()
            persistActiveBuffer()
            mode = .text
            messages = textMessages
            turnCount = textTurnCount
        }
        guard phase == .idle else { return }
        guard settings?.canUseAI == true else { return }
        if !speech.isAuthorized {
            await speech.requestPermissions(for: settings?.language ?? .spanish)
            speech.prepare(for: settings?.language ?? .spanish)
        }
        guard speech.isAuthorized else {
            error = "The microphone is off for Parla. Type your reply, or turn it on in iPhone Settings."
            return
        }
        phase = .listening
        liveTranscript = ""
        speech.transcript = ""
        error = nil
        let epoch = sessionEpoch
        speech.onListenFailed = { [weak self] message in
            Task { @MainActor in
                guard let self, epoch == self.sessionEpoch else { return }
                self.error = message
                self.phase = .idle
            }
        }
        do {
            try await speech.startListening(style: .call, pace: .patient)
        } catch {
            self.error = error.localizedDescription
            phase = .idle
            return
        }
        Task {
            while epoch == sessionEpoch && phase == .listening {
                liveTranscript = speech.transcript
                try? await Task.sleep(nanoseconds: 120_000_000)
            }
        }
    }

    /// Send the line early, or close the mic if nothing landed.
    func commitChatTurn() {
        guard mode == .text, phase == .listening else { return }
        let text = speech.transcript.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty {
            speech.stopListening(cancel: true)
            liveTranscript = ""
            phase = .idle
            return
        }
        speech.commitUtterance()
    }

    private func resumeListening(epoch: Int) async {
        guard mode == .call else { return }
        guard epoch == sessionEpoch else { return }
        guard phase != .report else { return }
        phase = .listening
        liveTranscript = ""
        speech.transcript = ""
        speech.onListenFailed = { [weak self] message in
            Task { @MainActor in
                guard let self, epoch == self.sessionEpoch else { return }
                self.error = message
            }
        }
        haptic.impactOccurred()
        do {
            try await speech.startListening(style: .call, pace: .sentence)
        } catch {
            self.error = error.localizedDescription
        }
        Task {
            while epoch == sessionEpoch && phase == .listening {
                liveTranscript = speech.transcript
                try? await Task.sleep(nanoseconds: 120_000_000)
            }
        }
    }

    private func requestTurn(userText: String) async throws -> TutorTurn {
        guard let settings else { throw OpenAIError.missingKey }
        if mode == .call, let deepTopic { return try await requestDeepTurn(topic: deepTopic, userText: userText) }
        let character = self.character
        let channel = mode == .call ? "on a hands-free voice call" : "in a paused voice chat"
        let level = settings.talkLevel
        let known = settings.spokenSoFar
        let pacing = mode == .call
            ? """
            This call does not stop for notes. The reply is only the next thing you say, in \(settings.language.langLabel).
            Save at most one correction in JSON for the recap. Do not teach inside the reply.
            Stay at \(level.title): \(level.guidance)
            Ask with the lines they can already say. One new word is allowed only after two clean answers.
            After \(turnBudget) of their turns, or sooner if they are lost, close the conversation and set shouldWrapUp true.
            \(turnCount >= turnBudget ? "This is the last turn. Say goodbye in one short line and set shouldWrapUp true." : "")
            """
            : """
            They read one note, then tap Speak when they are ready. The mic is not open until then.
            Give at most 1 correction when the line was actually off. Skip nitpicks.
            explanation is a spoken tip under 12 words in \(NativeLanguage.current.explanationLanguage), not a rule.
            Then ask one next question they can answer with the lines they know.
            Do not end the chat yourself. shouldWrapUp stays false.
            """
        let chapter = settings.storyChapter
        let story = chapter.map {
            "Story chapter: \($0.title). Beat: \($0.storyBeat). World: \($0.worldUnlockTitle). Relationship stage: \(settings.relationshipStage.label)."
        } ?? "Story: free practice."
        var learner = settings.playerAvatar.storyPrompt(for: settings.language)
        if let backstory = settings.life.backstory {
            learner += " \(backstory.aiLine)"
            learner += " Lives in \(settings.life.homeTier.title.lowercased())."
            if !settings.life.job.isEmpty { learner += " Works as: \(settings.life.job)." }
        }
        // Mostly what they learned most recently, plus a few older lines at random, so old material keeps coming back.
        // Taking the first 24 would only ever show the oldest lessons.
        let knownLines = known.split(separator: ";").map { $0.trimmingCharacters(in: .whitespaces) }
        let recent = Array(knownLines.suffix(16))
        let older = Array(knownLines.dropLast(recent.count).shuffled().prefix(8))
        let phraseBudget = (older + recent).joined(separator: "; ")

        let system = """
        You play \(character.name), a friendly fictional character the learner is \(channel) with to practice \(settings.language.langLabel).
        Vibe: \(character.vibe)
        \(learner)
        \(story)
        Level to use: \(level.title), \(level.guidance)
        Topic vibe: \(settings.topic.title)
        Lines they can already say (STAY INSIDE THESE, do not invent new grammar beyond one new word): \(phraseBudget)
        \(settings.lastCoach.isEmpty ? "" : "Last practice note: \(settings.lastCoach)")

        \(pacing)
        - This is speaking practice. Do not ask them to read, write, spell, or fill a grammar table.
        - Prefer getting them talking over perfect accuracy. Never shame.
        - Keep replies short (1 or 2 sentences in \(settings.language.langLabel) only). End with one clear question unless this is the goodbye.
        - If they mix in their own language, the correction is the \(settings.language.displayName) line they could have said.
        - If they send [BLANK] or "…", give a short model answer they can shadow, then ask something easier.
        - Stay in the story setting when possible (place, relationship), without narrating stage directions.

        Return ONLY JSON:
        {
          "reply": "your message in \(settings.language.langLabel) only",
          "corrections": [{"type":"tense|grammar|vocabulary|englishLeak|pronunciation","original":"...","corrected":"...","explanation":"short English tip"}],
          "starters": [],
          "shouldWrapUp": false,
          "encouragement": null
        }
        Empty corrections array only when the learner's line was solid.
        """

        let history = recentHistory(userText: userText)

        let content = try await api.chat(
            apiKey: settings.apiKey,
            model: settings.model,
            system: system,
            messages: history,
            maxTokens: 320
        )
        return try api.decodeTurn(content)
    }

    private func generateReport() async {
        guard !isReporting else { return }
        isReporting = true
        defer { isReporting = false }
        speech.stopListening(cancel: true)
        tts.stop(invokeFinish: false)
        phase = .thinking
        persistActiveBuffer()
        guard let settings, settings.hasAPIKey else {
            phase = .idle
            return
        }

        if mode == .call, let deepTopic { await assessDeep(deepTopic); return }

        // Nothing was said, so there is nothing to recap.
        guard messages.contains(where: { $0.role == .user }) else {
            dismissReport()
            return
        }

        let transcript = messages.map { "\($0.role == .user ? "Learner" : character.name): \($0.text)" }.joined(separator: "\n")
        let correctionNotes = messages.flatMap(\.corrections).prefix(6).map {
            "\($0.original) → \($0.corrected) (\($0.explanation))"
        }.joined(separator: "; ")

        let system = """
        You coach speaking practice. Given a short conversation transcript, return JSON only:
        {
          "summary": "2 sentences on how the chat went",
          "strengths": ["up to 3 short strengths"],
          "focusNext": ["up to 3 concrete things to practice next time, actionable"],
          "keyPhrases": ["up to 5 useful target-language phrases from the chat they should reuse"],
          "scoreLabel": "one of: Getting started | Finding flow | Solid chat | Crushing it"
        }
        Be encouraging and specific. This is speaking practice, so focusNext must be lines to say, not grammar exercises. Explanations in \(NativeLanguage.current.explanationLanguage); keyPhrases in \(settings.language.langLabel).
        Lines they could already say before this call: \(settings.spokenSoFar)
        Noted corrections this session: \(correctionNotes.isEmpty ? "none logged" : correctionNotes)
        """

        do {
            let content = try await api.chat(
                apiKey: settings.apiKey,
                model: settings.model,
                system: system,
                messages: [("user", transcript.isEmpty ? "(No dialogue captured)" : transcript)],
                temperature: 0.5,
                maxTokens: 500
            )
            report = try api.decodeReport(content)
            phase = .report
        } catch {
            self.error = error.localizedDescription
            phase = .idle
            messages = []
            if mode == .call { callMessages = []; callTurnCount = 0 }
            else { textMessages = []; textTurnCount = 0 }
        }
    }
}


// MARK: - Deep talk

extension ConversationController {
    /// Starts a hands-free session on one deep topic. It uses the same speech loop as Talk.
    func startDeep(_ topic: DeepTopic) async {
        // Same rule as the topic list: a deep talk never replaces a session that is still running.
        if deepTopic == nil, phase != .idle {
            error = "Finish your other conversation first, then start a talk here."
            return
        }
        // A talk already in progress (or waiting on its rating) is not restarted by a second tap.
        guard deepTopic == nil else { return }
        await startCall(deep: topic)
        // A failed start leaves the error up on the topic list instead of a frozen call screen.
        if deepTopic?.id == topic.id, phase == .idle, error != nil { leaveDeep() }
    }

    var isDeepCall: Bool { mode == .call && deepTopic != nil }

    /// Leaves the result or failure screen and returns to the topic list.
    func dismissDeepResult() {
        leaveDeep()
    }

    /// Retries the examiner after a failed rating. The transcript is still in `messages`.
    func retryDeepAssessment() async {
        guard let deepTopic, deepAssessFailed, !isReporting else { return }
        isReporting = true
        defer { isReporting = false }
        deepAssessFailed = false
        error = nil
        phase = .thinking
        await assessDeep(deepTopic)
    }

    /// Ends a deep session without rating it, for when the screen goes away mid-talk.
    func abandonDeep() {
        guard deepTopic != nil else { return }
        sessionEpoch += 1
        speech.stopListening(cancel: true)
        tts.stop(invokeFinish: true)
        leaveDeep()
    }

    private func clearDeep() {
        deepTopic = nil
        deepResult = nil
        deepAssessFailed = false
    }

    private func leaveDeep() {
        deepTopic = nil
        deepResult = nil
        deepAssessFailed = false
        callMessages = []
        callTurnCount = 0
        messages = []
        turnCount = 0
        latestCorrections = []
        handlingSpeech = false
        phase = .idle
    }

    /// Same history rules as scripted calls: the last 14 turns, with the latest learner turn always included.
    func recentHistory(userText: String) -> [(role: String, content: String)] {
        var history: [(role: String, content: String)] = []
        for m in messages.suffix(14) where m.role != .system {
            let content: String
            if m.role == .user, m.text == "…", userText.hasPrefix("[BLANK]") {
                content = userText
            } else {
                content = m.text
            }
            history.append((m.role == .user ? "user" : "assistant", content))
        }
        if history.last?.role != "user" {
            history.append(("user", userText))
        }
        return history
    }

    func requestDeepTurn(topic: DeepTopic, userText: String) async throws -> TutorTurn {
        guard let settings else { throw OpenAIError.missingKey }
        let system = DeepTalk.tutorPrompt(topic: topic, character: character, languageLabel: settings.language.langLabel)
        let content = try await api.chat(
            apiKey: settings.apiKey,
            model: settings.model,
            system: system,
            messages: recentHistory(userText: userText),
            temperature: 0.8,
            maxTokens: 500
        )
        let turn = try api.decodeTurn(content)
        if let vocab = try? JSONDecoder().decode(DeepVocabulary.self, from: Data(content.utf8)), !vocab.vocab.isEmpty {
            settings.recordDeepVocab(vocab.vocab)
        }
        return turn
    }

    /// Rates the whole conversation. Pass or fail comes from DeepTalk.passes, never from the model's word.
    func assessDeep(_ topic: DeepTopic) async {
        guard let settings else { return }
        let learnerTurns = DeepTalk.learnerTurns(messages)
        guard learnerTurns > 0 else {
            leaveDeep()
            return
        }
        let transcript = messages.map { "\($0.role == .user ? "Learner" : character.name): \($0.text)" }.joined(separator: "\n")
        do {
            let content = try await api.chat(
                apiKey: settings.apiKey,
                model: settings.model,
                system: DeepTalk.assessorPrompt(topic: topic, languageLabel: settings.language.langLabel),
                messages: [("user", transcript)],
                temperature: 0.2,
                maxTokens: 420
            )
            var result = try DeepTalk.decodeAssessment(content)
            result.passed = DeepTalk.passes(rating: result.rating, learnerTurns: learnerTurns)
            result.learnerTurns = learnerTurns
            settings.recordDeep(topicID: topic.id, rating: result.rating, passed: result.passed)
            guard deepTopic?.id == topic.id else { return }
            deepResult = result
            phase = .report
        } catch {
            guard deepTopic?.id == topic.id else { return }
            self.error = error.localizedDescription
            deepAssessFailed = true
            phase = .report
        }
    }
}

