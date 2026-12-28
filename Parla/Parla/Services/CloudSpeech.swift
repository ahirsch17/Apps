import AVFoundation
import Foundation

/// Speech recognition for languages iPhone can't hear on its own (Tagalog today).
/// The learner's audio is sent to OpenAI, so it only runs with their own key and after they said yes.

/// Whether a language needs the cloud, and whether this phone is ready to use it.
extension Language {
    /// iOS has no Filipino speech recognizer, so Tagalog is heard by OpenAI instead.
    var needsCloudSpeech: Bool { self == .tagalog }

    /// ISO 639-1 code OpenAI expects for the spoken language.
    var cloudSpeechCode: String {
        switch self {
        case .tagalog: return "tl"
        default: return rawValue
        }
    }
}

enum CloudSpeech {
    /// True when the learner has saved a key and agreed to send speech to OpenAI.
    static var isReady: Bool {
        hasKey && AIDataConsent.isGranted
    }

    static var hasKey: Bool {
        !(KeychainService.load() ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static let notReadyMessage = "Tagalog needs your OpenAI key and your OK to send speech. Open Settings to set them up."
}

/// Collects microphone audio and watches for the end of an utterance. Called from the audio thread.
final class CloudCapture: @unchecked Sendable {
    struct Status {
        var heardSpeech: Bool
        var quietFor: TimeInterval
        var duration: TimeInterval
    }

    private let lock = NSLock()
    private var samples: [Float] = []
    private var sampleRate: Double = 44100
    private var noiseFloor: Float = 0.004
    private var calibratedFrames = 0
    private var heardSpeech = false
    private var lastLoud = Date()
    private var startedAt = Date()

    func reset() {
        lock.lock()
        samples = []
        noiseFloor = 0.004
        calibratedFrames = 0
        heardSpeech = false
        lastLoud = Date()
        startedAt = Date()
        lock.unlock()
    }

    func append(_ buffer: AVAudioPCMBuffer) {
        guard buffer.floatChannelData != nil else { return }
        let count = Int(buffer.frameLength)
        guard count > 0 else { return }
        var mono = [Float](repeating: 0, count: count)
        let channels = Int(buffer.format.channelCount)
        for c in 0..<channels {
            let data = buffer.floatChannelData![c]
            for i in 0..<count { mono[i] += data[i] / Float(channels) }
        }
        var sum: Float = 0
        for v in mono { sum += v * v }
        let rms = (sum / Float(count)).squareRoot()

        lock.lock()
        sampleRate = buffer.format.sampleRate
        samples.append(contentsOf: mono)
        // The first few buffers are the room before anyone speaks. That sets how loud "quiet" is.
        if calibratedFrames < 8 {
            noiseFloor = calibratedFrames == 0 ? rms : min(noiseFloor, rms)
            calibratedFrames += 1
        }
        let threshold = max(0.012, noiseFloor * 3)
        if rms > threshold {
            heardSpeech = true
            lastLoud = Date()
        }
        lock.unlock()
    }

    func status() -> Status {
        lock.lock()
        defer { lock.unlock() }
        return Status(
            heardSpeech: heardSpeech,
            quietFor: Date().timeIntervalSince(lastLoud),
            duration: Date().timeIntervalSince(startedAt)
        )
    }

    /// The recording as 16 kHz mono 16-bit WAV, ready to upload.
    func takeWAV() -> Data {
        lock.lock()
        let copy = samples
        let rate = sampleRate
        lock.unlock()
        return WAVEncoder.encode(samples: copy, sampleRate: rate, targetRate: 16000)
    }
}

enum WAVEncoder {
    /// Averages groups of samples down to the target rate, which is a simple low-pass and plenty for speech.
    static func encode(samples: [Float], sampleRate: Double, targetRate: Int) -> Data {
        let ratio = max(sampleRate / Double(targetRate), 1)
        let outCount = Int(Double(samples.count) / ratio)
        var pcm = [Int16](repeating: 0, count: outCount)
        for i in 0..<outCount {
            let start = Int(Double(i) * ratio)
            let end = min(max(Int(Double(i + 1) * ratio), start + 1), samples.count)
            var acc: Float = 0
            for j in start..<end { acc += samples[j] }
            let avg = acc / Float(end - start)
            pcm[i] = Int16(max(-1, min(1, avg)) * Float(Int16.max))
        }
        var data = Data()
        let byteCount = UInt32(pcm.count * 2)
        func put32(_ v: UInt32) { var x = v.littleEndian; data.append(Data(bytes: &x, count: 4)) }
        func put16(_ v: UInt16) { var x = v.littleEndian; data.append(Data(bytes: &x, count: 2)) }
        data.append("RIFF".data(using: .ascii)!)
        put32(36 + byteCount)
        data.append("WAVE".data(using: .ascii)!)
        data.append("fmt ".data(using: .ascii)!)
        put32(16)
        put16(1)
        put16(1)
        put32(UInt32(targetRate))
        put32(UInt32(targetRate * 2))
        put16(2)
        put16(16)
        data.append("data".data(using: .ascii)!)
        put32(byteCount)
        pcm.withUnsafeBufferPointer { data.append(Data(buffer: $0)) }
        return data
    }
}

enum CloudTranscriber {
    enum Failure: LocalizedError {
        case notReady
        case api(String)
        case badResponse

        var errorDescription: String? {
            switch self {
            case .notReady: return CloudSpeech.notReadyMessage
            case .api(let message): return message
            case .badResponse: return "Couldn't read the speech result. Try again."
            }
        }
    }

    /// Turns a WAV recording into text. `gpt-transcribe` is OpenAI's current file transcription model.
    static func transcribe(wav: Data, language: Language, hints: [String]) async throws -> String {
        guard CloudSpeech.isReady, let key = KeychainService.load() else { throw Failure.notReady }
        let boundary = "parla-\(UUID().uuidString)"
        var body = Data()
        func field(_ name: String, _ value: String) {
            body.append("--\(boundary)\r\nContent-Disposition: form-data; name=\"\(name)\"\r\n\r\n\(value)\r\n".data(using: .utf8)!)
        }
        field("model", "gpt-transcribe")
        field("languages[]", language.cloudSpeechCode)
        // Phrases the lesson expects help it spell them right. Keywords can't hold angle brackets or line breaks.
        let keywords = hints
            .map { $0.replacingOccurrences(of: "…", with: "").trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && !$0.contains("<") && !$0.contains(">") && !$0.contains("\n") && !$0.contains("\r") }
            .prefix(20)
        for word in keywords { field("keywords[]", word) }
        body.append("--\(boundary)\r\nContent-Disposition: form-data; name=\"file\"; filename=\"speech.wav\"\r\nContent-Type: audio/wav\r\n\r\n".data(using: .utf8)!)
        body.append(wav)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)

        var request = URLRequest(url: URL(string: "https://api.openai.com/v1/audio/transcriptions")!)
        request.httpMethod = "POST"
        request.timeoutInterval = 30
        request.setValue("Bearer \(key.trimmingCharacters(in: .whitespacesAndNewlines))", forHTTPHeaderField: "Authorization")
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.httpBody = body

        let (data, response) = try await OpenAIService.session.data(for: request)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let error = json["error"] as? [String: Any],
               let message = error["message"] as? String {
                throw Failure.api(message)
            }
            throw Failure.api("Speech service error (HTTP \(http.statusCode)).")
        }
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let text = json["text"] as? String else { throw Failure.badResponse }
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
