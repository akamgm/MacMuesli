import Foundation

/// Summarises a transcript via the Anthropic Messages API.
/// Falls back gracefully if no API key is configured.
actor SummarizationService {

    struct Summary {
        var title: String
        var summary: String
        var speakers: Int
    }

    private let apiKey: String?

    init(apiKey: String? = nil) {
        // Accept explicit key or pull from environment / UserDefaults
        self.apiKey = apiKey
            ?? ProcessInfo.processInfo.environment["ANTHROPIC_API_KEY"]
            ?? UserDefaults.standard.string(forKey: "anthropicApiKey")
    }

    func summarise(transcript: String) async throws -> Summary {
        guard let key = apiKey, !key.isEmpty else {
            // No key — return a minimal stub so the app still works
            return Summary(
                title: "Untitled",
                summary: "(No summary — add an Anthropic API key in Settings.)",
                speakers: 1
            )
        }

        let prompt = """
        Below is a transcript of a recorded conversation.

        \(transcript)

        Respond with ONLY a JSON object, no markdown. Use exactly these keys:
        {"title": "1-5 word Title Case name", "summary": "2-4 sentence summary", "speakers": 1}
        """

        let body: [String: Any] = [
            "model": "claude-3-5-haiku-20241022",
            "max_tokens": 512,
            "messages": [["role": "user", "content": prompt]],
        ]

        var req = URLRequest(url: URL(string: "https://api.anthropic.com/v1/messages")!)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue(key, forHTTPHeaderField: "x-api-key")
        req.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: req)

        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw SummarizationError.apiError(String(data: data, encoding: .utf8) ?? "unknown")
        }

        return try parseResponse(data: data)
    }

    // MARK: - Parsing

    private func parseResponse(data: Data) throws -> Summary {
        guard
            let outer = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let content = (outer["content"] as? [[String: Any]])?.first,
            let text = content["text"] as? String,
            let inner = try? JSONSerialization.jsonObject(
                with: Data(text.utf8)
            ) as? [String: Any]
        else {
            throw SummarizationError.parseError
        }

        return Summary(
            title: inner["title"] as? String ?? "Untitled",
            summary: inner["summary"] as? String ?? "",
            speakers: inner["speakers"] as? Int ?? 1
        )
    }

    enum SummarizationError: Error, LocalizedError {
        case apiError(String)
        case parseError

        var errorDescription: String? {
            switch self {
            case .apiError(let msg): return "API error: \(msg)"
            case .parseError: return "Could not parse summary response"
            }
        }
    }
}
