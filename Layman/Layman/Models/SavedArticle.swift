import Foundation

// Supabase table: saved_articles
struct SavedArticle: Identifiable, Codable, Equatable {
    let id: UUID
    let user_id: UUID
    let title: String
    let image_url: String?
    let link: String?
    let created_at: Date?
}

// Insert payload (server generates id/created_at)
struct NewSavedArticle: Codable {
    let user_id: UUID
    let title: String
    let image_url: String?
    let link: String?
}

