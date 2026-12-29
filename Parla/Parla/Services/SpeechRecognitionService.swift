import AVFoundation
import Foundation
import Speech

/// Continuous listening with silence-based end-of-utterance (hands-free).
///
/// The microphone stays open for the whole utterance. When the recognizer closes a segment on a pause,
/// only the recognition request is swapped, so the words spoken right after the pause are not lost.
@MainActor
final class SpeechRecognitionService: ObservableObject {
    enum SessionStyle {
        /// Call mode, voice processing / echo cancellation so the tutor speaker is less likely to get transcribed.
        case call
        /// Short drills / general capture. Unprocessed input, which recognizes quiet and quick speech better.
        case drill
    }

    /// How long a pause has to last before the line is sent.
    enum ListenPace {
        /// Practice cards and scenes. Answers go out soon after the speaker stops.
        case drill
        /// Hands-free talk. A short breath does not send.
        case sentence
        /// Paced chat. They may be thinking between clauses.
        case patient
    }

    @Published var transcript = ""
    @Published private(set) var isListening = false
    @Published private(set) var isAuthorized = false

    /// Fired when user seems done speaking (silence after speech, or a tap on Done).
    var onUtteranceComplete: ((String) -> Void)?
    /// Fired when the recognizer dies and a restart did not bring it back.
    var onListenFailed: ((String) -> Void)?

    private let engine = AVAudioEngine()
    private var tapInstalled = false
    private var recognizer: SFSpeechRecognizer?
    /// Where microphone audio goes right now. Swapped to a new request without stopping the engine.
    private let feed = AudioFeed()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    /// Bumps for every new segment and every stop, so late callbacks from an old task are ignored.
    private var taskSerial = 0
    private var silenceTask: Task<Void, Never>?
    private var lastChange = Date()
    private var speechBeganAt: Date?
    private var style: SessionStyle = .drill
    private var pace: ListenPace = .drill
    private var hints: [String] = []
    private var taskHint: SFSpeechRecognitionTaskHint = .dictation
    /// Words from every segment, so a pause does not drop the words before it.
    private var heard = TranscriptAssembler()
    /// The line the learner is expected to say. While only its opening is heard, listening waits longer.
    var expectedLine: String?
    private var finishing = false
    private var finalizeTask: Task<Void, Never>?
    /// How many times the recognizer died with nothing heard, this session.
    private var restarts = 0

    // Cloud recognition, for languages iOS can't hear (Tagalog).
    private var cloud = false
    private var cloudLanguage: Language = .tagalog
    private let capture = CloudCapture()
    private var cloudTimer: Task<Void, Never>?
    @Published private(set) var isTranscribing = false

    func requestPermissions(for language: Language) async {
        // Cloud languages never use Apple's recognizer, so the language has to be known before asking.
        prepare(for: language)
        #if DEBUG
        if ProcessInfo.processInfo.environment["PARLA_OPEN"] != nil { return }
        #endif
        // Cloud languages never use Apple's recognizer, so they don't ask for that permission.
        let usesCloud = cloud
        let speech: Bool = usesCloud ? true : await withCheckedContinuation { c in
            SFSpeechRecognizer.requestAuthorization { s in c.resume(returning: s == .authorized) }
        }
        guard speech else {
            isAuthorized = false
            return
        }
        let mic: Bool = await withCheckedContinuation { c in
            AVAudioApplication.requestRecordPermission { c.resume(returning: $0) }
        }
        isAuthorized = speech && mic
    }

    func prepare(for language: Language) {
        cloud = language.needsCloudSpeech
        cloudLanguage = language
        if cloud {
            recognizer = nil
            return
        }
        recognizer = SFSpeechRecognizer(locale: Locale(identifier: language.localeID))
        if language == .tagalog, recognizer?.isAvailable != true {
            recognizer = SFSpeechRecognizer(locale: Locale(identifier: "tl-PH"))
        }
    }

