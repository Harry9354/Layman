import Foundation

// Simple AI chat service.
// Recommendation: API key device me hardcode na karein; production me backend proxy use karein.
final class AIChatService {
    static let shared = AIChatService()
    private init() {}

    private var apiKey: String { Secrets.value("GEMINI_API_KEY") }
    
    private let endpoint = "https://generativelanguage.googleapis.com/v1/models/gemini-1.5-flash:generateContent"

    func generateAnswer(messages: [Message]) async throws -> String {
        guard !apiKey.isEmpty else {
            throw NSError(domain: "AIChatService", code: -1, userInfo: [
                NSLocalizedDescriptionKey: "Missing GEMINI_API_KEY. Add it to Layman/Secrets.plist (see Secrets.example.plist)."
            ])
        }
        
        struct RequestBody: Codable {
            struct Content: Codable {
                struct Part: Codable {
                    let text: String
                }
                let parts: [Part]
            }
            let contents: [Content]
        }

        struct Response: Codable {
            struct Candidate: Codable {
                struct Content: Codable {
                    struct Part: Codable {
                        let text: String
                    }
                    let parts: [Part]
                }
                let content: Content
            }
            let candidates: [Candidate]
        }

        // Combine chat history into one prompt
        let fullText = messages.map { msg in
            "\(msg.isUser ? "User" : "AI"): \(msg.text)"
        }.joined(separator: "\n")

        let body = RequestBody(
            contents: [
                .init(parts: [.init(text: fullText)])
            ]
        )

        var components = URLComponents(string: endpoint)!
        components.queryItems = [
            URLQueryItem(name: "key", value: apiKey)
        ]

        var request = URLRequest(url: components.url!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            let raw = String(data: data, encoding: .utf8) ?? ""
            // Make common Gemini errors readable in UI.
            if raw.lowercased().contains("quota") || raw.lowercased().contains("billing") {
                throw NSError(domain: "GeminiError", code: -1, userInfo: [
                    NSLocalizedDescriptionKey: "AI quota/billing issue. Please enable billing or use a different Gemini API key."
                ])
            }
            throw NSError(domain: "GeminiError", code: -1, userInfo: [
                NSLocalizedDescriptionKey: raw
            ])
        }

        let decoded = try JSONDecoder().decode(Response.self, from: data)

        return decoded.candidates.first?.content.parts.first?.text ?? "No response"
    }
}
