import AVFoundation
import Foundation

/// Who is talking, so a girl sounds like a girl, a boy like a boy, and an older man lower and slower.
/// iOS only ships a few voices per language, so age comes mostly from pitch and pace.
struct VoiceProfile: Equatable {
    enum Gender { case female, male }
    enum Age { case young, adult, older }

    var gender: Gender
    var age: Age

    static let guide = VoiceProfile(gender: .female, age: .adult)

    /// Pitch for the chosen voice. Kept modest, because large shifts make Enhanced voices sound processed.
    var pitch: Float {
        switch (gender, age) {
        case (.female, .young): return 1.10
        case (.female, .adult): return 1.03
        case (.female, .older): return 0.96
        case (.male, .young): return 1.00
        case (.male, .adult): return 0.90
        case (.male, .older): return 0.80
        }
    }

    /// Younger people talk a touch quicker, older people a touch slower.
    var rateFactor: Float {
        switch age {
        case .young: return 1.04
        case .adult: return 1.0
        case .older: return 0.94
        }
    }

    /// Story cast and the player. Unknown ids fall back to the guide's voice.
    static func cast(_ id: String, playerGender: PlayerGender) -> VoiceProfile {
        switch id {
        case "me": return VoiceProfile(gender: playerGender == .girl ? .female : .male, age: .young)
        case "mateo": return VoiceProfile(gender: .male, age: .adult)
        case "lucia": return VoiceProfile(gender: .female, age: .young)
        case "paco": return VoiceProfile(gender: .male, age: .older)
        case "pilar": return VoiceProfile(gender: .female, age: .older)
        case "carmen": return VoiceProfile(gender: .female, age: .adult)
        case "dani": return VoiceProfile(gender: .male, age: .young)
        default: return .guide
        }
    }
}

extension CurriculumStage {
    /// How fast the people you hear talk. Early on it is slow and clear. Later it moves toward how people really talk,
    /// because understanding fast speech is half of speaking a language.
    var listeningSpeed: Float {
        switch self {
        case .survive: return 0.95
        case .dailyLife: return 1.0
        case .community: return 1.08
        case .culture: return 1.15
        case .debate: return 1.2
        }
    }
}

@MainActor
final class SpeechSynthesisService: NSObject, ObservableObject {
    @Published private(set) var isSpeaking = false
    private let synth = AVSpeechSynthesizer()
    private var onFinish: (() -> Void)?
    /// Delegate callbacks arrive late, so only the utterance currently playing may finish or clear state.
    private var current: AVSpeechUtterance?
    /// Same idea for the downloaded natural voice: only the line that's current may play or finish.
    private var neuralLine: UUID?
    private var player: AVAudioPlayer?

    override init() {
        super.init()
        synth.delegate = self
    }