    func startListening(
        style: SessionStyle = .drill,
        hints: [String] = [],
        taskHint: SFSpeechRecognitionTaskHint = .dictation,
        pace: ListenPace = .drill
    ) async throws {
        if cloud {
            try await startCloudListening(style: style, hints: hints, pace: pace)
            return
        }
        guard let recognizer, recognizer.isAvailable else {
            throw NSError(domain: "Speech", code: 1, userInfo: [NSLocalizedDescriptionKey: "Speech recognition isn't available right now. Check your connection and that Speech Recognition is allowed in iPhone Settings."])
        }
        stopListening(cancel: true, releaseSession: false)
        self.style = style
        self.pace = pace
        self.hints = hints
        self.taskHint = taskHint
        transcript = ""
        heard.reset()
        lastChange = Date()
        speechBeganAt = nil
        finishing = false
        restarts = 0

        switch style {
        case .call:
            try await ParlaAudioSession.prepareListening(.callListen)
        case .drill:
            try await ParlaAudioSession.prepareListening(.drillListen)
        }

        let input = engine.inputNode
        // After activate, hardware can still report a 0 Hz format for a beat — that yields empty
        // AudioQueue buffers and the mDataByteSize (0) console spam.
        var format = input.outputFormat(forBus: 0)
        if format.sampleRate < 1 || format.channelCount < 1 {
            try? await Task.sleep(nanoseconds: 80_000_000)
            format = input.outputFormat(forBus: 0)
        }
        guard format.sampleRate > 0, format.channelCount > 0 else {
            throw NSError(domain: "Speech", code: 3, userInfo: [NSLocalizedDescriptionKey: "Mic isn't ready yet. Try again."])
        }
        let feed = self.feed
        if tapInstalled { input.removeTap(onBus: 0) }
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            guard buffer.frameLength > 0 else { return }
            feed.append(buffer)
        }
        tapInstalled = true
        engine.prepare()
        do {
            try engine.start()
        } catch {
            input.removeTap(onBus: 0)
            tapInstalled = false
            throw error
        }
        beginSegment()
        isListening = true
    }

    /// Settles on what is already heard when it is known to be right.
    func commitNow() {
        guard !cloud, !finishing, !transcript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return commitUtterance()
        }
        finishing = true
        deliver()
    }

    /// Send whatever has been said. Chat and practice use this when they tap Done.
    func commitUtterance() {
        if cloud {
            if capture.status().heardSpeech {
                finishCloudUtterance()
            } else if !finishing {
                finishing = true
                stopListening(cancel: true)
                onUtteranceComplete?("")
            }
            return
        }
        guard transcript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            finishUtterance()
            return
        }
        // Done with nothing heard is still an answer: an empty one, so the screen can say so and move on.
        guard !finishing else { return }
        finishing = true
        stopListening(cancel: true)
        onUtteranceComplete?("")
    }

    func stopListening(cancel: Bool = false, resetCarry: Bool = true, releaseSession: Bool = true) {
        taskSerial += 1
        cloudTimer?.cancel()
        cloudTimer = nil
        isTranscribing = false
        silenceTask?.cancel()
        silenceTask = nil
        finalizeTask?.cancel()
        finalizeTask = nil
        if engine.isRunning { engine.stop() }
        // An interruption can stop the engine with the tap still installed, and a second installTap asserts.
        if tapInstalled {
            engine.inputNode.removeTap(onBus: 0)
            tapInstalled = false
        }
        feed.set(nil)
        request?.endAudio()
        if cancel { task?.cancel() }
        request = nil
        task = nil
        isListening = false
        if resetCarry {
            heard.reset()
            speechBeganAt = nil
        }
        // Deferred + off-main so speak→listen handoffs don't block the UI or kill the session mid-flip.
        if releaseSession {
            ParlaAudioSession.release(after: 1.0)
        }
    }

    // MARK: Cloud

    private func startCloudListening(style: SessionStyle, hints: [String], pace: ListenPace) async throws {
        guard CloudSpeech.isReady else {
            throw NSError(domain: "Speech", code: 2, userInfo: [NSLocalizedDescriptionKey: CloudSpeech.notReadyMessage])
        }
        stopListening(cancel: true, releaseSession: false)
        self.style = style
        self.pace = pace
        self.hints = hints
        transcript = ""
        heard.reset()
        finishing = false

        switch style {
        case .call:
            try await ParlaAudioSession.prepareListening(.callListen)
        case .drill:
            try await ParlaAudioSession.prepareListening(.drillListen)
        }

        capture.reset()
        let input = engine.inputNode
        var format = input.outputFormat(forBus: 0)
        if format.sampleRate < 1 || format.channelCount < 1 {
            try? await Task.sleep(nanoseconds: 80_000_000)
            format = input.outputFormat(forBus: 0)
        }
        guard format.sampleRate > 0, format.channelCount > 0 else {
            throw NSError(domain: "Speech", code: 3, userInfo: [NSLocalizedDescriptionKey: "Mic isn't ready yet. Try again."])
        }
        let capture = self.capture
        if tapInstalled { input.removeTap(onBus: 0) }
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            guard buffer.frameLength > 0 else { return }
            capture.append(buffer)
        }
        tapInstalled = true
        engine.prepare()
        do {
            try engine.start()
        } catch {
            input.removeTap(onBus: 0)
            tapInstalled = false
            throw error
        }
        isListening = true
        let serial = taskSerial
        cloudTimer = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 100_000_000)
                guard !Task.isCancelled else { return }
                let keepGoing = await MainActor.run { self?.cloudTick(serial: serial) ?? false }
                if !keepGoing { return }
            }
        }
    }

    /// Checked ten times a second. Returns false once this listen is over.
    private func cloudTick(serial: Int) -> Bool {
        guard serial == taskSerial, isListening, !finishing else { return false }
        let status = capture.status()
        let endQuiet: TimeInterval
        switch pace {
        case .drill: endQuiet = 0.75
        case .sentence: endQuiet = 2.0
        case .patient: endQuiet = 2.8
        }
        if status.heardSpeech, status.quietFor >= endQuiet || status.duration > 25 {
            finishCloudUtterance()
            return false
        }
        if !status.heardSpeech, status.duration > 9 {
            stopListening(cancel: true)
            onListenFailed?("Nothing heard. Try again.")
            return false
        }
        return true
    }

    private func finishCloudUtterance() {
        guard !finishing else { return }
        finishing = true
        let wav = capture.takeWAV()
        let language = cloudLanguage
        let hints = self.hints
        stopListening(cancel: true)
        let serial = taskSerial
        isTranscribing = true
        Task { [weak self] in
            do {
                let text = try await CloudTranscriber.transcribe(wav: wav, language: language, hints: hints)
                await MainActor.run {
                    guard let self, serial == self.taskSerial else { return }
                    self.isTranscribing = false
                    self.transcript = text
                    // A recording with no words in it is an empty answer, so the screen can say so and move on.
                    self.onUtteranceComplete?(text)
                }
            } catch {
                await MainActor.run {
                    guard let self, serial == self.taskSerial else { return }
                    self.isTranscribing = false
                    self.onListenFailed?(error.localizedDescription)
                }
            }
        }
    }

    // MARK: Segments

    /// Starts a recognition request and feeds it the live microphone. Called at the start and after each pause.
    private func beginSegment() {
        guard let recognizer else { return }
        taskSerial += 1
        let serial = taskSerial
        let previous = request

        let next = SFSpeechAudioBufferRecognitionRequest()
        next.shouldReportPartialResults = true
        next.taskHint = taskHint
        let bias = hints.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        if !bias.isEmpty { next.contextualStrings = bias }
        if #available(iOS 16, *) { next.addsPunctuation = true }

        // Audio goes to the new request first, then the old one is closed, so nothing spoken in between is lost.
        request = next
        feed.set(next)
        previous?.endAudio()

        task = recognizer.recognitionTask(with: next) { [weak self] result, error in
            Task { @MainActor in
                self?.handle(result: result, error: error, serial: serial)
            }
        }
    }

    private func handle(result: SFSpeechRecognitionResult?, error: Error?, serial: Int) {
        guard serial == taskSerial else { return }
        if finishing {
            // While the last request settles, keep its final wording.
            guard finalizeTask != nil else { return }
            if let result { heard.update(result.bestTranscription.formattedString) }
            if result?.isFinal == true || error != nil { deliver() }
            return
        }

        if let result {
            let closes = result.speechRecognitionMetadata != nil && !result.isFinal
            heard.update(result.bestTranscription.formattedString, closesSegment: closes)
            let text = heard.text
            if text != transcript {
                if speechBeganAt == nil, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    speechBeganAt = Date()
                    restarts = 0
                }
                transcript = text
                lastChange = Date()
                armSilenceTimer()
            }
            if result.isFinal {
                // A pause closed this segment. Keep the words and keep listening.
                heard.endRequest()
                if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    restartAfterSilence()
                } else {
                    beginSegment()
                }
                return
            }
        }

        guard error != nil else { return }
        // The task ended without a final result.
        heard.endRequest()
        if transcript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            restartAfterSilence()
        } else {
            beginSegment()
            armSilenceTimer()
        }
    }

    /// The recognizer gave up before anyone spoke (it does this after a long quiet stretch). Open a fresh task.
    private func restartAfterSilence() {
        restarts += 1
        if restarts > 4 {
            stopListening(cancel: true)
            onListenFailed?("The mic stopped. Try again.")
            return
        }
        beginSegment()
    }

    // MARK: Ending a line

    /// How long the speaker has to be quiet before the line is sent.
    private func silenceThreshold() -> TimeInterval {
        switch pace {
        case .sentence: return 2.6
        case .patient: return 3.2
        case .drill:
            // Recognizers lag behind speech, most of all while turning a spoken number into digits.
            if let expectedLine, SpeechGrade.isUnfinished(transcript, line: expectedLine, language: cloudLanguage) {
                return 2.8
            }
            return transcript.contains(where: \.isNumber) ? 1.8 : 1.4
        }
    }

    private func armSilenceTimer() {
        silenceTask?.cancel()
        let wait = silenceThreshold()
        silenceTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(wait * 1_000_000_000))
            guard !Task.isCancelled else { return }
            await MainActor.run { self?.silenceElapsed() }
        }
    }

    private func silenceElapsed() {
        guard !finishing else { return }
        let quiet = Date().timeIntervalSince(lastChange)
        let needed = silenceThreshold()
        if quiet < needed {
            // Words arrived since this timer started. Wait out the rest of the pause.
            silenceTask?.cancel()
            silenceTask = Task { [weak self] in
                try? await Task.sleep(nanoseconds: UInt64((needed - quiet) * 1_000_000_000))
                guard !Task.isCancelled else { return }
                await MainActor.run { self?.silenceElapsed() }
            }
            return
        }
        finishUtterance()
    }

    private func finishUtterance() {
        guard !finishing else { return }
        let text = transcript.trimmingCharacters(in: .whitespacesAndNewlines)
        let compact = text.lowercased().trimmingCharacters(in: .punctuationCharacters)
        let fillers: Set<String> = ["um", "uh", "eh", "ah", "er", "mm", "hmm", "mhm"]
        // A filler on its own is not an answer. Clear it and keep listening.
        if text.isEmpty { return }
        if fillers.contains(compact) {
            transcript = ""
            heard.reset()
            return
        }
        finishing = true
        silenceTask?.cancel()
        silenceTask = nil
        guard let request, engine.isRunning else { return deliver() }
        // Let the recognizer finish the audio it already has before the line is graded.
        feed.set(nil)
        request.endAudio()
        finalizeTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 700_000_000)
            guard !Task.isCancelled else { return }
            await MainActor.run { self?.deliver() }
        }
    }

    private func deliver() {
        let settled = heard.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let text = settled.isEmpty ? transcript.trimmingCharacters(in: .whitespacesAndNewlines) : settled
        stopListening(cancel: false)
        transcript = text
        onUtteranceComplete?(text)
    }
}

/// Hands microphone buffers to whichever recognition request is current. Called from the audio thread.
private final class AudioFeed: @unchecked Sendable {
    private let lock = NSLock()
    private var request: SFSpeechAudioBufferRecognitionRequest?

    func set(_ request: SFSpeechAudioBufferRecognitionRequest?) {
        lock.lock()
        self.request = request
        lock.unlock()
    }

    func append(_ buffer: AVAudioPCMBuffer) {
        lock.lock()
        let current = request
        lock.unlock()
        current?.append(buffer)
    }
}
