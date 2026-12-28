import Foundation

/// Emotional state of the conversation partner in a Teach-and-Apply scene.
enum SceneMood: String, Codable, Equatable {
    case engaged
    case confused
    case offended
    case walkedOut

    var label: String {
        switch self {
        case .engaged: return "Listening"
        case .confused: return "Waiting for the idea"
        case .offended: return "Getting annoyed"
        case .walkedOut: return "Walked out"
        }
    }
}

/// Progressive hint ladder: never hands out the sample line until every lighter clue runs out.
enum HintStep: Int, Comparable, CaseIterable {
    case none = 0
    case nudge = 1
    case rephrase = 2
    case example = 3
    case sample = 4

    static func < (lhs: HintStep, rhs: HintStep) -> Bool { lhs.rawValue < rhs.rawValue }

    var label: String {
        switch self {
        case .none: return ""
        case .nudge: return "Hint 1 · Nudge"
        case .rephrase: return "Hint 2 · How to say it"
        case .example: return "Hint 3 · Pattern"
        case .sample: return "Sample line"
        }
    }

    var next: HintStep {
        HintStep(rawValue: min(rawValue + 1, HintStep.sample.rawValue)) ?? .sample
    }
}

enum HintLadder {
    static func text(for step: HintStep, phrase: PathPhrase, language: Language) -> String? {
        switch step {
        case .none:
            return nil
        case .nudge:
            if !phrase.hintNudge.isEmpty { return phrase.hintNudge }
            return "Think about how to express “\(phrase.english)” in \(language.displayName)."
        case .rephrase:
            if !phrase.hintRephrase.isEmpty { return phrase.hintRephrase }
            if !phrase.cueEnglish.isEmpty { return "They asked: “\(phrase.cueEnglish)” — reply with “\(phrase.english)”." }
            return "Build around the key idea: \(phrase.english)."
        case .example:
            if !phrase.hintExample.isEmpty { return phrase.hintExample }
            let stems = phrase.mustHear.prefix(2).joined(separator: " … ")
            if !stems.isEmpty { return "Key piece\(phrase.mustHear.count > 1 ? "s" : "") to include: \(stems)" }
            return "Meaning target: \(phrase.english)."
        case .sample:
            return SpeechGrade.forSpeaker(phrase.line, language: language)
        }
    }

    static func text(for step: HintStep, beat: PathBeat, coachLine: String, language: Language) -> String? {
        switch step {
        case .none:
            return nil
        case .nudge:
            if !beat.hintNudge.isEmpty { return beat.hintNudge }
            return "Respond to “\(beat.askEnglish)” in \(language.displayName)."
        case .rephrase:
            if !beat.hintRephrase.isEmpty { return beat.hintRephrase }
            return "Use what you just practiced to answer “\(beat.askEnglish)”."
        case .example:
            if !beat.hintExample.isEmpty { return beat.hintExample }
            let options = SpeechGrade.coachOptions(coachLine)
            if options.count > 1, let alt = options.dropFirst().first {
                return "For instance, another way goes like: \(alt)"
            }
            let pieces = beat.accept.first?.replacingOccurrences(of: "+", with: " … ") ?? ""
            if !pieces.isEmpty { return "Include a word like: \(pieces)" }
            return "Keep your answer connected to what was just asked."
        case .sample:
            return SpeechGrade.coachOptions(coachLine).first ?? coachLine
        }
    }
}

/// Combined outcome from either the LLM judge or offline StoryMatchResult fallback.
struct SceneJudgement: Equatable {
    let appliedConcept: Bool
    let followedStory: Bool
    let mood: SceneMood
    let characterReply: String
    let feedback: String
    let hint: String
    let whyOffended: String
}

/// Pure, deterministic state machine tracking rapport, hint progression, and offended walk-out during Apply Chat.
struct SceneSessionState: Equatable {
    static let startingRapport = 2

