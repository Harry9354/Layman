import Foundation
import Combine

@MainActor
final class SavedArticlesStore: ObservableObject {
    @Published private(set) var saved: [SavedArticle] = []
    /// List fetch only — must not block save/unsave.
    @Published private(set) var isLoading: Bool = false
    @Published var errorMessage: String?
    /// After a successful save, MainTabView switches to Saved tab.
    @Published var shouldShowSavedTab: Bool = false

    private let service = SavedArticlesService.shared

    func load() {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil

        Task {
            do {
                saved = try await service.fetchSaved()
            } catch {
                // If user isn't logged in, keep list empty silently.
                let desc = error.localizedDescription.lowercased()
                if desc.contains("session") || desc.contains("not logged") || desc.contains("unauthorized") {
                    saved = []
                    errorMessage = nil
                } else {
                    errorMessage = error.localizedDescription
                }
            }
            isLoading = false
        }
    }

    func isSaved(_ article: Article) -> Bool {
        let key = article.saveLink
        return saved.contains(where: { $0.link == key })
    }

    func toggleSave(_ article: Article) {
        let key = article.saveLink

        if let existing = saved.first(where: { $0.link == key }) {
            unsave(existing)
        } else {
            save(article)
        }
    }

    func save(_ article: Article) {
        errorMessage = nil

        Task {
            do {
                let inserted = try await service.save(article: article)
                if !saved.contains(where: { $0.id == inserted.id }) {
                    saved.insert(inserted, at: 0)
                }
                shouldShowSavedTab = true
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    func unsave(_ savedArticle: SavedArticle) {
        errorMessage = nil

        Task {
            do {
                try await service.unsave(savedId: savedArticle.id)
                saved.removeAll { $0.id == savedArticle.id }
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    func remove(at offsets: IndexSet) {
        for idx in offsets {
            if idx < saved.count {
                unsave(saved[idx])
            }
        }
    }
}

