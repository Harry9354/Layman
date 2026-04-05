//
//  NewsService.swift
//  Layman
//
//  Created by Hariom Kumar on 02/04/26.
//

import Foundation

class NewsService {
    
    static let shared = NewsService()
    
    func fetchNews() async throws -> [Article] {
        let apiKey: String = Secrets.value("NEWSDATA_API_KEY")
        guard !apiKey.isEmpty else {
            throw NSError(domain: "NewsService", code: -1, userInfo: [
                NSLocalizedDescriptionKey: "Missing NewsData API key. Add it to Secrets.plist."
            ])
        }

        // ✅ SHORT & SAFE QUERY (VERY IMPORTANT)
        let query = "startup OR technology OR business"
        
        // ✅ Encode properly
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "startup"
        
        // ✅ CLEAN URL
        let urlString = "https://newsdata.io/api/1/latest?apikey=\(apiKey)&language=en&q=\(encodedQuery)"
        
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)

        if let http = response as? HTTPURLResponse,
           !(200...299).contains(http.statusCode) {
            let raw = String(data: data, encoding: .utf8) ?? "<no body>"
            throw NSError(domain: "NewsService", code: http.statusCode, userInfo: [
                NSLocalizedDescriptionKey: "News API error (\(http.statusCode)): \(raw)"
            ])
        }

        do {
            let decoded = try JSONDecoder().decode(NewsDataAPIResponse.self, from: data)
            let rows = decoded.results ?? []

            return rows.map {
                Article(
                    title: $0.title ?? "No Title",
                    image_url: $0.image_url,
                    link: $0.link
                )
            }
        } catch {
            let raw = String(data: data, encoding: .utf8) ?? "<unreadable>"
            throw NSError(domain: "NewsService", code: -2, userInfo: [
                NSLocalizedDescriptionKey: "Failed to decode news data. Raw response:\n\(raw)"
            ])
        }
    }
}

// MARK: - NewsData.io JSON (kept in this file so it always compiles with NewsService)
private struct NewsDataAPIResponse: Decodable {
    let results: [NewsDataArticleRow]?
}

private struct NewsDataArticleRow: Decodable {
    let title: String?
    let image_url: String?
    let link: String?
}
