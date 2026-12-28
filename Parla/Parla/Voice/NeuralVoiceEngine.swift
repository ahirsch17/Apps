import Foundation

extension Language {
    /// Language tag the Supertonic voice reads with.
    var supertonicCode: String {
        switch self {
        // There is no Filipino voice. Indonesian is spelled and sounded much like Tagalog.
        case .tagalog: return "id"
        default: return rawValue
        }
    }
}

extension VoiceProfile {
    /// Supertonic speakers 0–4 are women and 5–9 are men, from highest to lowest voice roughly in this order.
    /// Each kind of character gets their own, so a scene sounds like different people talking.
    var supertonicSpeaker: Int32 {
        switch (gender, age) {
        case (.female, .young): return 0
        case (.female, .adult): return 1
        case (.female, .older): return 4
        case (.male, .young): return 5
        case (.male, .adult): return 7
        case (.male, .older): return 9
        }
    }
}

/// Speaks with downloaded neural voices, on the phone. Lines are rendered once and kept briefly,
/// because lessons replay the same lines many times.
actor NeuralVoiceEngine {
    static let shared = NeuralVoiceEngine()

    enum Failure: Error {
        case notInstalled
        case couldNotLoad
        case couldNotSpeak
    }

    private var engines: [VoicePack: OpaquePointer] = [:]
    private var cache: [String: Data] = [:]
    private var cacheOrder: [String] = []
    private let cacheLimit = 40

    /// The Mandarin voice is a single woman. Men's lines there stay on the iPhone voice, so a man never sounds like a woman.
    nonisolated static func canSpeak(_ language: Language, voice: VoiceProfile) -> Bool {
        let pack = VoicePack.for(language)
        guard pack.isInstalled else { return false }
        if pack == .mandarin && voice.gender == .male { return false }
        return true
    }

    /// A ready-to-play WAV of the line.
    func wav(_ text: String, language: Language, voice: VoiceProfile, speed: Float) throws -> Data {
        let key = "\(language.rawValue)|\(voice.supertonicSpeaker)|\(Int(speed * 100))|\(text)"
        if let hit = cache[key] {
            touch(key)
            return hit
        }
        let pack = VoicePack.for(language)
        let tts = try engine(for: pack)

        var config = SherpaOnnxGenerationConfig()
        config.speed = speed
        config.silence_scale = 0.2
        let audio: UnsafePointer<SherpaOnnxGeneratedAudio>? = {
            switch pack {
            case .main:
                config.sid = voice.supertonicSpeaker
                config.num_steps = 6
                let extra = "{\"lang\":\"\(language.supertonicCode)\"}"
                return extra.withCString { extraPtr in
                    config.extra = extraPtr
                    return text.withCString { SherpaOnnxOfflineTtsGenerateWithConfig(tts, $0, &config, nil, nil) }
                }
            case .mandarin:
                config.sid = 0
                return Self.spellingOutNumbers(text).withCString { SherpaOnnxOfflineTtsGenerateWithConfig(tts, $0, &config, nil, nil) }
            }
        }()
        guard let audio else { throw Failure.couldNotSpeak }
        defer { SherpaOnnxDestroyOfflineTtsGeneratedAudio(audio) }
        let count = Int(audio.pointee.n)
        guard count > 0, let samples = audio.pointee.samples else { throw Failure.couldNotSpeak }
        let floats = Array(UnsafeBufferPointer(start: samples, count: count))
        let rate = Double(audio.pointee.sample_rate)
        let data = WAVEncoder.encode(samples: Self.withBreath(floats, rate: rate), sampleRate: rate, targetRate: Int(rate))
        store(key, data)
        return data
    }

    /// Renders upcoming lines ahead of time so they play with no wait.
    func warm(_ lines: [(text: String, voice: VoiceProfile)], language: Language, speed: Float) {
        for line in lines where Self.canSpeak(language, voice: line.voice) {
            _ = try? wav(line.text, language: language, voice: line.voice, speed: speed)
        }
    }

    /// Loads the model ahead of the first line, which otherwise waits a second or two for it.
    /// Only one voice stays loaded, since each takes a good share of memory.
    func preload(_ pack: VoicePack) {
        for other in engines.keys where other != pack {
            if let tts = engines.removeValue(forKey: other) { SherpaOnnxDestroyOfflineTts(tts) }
        }
        _ = try? engine(for: pack)
    }

    func unload(_ pack: VoicePack) {
        if let tts = engines.removeValue(forKey: pack) { SherpaOnnxDestroyOfflineTts(tts) }
        cache.removeAll()
        cacheOrder.removeAll()
    }

    private func engine(for pack: VoicePack) throws -> OpaquePointer {
        if let ready = engines[pack] { return ready }
        guard pack.isInstalled else { throw Failure.notInstalled }
        let dir = pack.folder.path
        var strings: [UnsafeMutablePointer<CChar>] = []
        defer { strings.forEach { free($0) } }
        func c(_ s: String) -> UnsafePointer<CChar> {
            let p = strdup(s)!
            strings.append(p)
            return UnsafePointer(p)
        }

        var config = SherpaOnnxOfflineTtsConfig()
        config.model.num_threads = 2
        config.model.provider = c("cpu")
        config.max_num_sentences = 1
        config.silence_scale = 0.2
        switch pack {
        case .main:
            config.model.supertonic.duration_predictor = c("\(dir)/duration_predictor.int8.onnx")
            config.model.supertonic.text_encoder = c("\(dir)/text_encoder.int8.onnx")
            config.model.supertonic.vector_estimator = c("\(dir)/vector_estimator.int8.onnx")
            config.model.supertonic.vocoder = c("\(dir)/vocoder.int8.onnx")
            config.model.supertonic.tts_json = c("\(dir)/tts.json")
            config.model.supertonic.unicode_indexer = c("\(dir)/unicode_indexer.bin")
            config.model.supertonic.voice_style = c("\(dir)/voice.bin")
        case .mandarin:
            config.model.vits.model = c("\(dir)/zh_CN-chaowen-medium.onnx")
            config.model.vits.tokens = c("\(dir)/tokens.txt")
            config.model.vits.lexicon = c("\(dir)/lexicon.txt")
            config.model.vits.noise_scale = 0.5
            config.model.vits.noise_scale_w = 0.333
            config.model.vits.length_scale = 1.0
        }
        guard let tts = SherpaOnnxCreateOfflineTts(&config) else { throw Failure.couldNotLoad }
        engines[pack] = tts
        return tts
    }

    /// The Mandarin voice only reads characters, so digits are written out first.
    nonisolated static func spellingOutNumbers(_ text: String) -> String {
        guard text.contains(where: { $0.isASCII && $0.isNumber }) else { return text }
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.numberStyle = .spellOut
        var result = ""
        var digits = ""
        func flush() {
            guard !digits.isEmpty else { return }
            if digits.count <= 9, let n = Int(digits), let words = formatter.string(from: NSNumber(value: n)) {
                result += words
            } else {
                result += digits.compactMap { Int(String($0)) }.compactMap { formatter.string(from: NSNumber(value: $0)) }.joined()
            }
            digits = ""
        }
        for ch in text {
            if ch.isASCII && ch.isNumber { digits.append(ch) } else { flush(); result.append(ch) }
        }
        flush()
        return result
    }

    /// A short pause before the line, so it doesn't clip on like a machine.
    private static func withBreath(_ samples: [Float], rate: Double) -> [Float] {
        [Float](repeating: 0, count: Int(rate * 0.12)) + samples
    }

    private func store(_ key: String, _ data: Data) {
        cache[key] = data
        touch(key)
        while cacheOrder.count > cacheLimit {
            cache.removeValue(forKey: cacheOrder.removeFirst())
        }
    }

    private func touch(_ key: String) {
        cacheOrder.removeAll { $0 == key }
        cacheOrder.append(key)
    }
}
