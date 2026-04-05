import Foundation
import Supabase

final class SavedArticlesService {
    static let shared = SavedArticlesService()
    private init() {}

    private var supabase: SupabaseClient { SupabaseManager.shared.client }

    func fetchSaved() async throws -> [SavedArticle] {
        let user = try await supabase.auth.user()
        let rows: [SavedArticle] = try await supabase
            .from("saved_articles")
            .select()
            .eq("user_id", value: user.id)
            .order("created_at", ascending: false)
            .execute()
            .value
        return rows
    }

    func save(article: Article) async throws -> SavedArticle {
        let user = try await supabase.auth.user()

        let payload = NewSavedArticle(
            user_id: user.id,
            title: article.title,
            image_url: article.image_url,
            link: article.saveLink
        )

        // Try insert + return inserted row
        do {
            let inserted: SavedArticle = try await supabase
                .from("saved_articles")
                .insert(payload)
                .select()
                .single()
                .execute()
                .value
            return inserted
        } catch {
            // If it already exists (unique constraint), fetch latest saved list and return the match.
            let saved = try await fetchSaved()
            if let match = saved.first(where: { $0.link == article.saveLink }) {
                return match
            }
            throw error
        }
    }

    func unsave(savedId: UUID) async throws {
        _ = try await supabase
            .from("saved_articles")
            .delete()
            .eq("id", value: savedId)
            .execute()
    }

    func unsaveByLink(_ link: String?) async throws {
        guard let link else { return }
        let user = try await supabase.auth.user()
        _ = try await supabase
            .from("saved_articles")
            .delete()
            .eq("user_id", value: user.id)
            .eq("link", value: link)
            .execute()
    }
}

