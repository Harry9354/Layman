//
//  ContentView.swift
//  Layman
//
//  Created by Hariom Kumar on 31/03/26.
//

import SwiftUI

struct ArticleDetailView: View {
    
    let article: Article
    @EnvironmentObject private var savedStore: SavedArticlesStore
    
    @Environment(\.dismiss) var dismiss
    @State private var currentIndex = 0
    @State private var showChat = false
    
    let cards = [
        "xAI recently raised $6 billion and is now raising more funding. The company wants to compete with big AI players like OpenAI and Google by building tools anyone can use.",
        
        "Elon Musk’s company is focusing on creating faster and more accessible AI systems. Their goal is to make AI useful for both developers and everyday users.",
        
        "With growing competition, xAI is pushing to stand out by offering simpler tools. This could make it easier for startups and individuals to build using AI."
    ]
    
    var body: some View {
        
        VStack(spacing: 0) {
            
            // 🔝 Top Bar
            HStack {
                
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .padding()
                        .background(Color.gray.opacity(0.2))
                        .clipShape(Circle())
                }
                
                Spacer()
                
                HStack(spacing: 16) {
                    
                    // 🔗 Open original link
                    if let link = article.link,
                       let url = URL(string: link) {
                        Link(destination: url) {
                            Image(systemName: "link")
                        }
                    }
                    
                    Button {
                        savedStore.toggleSave(article)
                    } label: {
                        Image(systemName: savedStore.isSaved(article) ? "bookmark.fill" : "bookmark")
                            .font(.system(size: 20, weight: .semibold))
                            .symbolRenderingMode(.monochrome)
                            .foregroundStyle(savedStore.isSaved(article) ? Color.orange : Color.gray)
                    }
                    .buttonStyle(.plain)

                    Image(systemName: "square.and.arrow.up")
                }
                .font(.title3)
            }
            .padding()
            
            
            ScrollView {
                
                VStack(alignment: .leading, spacing: 16) {
                    
                    // 📰 Title
                    Text(article.title)
                        .font(.system(size: 26, weight: .bold))
                        .lineLimit(2)
                    
                    
                    // 🖼 Image (FIXED)
                    AsyncImage(url: URL(string: article.image_url ?? "")) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        Color.gray.opacity(0.3)
                    }
                    .frame(height: 200)
                    .clipped()
                    .cornerRadius(16)
                    
                    
                    // 📄 Swipe Cards
                    TabView(selection: $currentIndex) {
                        ForEach(0..<cards.count, id: \.self) { index in
                            
                            Text(cards[index])
                                .font(.system(size: 16))
                                .foregroundColor(.black.opacity(0.8))
                                .padding()
                                .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
                                .background(Color(#colorLiteral(red: 0.95, green: 0.92, blue: 0.88, alpha: 1)))
                                .cornerRadius(16)
                                .padding(.horizontal)
                                .tag(index)
                        }
                    }
                    .frame(height: 180)
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    
                    
                    // 🔘 Indicator
                    HStack(spacing: 6) {
                        ForEach(0..<cards.count, id: \.self) { index in
                            Capsule()
                                .fill(index == currentIndex ? Color.orange : Color.gray.opacity(0.3))
                                .frame(width: index == currentIndex ? 20 : 6, height: 6)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal)
                .padding(.bottom, 8)
            }
            
            
            // 🔥 Ask Layman Button (extra bottom inset so tab bar doesn’t cover it)
            Button {
                showChat = true
            } label: {
                Text("✨ Ask Layman")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(30)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 88)
        }
        .background(Color(#colorLiteral(red: 0.98, green: 0.96, blue: 0.92, alpha: 1)))
        .navigationBarBackButtonHidden(true)
        .sheet(isPresented: $showChat) {
            ChatView()
        }
    }
}

#Preview {
    ArticleDetailView(
        article: Article(
            title: "Demo Title",
            image_url: nil,
            link: nil
        )
    )
}
