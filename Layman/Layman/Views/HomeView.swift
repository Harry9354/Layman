//
//  HomeView.swift
//  Layman
//
//  Created by Hariom Kumar on 31/03/26.
//

import SwiftUI

struct HomeView: View {
    
    @State private var currentIndex = 0
    @EnvironmentObject private var savedStore: SavedArticlesStore

    @State var articles: [Article] = []
    @State private var loadError: String?

    private var featuredArticles: [Article] {
        Array(articles.prefix(5))
    }

    private func titleSnippet(_ title: String, maxWords: Int = 9) -> String {
        let words = title
            .replacingOccurrences(of: "\n", with: " ")
            .split(whereSeparator: { $0.isWhitespace })
        guard !words.isEmpty else { return title }
        let slice = words.prefix(max(1, min(maxWords, words.count)))
        return slice.joined(separator: " ")
    }

    private var carouselCardWidth: CGFloat {
        max(UIScreen.main.bounds.width - 32, 280)
    }

    @ViewBuilder
    private func featuredCarouselCard(article: Article, width: CGFloat) -> some View {
        let imageURL: URL? = {
            guard let s = article.image_url?.trimmingCharacters(in: .whitespacesAndNewlines), !s.isEmpty else {
                return nil
            }
            return URL(string: s)
        }()

        ZStack(alignment: .bottomLeading) {
            Group {
                if let imageURL {
                    AsyncImage(url: imageURL) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        case .empty:
                            ZStack {
                                Color(red: 0.88, green: 0.88, blue: 0.9)
                                ProgressView()
                            }
                        default:
                            ZStack {
                                Color(red: 0.88, green: 0.88, blue: 0.9)
                                Image(systemName: "photo")
                                    .font(.system(size: 40))
                                    .foregroundColor(.gray.opacity(0.6))
                            }
                        }
                    }
                } else {
                    ZStack {
                        Color(red: 0.88, green: 0.88, blue: 0.9)
                        Image(systemName: "photo")
                            .font(.system(size: 40))
                            .foregroundColor(.gray.opacity(0.6))
                    }
                }
            }
            .frame(width: width, height: 180)
            .clipped()
            .contentShape(Rectangle())

            LinearGradient(
                colors: [.clear, .black.opacity(0.65)],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)