    deinit {
        // iOS can still deliver queued speech callbacks after a screen closes, so the synthesizer outlives its owner briefly.
        let synth = synth
        synth.delegate = nil
        DispatchQueue.main.async {
            if synth.isSpeaking { synth.stopSpeaking(at: .immediate) }
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) { withExtendedLifetime(synth) {} }
        }
    }

    /// Best installed voice for the language and speaker. A matching gender wins over quality, because a deep voice
    /// for a woman breaks the scene. Among matches, Enhanced and Premium voices sound far less robotic than the default.
    nonisolated static func voice(for language: Language, profile: VoiceProfile = .guide) -> AVSpeechSynthesisVoice? {
        let exact = language.localeID.lowercased()
        let matches = candidates(for: language)
        let best = matches.max { a, b in
            rank(a, exact: exact, profile: profile) < rank(b, exact: exact, profile: profile)
        }
        return best ?? AVSpeechSynthesisVoice(language: language.localeID)
    }

    nonisolated static func candidates(for language: Language) -> [AVSpeechSynthesisVoice] {
        let exact = language.localeID.lowercased()
        let base = exact.split(separator: "-").first.map(String.init) ?? language.rawValue
        let all = AVSpeechSynthesisVoice.speechVoices()
        func pick(_ aliases: [String]) -> [AVSpeechSynthesisVoice] {
            all.filter { voice in
                let code = voice.language.lowercased()
                return code == exact || aliases.contains { code == $0 || code.hasPrefix($0 + "-") }
            }
        }
        if language == .tagalog {
            let own = pick(["fil", "tl"])
            if !own.isEmpty { return own }
            // iPhone ships no Filipino voice. Indonesian is spelled and sounded much like Tagalog, which is far
            // closer than an English voice reading Tagalog letters.
            return all.filter { $0.language.lowercased().hasPrefix("id-") }
        }
        let found = pick([base])
        if language == .portuguese {
            // A Brazilian learner should hear Brazilian Portuguese, even when only a basic pt-BR voice is installed.
            let brazilian = found.filter { $0.language.lowercased() == exact }
            if !brazilian.isEmpty { return brazilian }
        }
        return found
    }

    /// Some installed voices report no gender, so fall back to their well-known names.
    nonisolated static func gender(of voice: AVSpeechSynthesisVoice) -> VoiceProfile.Gender? {
        switch voice.gender {
        case .male: return .male
        case .female: return .female
        default: break
        }
        let first = voice.name.lowercased().split(separator: " ").first.map(String.init) ?? ""
        let male: Set<String> = [
            "eddy", "grandpa", "reed", "rocko", "jorge", "juan", "diego", "carlos", "luca", "filippo", "markus", "yannick",
            "daniel", "alex", "thomas", "fred", "yuri", "maxim", "rishi", "li-mu", "dariusz", "felipe", "jacques"
        ]
        let female: Set<String> = [
            "flo", "grandma", "sandy", "shelley", "monica", "mónica", "paulina", "angelica", "marisol", "soledad", "anna", "petra",
            "helena", "viktoria", "alice", "federica", "paola", "elsa", "yuna", "lekha", "kyoko", "tingting", "meijia", "milena",
            "katya", "luciana", "damayanti", "amelie", "amélie", "samantha", "karen", "zoe", "sara", "nora", "joana"
        ]
        if male.contains(first) { return .male }
        if female.contains(first) { return .female }
        return nil
    }

    /// True when the best voice we have for this speaker is not the same gender, so pitch has to cover the gap.
    nonisolated static func genderMismatch(_ voice: AVSpeechSynthesisVoice?, profile: VoiceProfile) -> Bool {
        guard let voice, let g = gender(of: voice) else { return false }
        return g != profile.gender
    }

    private nonisolated static func rank(_ voice: AVSpeechSynthesisVoice, exact: String, profile: VoiceProfile) -> Int {
        var score = voice.quality.rawValue * 10
        if voice.language.lowercased() == exact { score += 1 }
        if let g = gender(of: voice) {
            if g == profile.gender { score += 100 } else { score -= 0 }
            // The "Grandma" and "Grandpa" voices already sound older, so they suit older characters.
            if profile.age == .older, g == profile.gender, voice.name.lowercased().hasPrefix("grand") { score += 40 }
        } else {
            score += 30
        }
        return score
    }

    /// Pace for the natural voice, where 1 is how people really talk. Learners hear it a touch slower.
    nonisolated static func neuralSpeed(slow: Bool, pace: CharacterStage?, voice profile: VoiceProfile, listeningSpeed: Float) -> Float {
        if slow { return 0.72 }
        let base = pace?.speechRate ?? 0.90
        let factor = base * min(listeningSpeed, 1.05) * profile.rateFactor
        // Snap to steps so replays hit the cache.
        let speed = min(max(factor * 1.04, 0.8), 1.12)
        return (speed * 20).rounded() / 20
    }

    /// Renders lines that are about to be heard, so they start with no pause.
    func warm(_ lines: [String], language: Language, pace: CharacterStage? = nil, voice profile: VoiceProfile = .guide, listeningSpeed: Float = 1) {
        guard NeuralVoiceEngine.canSpeak(language, voice: profile), !lines.isEmpty else { return }
        let speed = Self.neuralSpeed(slow: false, pace: pace, voice: profile, listeningSpeed: listeningSpeed)
        let batch = lines.map { (text: $0, voice: profile) }
        Task.detached(priority: .utility) {
            await NeuralVoiceEngine.shared.warm(batch, language: language, speed: speed)
        }
    }

    /// - Parameter configuresSession: false during a call, where the controller owns one play-and-record session.
    func speak(
        _ text: String,
        language: Language,
        slow: Bool = false,
        pace: CharacterStage? = nil,
        voice profile: VoiceProfile = .guide,
        listeningSpeed: Float = 1,
        configuresSession: Bool = true,
        onFinish: (() -> Void)? = nil
    ) {
        // Drop any previous line without firing its callback. Invoking the old finish here would open the
        // mic mid-sentence and cut the new utterance short.
        stop(invokeFinish: false)
        self.onFinish = onFinish
        if NeuralVoiceEngine.canSpeak(language, voice: profile) {
            speakNeural(text, language: language, slow: slow, pace: pace, voice: profile,
                        listeningSpeed: listeningSpeed, configuresSession: configuresSession)
        } else {
            VoiceLibrary.shared.prepare(language)
            speakSystem(text, language: language, slow: slow, pace: pace, voice: profile,
                        listeningSpeed: listeningSpeed, configuresSession: configuresSession)
        }
    }

    private func speakNeural(
        _ text: String,
        language: Language,
        slow: Bool,
        pace: CharacterStage?,
        voice profile: VoiceProfile,
        listeningSpeed: Float,
        configuresSession: Bool
    ) {
        let line = UUID()
        neuralLine = line
        isSpeaking = true
        let speed = Self.neuralSpeed(slow: slow, pace: pace, voice: profile, listeningSpeed: listeningSpeed)
        Task { @MainActor [weak self] in
            let render = Task.detached(priority: .userInitiated) {
                try? await NeuralVoiceEngine.shared.wav(text, language: language, voice: profile, speed: speed)
            }
            if configuresSession { await ParlaAudioSession.prepare(.speak) }
            let wav = await render.value
            guard let self, self.neuralLine == line else { return }
            guard let wav, let player = try? AVAudioPlayer(data: wav) else {
                // The voice couldn't render this line. Say it with the iPhone voice rather than say nothing.
                self.neuralLine = nil
                self.speakSystem(text, language: language, slow: slow, pace: pace, voice: profile,
                                 listeningSpeed: listeningSpeed, configuresSession: false)
                return
            }
            player.delegate = self
            self.player = player
            player.prepareToPlay()
            player.play()
            self.watchNeural(line, after: player.duration + 2)
        }
    }

    /// Same safety net as `watch`: if playback never reports finishing, finish anyway.
    private func watchNeural(_ line: UUID, after seconds: Double) {
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            guard let self, self.neuralLine == line else { return }
            self.finishNeural()
        }
    }

    private func finishNeural() {
        player?.stop()
        player = nil
        neuralLine = nil
        isSpeaking = false
        let finish = onFinish
        onFinish = nil
        finish?()
    }

    private func speakSystem(
        _ text: String,
        language: Language,
        slow: Bool,
        pace: CharacterStage?,
        voice profile: VoiceProfile,
        listeningSpeed: Float,
        configuresSession: Bool
    ) {
        let u = AVSpeechUtterance(string: text)
        let chosen = Self.voice(for: language, profile: profile)
        u.voice = chosen
        // A voice of the other gender is the only one installed, so lean on pitch to keep the character believable.
        var pitch = profile.pitch
        if Self.genderMismatch(chosen, profile: profile) { pitch *= profile.gender == .male ? 0.85 : 1.15 }
        u.pitchMultiplier = min(max(pitch, 0.6), 1.6)
        // Early relationship stages speak a little slower. The guide warms up and speaks more naturally later,
        // and later curriculum stages add real-world speed. "Slow" always wins when the learner asks for it.
        // Cap stage speed a bit so early lessons don't sound like a GPS. Enhanced voices help more than rate alone.
        let base = pace?.speechRate ?? 0.90
        let cappedSpeed = min(listeningSpeed, 1.05)
        let rateFactor = slow ? 0.70 : base * cappedSpeed * profile.rateFactor * 0.94
        u.rate = min(max(AVSpeechUtteranceDefaultSpeechRate * rateFactor, AVSpeechUtteranceMinimumSpeechRate), AVSpeechUtteranceMaximumSpeechRate)
        // Small breaths around the line — less like a machine clipping on and off.
        u.preUtteranceDelay = 0.18
        u.postUtteranceDelay = 0.14
        isSpeaking = true
        current = u

        // Activate off the main thread, then speak. playAndRecord keeps the mic ready for the next card.
        // The session sends that playback to the loudspeaker, not the earpiece.
        let words = max(1, text.split { $0.isWhitespace || $0.isNewline }.count)
        let estimated = 2.0 + (Double(words) * 0.7) / max(0.45, Double(rateFactor))
        Task { @MainActor [weak self] in
            guard let self, self.current === u else { return }
            if configuresSession {
                await ParlaAudioSession.prepare(.speak)
                guard self.current === u else { return }
            }
            self.synth.speak(u)
            self.watch(u, after: estimated)
        }
    }

    /// iOS sometimes never reports that a line finished, for example after an audio-session switch.
    /// Without this, anything waiting on the line would wait forever.
    /// While speech is still going, keep waiting — never cut a live line short until a hard safety cap.
    private func watch(_ utterance: AVSpeechUtterance, after seconds: Double, waited: Double = 0) {
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            guard let self, self.current === utterance else { return }
            let total = waited + seconds
            if self.synth.isSpeaking {
                if total < 60 {
                    self.watch(utterance, after: 1.5, waited: total)
                    return
                }
                self.synth.stopSpeaking(at: .immediate)
            }
            self.current = nil
            self.isSpeaking = false
            let finish = self.onFinish
            self.onFinish = nil
            finish?()
        }
    }

    /// Stops speech. By default still fires `onFinish` so awaiting call-loop continuations never hang.
    func stop(invokeFinish: Bool = true) {
        let finish = onFinish
        onFinish = nil
        current = nil
        neuralLine = nil
        player?.stop()
        player = nil
        if synth.isSpeaking { synth.stopSpeaking(at: .immediate) }
        isSpeaking = false
        if invokeFinish { finish?() }
    }
}

extension SpeechSynthesisService: AVAudioPlayerDelegate {
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        let id = ObjectIdentifier(player)
        Task { @MainActor in
            guard let current = self.player, ObjectIdentifier(current) == id else { return }
            self.finishNeural()
        }
    }
}

extension SpeechSynthesisService: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            guard current === utterance else { return }
            current = nil
            isSpeaking = false
            let finish = onFinish
            onFinish = nil
            finish?()
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        // `stop(invokeFinish:)` clears `current`, so this only runs when the system cancels the line.
        Task { @MainActor in
            guard current === utterance else { return }
            current = nil
            isSpeaking = false
            let finish = onFinish
            onFinish = nil
            finish?()
        }
    }
}
