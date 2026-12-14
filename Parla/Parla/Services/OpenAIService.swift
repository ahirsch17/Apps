import Foundation

enum OpenAIError: LocalizedError {
    case missingKey, consentRequired, badResponse, api(String)
    var errorDescription: String? {
        switch self {
        case .missingKey: return "Turn on Free talk in Settings to talk freely."
        case .consentRequired: return "Turn on \"Send to OpenAI\" in Settings to get tutor replies."
        case .badResponse: return "Couldn't read the tutor response."
        case .api(let m): return m
        }
    }
}

struct OpenAIService {
    func chat(
        apiKey: String,
        model: String,
        system: String,
        messages: [(role: String, content: String)],
        temperature: Double = 0.7,
        maxTokens: Int = 220
    ) async throws -> String {
        // Nothing leaves the phone until the player has said yes to sending it.
        guard AIDataConsent.isGranted else { throw OpenAIError.consentRequired }
        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else { throw OpenAIError.missingKey }

        var req = URLRequest(url: URL(string: "https://api.openai.com/v1/chat/completions")!)
        req.httpMethod = "POST"
        req.timeoutInterval = 45
        req.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")

        var payloadMessages: [[String: String]] = [["role": "system", "content": system]]
        payloadMessages += messages.map { ["role": $0.role, "content": $0.content] }

        let body: [String: Any] = [
            "model": model,
            "temperature": temperature,
            "max_tokens": maxTokens,
            "response_format": ["type": "json_object"],
            "messages": payloadMessages
        ]
        req.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, resp) = try await URLSession.shared.data(for: req)
        if let http = resp as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            if let j = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let err = j["error"] as? [String: Any],
               let msg = err["message"] as? String {
                throw OpenAIError.api(msg)
            }
            throw OpenAIError.api("HTTP \(http.statusCode)")
        }
        guard
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
            let choices = json["choices"] as? [[String: Any]],
            let message = choices.first?["message"] as? [String: Any],
            let content = message["content"] as? String
        else { throw OpenAIError.badResponse }
        return content
    }

    func decodeTurn(_ content: String) throws -> TutorTurn {
        guard let data = content.data(using: .utf8) else { throw OpenAIError.badResponse }
        return try JSONDecoder().decode(TutorTurn.self, from: data)
    }

    func decodeReport(_ content: String) throws -> CallReport {
        guard let data = content.data(using: .utf8) else { throw OpenAIError.badResponse }
        return try JSONDecoder().decode(CallReport.self, from: data)
    }
}

/// Explicit permission to send what the player types or says to OpenAI.
/// Off by default. OpenAI calls check this first and throw until it's on.
enum AIDataConsent {
    private static let key = "aiDataConsent.v1"

    static var isGranted: Bool {
        UserDefaults.standard.bool(forKey: key)
    }

    static func set(_ granted: Bool) {
        UserDefaults.standard.set(granted, forKey: key)
    }
}