            VStack(alignment: .leading, spacing: 6) {
                Text(titleSnippet(article.title, maxWords: 9))
                    .foregroundColor(.white)
                    .font(.headline)
                    .lineLimit(2)
                    .shadow(color: .black.opacity(0.35), radius: 2, x: 0, y: 1)

                Text("Business • Tech • Startups")
                    .foregroundColor(.white.opacity(0.85))
                    .font(.caption)
            }
            .padding()
        }
        .frame(width: width, height: 180)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func loadNews() async {
        do {
            let live = try await NewsService.shared.fetchNews()
            articles = live
            loadError = nil
        } catch {
            loadError = error.localizedDescription
            // Keep UI useful even when API key/network fails.
            if articles.isEmpty {
                articles = [
                    Article(title: "Startup funding rebounds as early-stage AI tools attract investors", image_url: nil, link: nil),
                    Article(title: "Tech giants race to ship practical AI features for businesses", image_url: nil, link: nil),
                    Article(title: "SaaS founders focus on profitability amid tighter venture markets", image_url: nil, link: nil),
                    Article(title: "Fintech startups expand in emerging markets with digital payments", image_url: nil, link: nil),
                    Article(title: "Cloud costs optimization becomes top priority for growth-stage teams", image_url: nil, link: nil)
                ]
            }
        }
    }
    
    var body: some View {
        
        NavigationStack {
            
            VStack {
                
                // 🔝 Header
                HStack {
                    Text("Layman")
                        .font(.system(size: 28, weight: .bold))
                    
                    Spacer()
                    
                    Image(systemName: "magnifyingglass")
                        .padding(10)
                        .background(Color.gray.opacity(0.2))
                        .clipShape(Circle())
                }
                .padding(.top, 24)
                .padding(.horizontal)
                
                
                ScrollView {
                    
                    VStack(alignment: .leading) {
                        if let loadError {
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.orange)
                                Text(loadError)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                                Spacer()
                                Button("Retry") {
                                    Task { await loadNews() }
                                }
                                .font(.caption)
                            }
                            .padding(.horizontal)
                            .padding(.top, 8)
                        }
                        
                        // 🔥 Carousel — full-width card, paging synced with dots
                        Group {
                            if featuredArticles.isEmpty {
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .fill(Color.gray.opacity(0.15))
                                    .frame(width: carouselCardWidth, height: 180)
                                    .frame(maxWidth: .infinity)
                            } else {
                                TabView(selection: $currentIndex) {
                                    ForEach(0..<featuredArticles.count, id: \.self) { idx in
                                        let article = featuredArticles[idx]
                                        NavigationLink(destination: ArticleDetailView(article: article)) {
                                            featuredCarouselCard(article: article, width: carouselCardWidth)
                                        }
                                        .buttonStyle(.plain)
                                        .tag(idx)
                                    }
                                }
                                .frame(height: 188)
                                .tabViewStyle(.page(indexDisplayMode: .never))
                                .onChange(of: articles.count) { _, _ in
                                    let n = featuredArticles.count
                                    if n == 0 { return }
                                    if currentIndex >= n {
                                        currentIndex = max(0, n - 1)
                                    }
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 24)
                        
                        
                        // 🔘 Page Indicator
                        HStack(spacing: 6) {
                            ForEach(0..<max(featuredArticles.count, 1), id: \.self) { index in
                                Capsule()
                                    .fill(index == currentIndex ? Color.orange : Color.gray.opacity(0.3))
                                    .frame(width: index == currentIndex ? 20 : 6, height: 6)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 8)
                        
                        
                        // 📌 Today's Picks
                        HStack {
                            Text("Today's Picks")
                                .font(.title3)
                                .fontWeight(.semibold)
                            
                            Spacer()
                            
                            Text("View All")
                                .foregroundColor(.orange)
                                .font(.subheadline)
                        }
                        .padding(.horizontal)
                        .padding(.top)
                        
                        
                        // 📄 Article List
                        VStack(spacing: 12) {
                            ForEach(articles) { article in
                                
                                NavigationLink(destination: ArticleDetailView(article: article)) {
                                    
                                    HStack {
                                        
                                        // ✅ FIXED IMAGE LOADING
                                        AsyncImage(url: URL(string: article.image_url ?? "")) { phase in
                                            switch phase {
                                            case .empty:
                                                ProgressView()
                                                
                                            case .success(let image):
                                                image
                                                    .resizable()
                                                    .scaledToFill()
                                                
                                            case .failure:
                                                Image(systemName: "photo")
                                                    .resizable()
                                                    .scaledToFit()
                                                    .padding(10)
                                                    .foregroundColor(.gray)
                                                
                                            @unknown default:
                                                EmptyView()
                                            }
                                        }
                                        .frame(width: 70, height: 70)
                                        .clipped()
                                        .cornerRadius(12)
                                        
                                        
                                        Text(article.title)
                                            .font(.subheadline)
                                            .lineLimit(3)
                                        
                                        Spacer()

                                        Button {
                                            savedStore.toggleSave(article)
                                        } label: {
                                            Image(systemName: savedStore.isSaved(article) ? "bookmark.fill" : "bookmark")
                                                .font(.system(size: 18, weight: .semibold))
                                                .symbolRenderingMode(.monochrome)
                                                .foregroundStyle(savedStore.isSaved(article) ? Color.orange : Color.gray.opacity(0.55))
                                                .padding(8)
                                                .background(Color.white.opacity(0.85))
                                                .clipShape(Circle())
                                        }
                                        .buttonStyle(.plain)
                                    }
                                    .padding()
                                    .background(Color(#colorLiteral(red: 0.95, green: 0.92, blue: 0.88, alpha: 1)))
                                    .cornerRadius(16)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .task { await loadNews() }
            .background(Color(#colorLiteral(red: 0.98, green: 0.96, blue: 0.92, alpha: 1)))
        }
    }
}

#Preview {
    HomeView()
}