    /// Hearts at the start of a scene. Home upgrades (a tea corner) raise it.
    private(set) var maxRapport: Int = startingRapport
    private(set) var rapport: Int = startingRapport
    private(set) var mood: SceneMood = .engaged
    private(set) var hintStep: HintStep = .none
    private(set) var walkedOut = false
    private(set) var walkoutReason: String = ""
    private(set) var characterLine: String = ""

    mutating func resetForBeat() {
        hintStep = .none
    }

    mutating func resetScene(maxRapport: Int = SceneSessionState.startingRapport) {
        self.maxRapport = max(1, maxRapport)
        rapport = self.maxRapport
        mood = .engaged
        hintStep = .none
        walkedOut = false
        walkoutReason = ""
        characterLine = ""
    }

    /// Manually reveals the next lighter clue without revealing the sample prematurely.
    mutating func stepHint() -> HintStep {
        hintStep = hintStep.next
        return hintStep
    }

    /// Applies a turn's judgement. Returns true if the beat cleared cleanly and conversation moves forward.
    @discardableResult
    mutating func apply(_ judgement: SceneJudgement) -> Bool {
        characterLine = judgement.characterReply

        if !judgement.followedStory || judgement.mood == .walkedOut {
            if judgement.mood == .walkedOut {
                rapport = 0
            } else {
                rapport = max(0, rapport - 1)
            }
            if rapport == 0 {
                mood = .walkedOut
                walkedOut = true
                walkoutReason = judgement.whyOffended.isEmpty
                    ? (judgement.feedback.isEmpty ? "Your reply didn't follow the conversation, so they stepped away." : judgement.feedback)
                    : judgement.whyOffended
            } else {
                mood = .offended
            }
            return false
        }

        if judgement.appliedConcept {
            mood = .engaged
            hintStep = .none
            return true
        }

        // Stayed on-story, missed concept or wording -> step Hint Ladder upward.
        mood = .confused
        hintStep = hintStep.next
        return false
    }
}

