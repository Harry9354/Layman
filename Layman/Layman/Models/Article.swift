//
//  Article.swift
//  Layman
//
//  Created by Hariom Kumar on 31/03/26.
//

import Foundation

struct Article: Identifiable, Decodable {
    let id = UUID()
    let title: String
    let image_url: String?
    let link: String?

    /// Stable key for Supabase `saved_articles.link` when API omits URL or link is blank.
    var saveLink: String {
        if let l = link?.trimmingCharacters(in: .whitespacesAndNewlines), !l.isEmpty {
            return l
        }
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let b64 = Data(t.utf8).base64EncodedString()
        return "layman://title/\(b64)"
    }
}