/// Judges learner replies in the Apply Chat phase.
/// Online: single combined LLM call grading concept + storyline coherence + character reply.
/// Offline: falls back to `SpeechGrade.evaluateSceneReply` + natural localized character lines.
enum SceneJudge {
    static func evaluate(
        transcript: String,
        beat: PathBeat,
        topic: PathTopic,
        guideName: String,
        language: Language,
        apiKey: String,
        model: String,
        currentRapport: Int,
        hintStep: HintStep
    ) async -> SceneJudgement {
        let trimmed = transcript.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return SceneJudgement(
                appliedConcept: false,
                followedStory: true,
                mood: .confused,
                characterReply: "",
                feedback: "\(guideName) is waiting to hear you.",
                hint: HintLadder.text(for: hintStep.next, beat: beat, coachLine: SpeechGrade.forSpeaker(beat.coach, language: language), language: language) ?? "",
                whyOffended: ""
            )
        }

        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        if !key.isEmpty, AIDataConsent.isGranted {
            if let remote = try? await evaluateRemote(
                transcript: trimmed,
                beat: beat,
                topic: topic,
                guideName: guideName,
                language: language,
                apiKey: key,
                model: model,
                currentRapport: currentRapport
            ) {
                return remote
            }
        }
        return evaluateLocal(
            transcript: trimmed,
            beat: beat,
            topic: topic,
            guideName: guideName,
            language: language,
            currentRapport: currentRapport,
            hintStep: hintStep
        )
    }

    static func evaluateLocal(
        transcript: String,
        beat: PathBeat,
        topic: PathTopic,
        guideName: String,
        language: Language,
        currentRapport: Int,
        hintStep: HintStep
    ) -> SceneJudgement {
        let coachLine = SpeechGrade.forSpeaker(beat.coach, language: language)
        let outcome = SpeechGrade.evaluateSceneReply(transcript: transcript, beat: beat, topic: topic, language: language)
        switch outcome {
        case .onTrack:
            return SceneJudgement(
                appliedConcept: true,
                followedStory: true,
                mood: .engaged,
                characterReply: warmAck(for: language),
                feedback: "",
                hint: "",
                whyOffended: ""
            )
        case .wrongAnswer:
            let genderTip = SpeechGrade.genderNote(heard: transcript, line: coachLine, language: language)
            let nextStep = hintStep.next
            let ladderHint = genderTip
                ?? HintLadder.text(for: nextStep, beat: beat, coachLine: coachLine, language: language)
                ?? ""
            return SceneJudgement(
                appliedConcept: false,
                followedStory: true,
                mood: .confused,
                characterReply: gentleRetryLine(for: language),
                feedback: genderTip ?? "\(guideName) tilted their head — try the idea again.",
                hint: ladderHint,
                whyOffended: ""
            )
        case .offStory:
            let leaving = currentRapport <= 1
            let echoed = SpeechGrade.isEcho(answer: transcript, question: beat.ask, language: language)
            let reason = echoed
                ? "\(guideName) noticed you just repeated their question back at them."
                : "That didn't answer what \(guideName) just asked (“\(beat.askEnglish)”)."
            return SceneJudgement(
                appliedConcept: false,
                followedStory: false,
                mood: leaving ? .walkedOut : .offended,
                characterReply: leaving ? walkoutLine(for: language) : annoyedLine(for: language),
                feedback: leaving ? reason : "\(guideName) looks annoyed: “\(beat.askEnglish)” — stay with the conversation.",
                hint: HintLadder.text(for: .nudge, beat: beat, coachLine: coachLine, language: language) ?? "",
                whyOffended: reason
            )
        }
    }

    private static func evaluateRemote(
        transcript: String,
        beat: PathBeat,
        topic: PathTopic,
        guideName: String,
        language: Language,
        apiKey: String,
        model: String,
        currentRapport: Int
    ) async throws -> SceneJudgement? {
        let expected = SpeechGrade.forSpeaker(beat.coach, language: language)
        let context = beat.storyContext.isEmpty ? topic.tense : beat.storyContext
        let system = """
        You are \(guideName), speaking \(language.langLabel) in a story scene with a language learner.
        Scene context: \(context)
        What you just asked: "\(beat.ask)" (\(beat.askEnglish))
        Target concept / natural example answer (DO NOT give this exact answer away unless mood is engaged): "\(expected)"
        Current patience left before walking away: \(currentRapport) (they leave when it reaches 0).

        Evaluate the learner's spoken transcript:
        1. appliedConcept: true if their reply genuinely communicates a valid, natural answer applying the scene's grammar/vocabulary in \(language.langLabel) (any valid personal variation counts, e.g. a different name, age, city, or polite phrasing).
        2. followedStory: false ONLY if they clearly ignore what you asked (e.g. parrot your question word-for-word, speak unrelated gibberish, brush you off, or change to an unrelated topic). If they tried to answer your question even imperfectly, followedStory is true!
        3. mood:
           - "engaged" if appliedConcept is true.
           - "confused" if followedStory is true and appliedConcept is false.
           - "offended" if followedStory is false and patience > 1.
           - "walkedOut" if followedStory is false and patience <= 1 (or if the reply is blatantly dismissive/rude).
        4. reply: 1 short natural sentence in \(language.langLabel) reacting in character (warm if engaged, gently prompting if confused, hurt/annoyed if offended, parting line if walkedOut).
        5. hint: If appliedConcept is false and mood != walkedOut, give a brief nudge in \(NativeLanguage.current.explanationLanguage) WITHOUT handing out the exact target line.
        6. feedback: Brief English note under 14 words (empty if engaged).
        7. whyOffended: If followedStory is false, brief English explanation of why the character got upset.

        Return ONLY valid JSON:
        {"appliedConcept":true,"followedStory":true,"mood":"engaged","reply":"","feedback":"","hint":"","whyOffended":""}
        """
        let content = try await OpenAIService().chat(
            apiKey: apiKey,
            model: model,
            system: system,
            messages: [(role: "user", content: transcript)],
            temperature: 0.35,
            maxTokens: 220
        )
        return parseJudgementJSON(content, guideName: guideName, fallbackCoach: expected, language: language)
    }

    static func parseJudgementJSON(_ raw: String, guideName: String, fallbackCoach: String, language: Language) -> SceneJudgement? {
        let jsonString: String
        if let start = raw.firstIndex(of: "{"), let end = raw.lastIndex(of: "}") , start <= end {
            jsonString = String(raw[start...end])
        } else {
            jsonString = raw
        }
        guard let data = jsonString.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let applied = obj["appliedConcept"] as? Bool,
              let followed = obj["followedStory"] as? Bool
        else { return nil }
        let moodStr = (obj["mood"] as? String) ?? (applied ? "engaged" : (followed ? "confused" : "offended"))
        let mood = SceneMood(rawValue: moodStr) ?? (applied ? .engaged : (followed ? .confused : .offended))
        return SceneJudgement(
            appliedConcept: applied,
            followedStory: followed,
            mood: mood,
            characterReply: (obj["reply"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            feedback: (obj["feedback"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            hint: (obj["hint"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            whyOffended: (obj["whyOffended"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        )
    }

    private static func warmAck(for language: Language) -> String {
        switch language {
        case .spanish: return "Claro, te entiendo."
        case .german: return "Alles klar, schön."
        case .italian: return "Perfetto, capisco."
        case .portuguese: return "Entendi, tudo bem."
        case .tagalog: return "Sige, naiintindihan ko."
        case .korean: return "네, 잘 들었어요."
        case .hindi: return "जी, बिल्कुल समझ गई।"
        case .mandarin: return "好，我听明白了。"
        case .russian: return "Понятно, хорошо."
        }
    }

    private static func gentleRetryLine(for language: Language) -> String {
        switch language {
        case .spanish: return "¿Cómo dices?"
        case .german: return "Wie bitte?"
        case .italian: return "Scusa, come?"
        case .portuguese: return "Como? Pode repetir?"
        case .tagalog: return "Ano ulit iyon?"
        case .korean: return "다시 한 번 말해 줄래요?"
        case .hindi: return "माफ़ कीजिए, फिर से बोलिए?"
        case .mandarin: return "不好意思，能再说一次吗？"
        case .russian: return "Простите, повторите?"
        }
    }

    private static func annoyedLine(for language: Language) -> String {
        switch language {
        case .spanish: return "¿Me estás escuchando?"
        case .german: return "Hörst du mir überhaupt zu?"
        case .italian: return "Ma mi stai ascoltando?"
        case .portuguese: return "Você está me ouvindo?"
        case .tagalog: return "Nakikinig ka ba sa akin?"
        case .korean: return "지금 제 말 듣고 있어요?"
        case .hindi: return "क्या आप मेरी बात सुन रहे हैं?"
        case .mandarin: return "你有在听我说话吗？"
        case .russian: return "Вы вообще меня слушаете?"
        }
    }

    private static func walkoutLine(for language: Language) -> String {
        switch language {
        case .spanish: return "Mejor hablamos otro día. Adiós."
        case .german: return "Wir reden ein anderes Mal. Tschüss."
        case .italian: return "Parliamone un'altra volta. Ciao."
        case .portuguese: return "Vamos conversar outra hora. Tchau."
        case .tagalog: return "Sa susunod na lang. Paalam."
        case .korean: return "오늘은 그만 이야기할게요. 안녕히 계세요."
        case .hindi: return "ठीक है, फिर कभी बात करेंगे। नमस्ते।"
        case .mandarin: return "改天再聊吧，再见。"
        case .russian: return "Поговорим в другой раз. До свидания."
        }
    }
}
