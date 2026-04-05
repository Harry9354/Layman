//
//  SavedView.swift
//  Layman
//
//  Created by Hariom Kumar on 31/03/26.
//

import SwiftUI

struct SavedView: View {
    @EnvironmentObject private var savedStore: SavedArticlesStore

    var body: some View {
        NavigationStack {
            List {
                if savedStore.isLoading {
                    HStack {
                        Spacer()
                        ProgressView()
                        Spacer()
                    }
                }

                if let error = savedStore.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                }

                if savedStore.saved.isEmpty && !savedStore.isLoading {
                    Text("No saved news yet.")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(savedStore.saved) { item in
                        NavigationLink {
                            ArticleDetailView(
                                article: Article(
                                    title: item.title,
                                    image_url: item.image_url,
                                    link: item.link
                                )
                            )
                        } label: {
                            HStack(spacing: 12) {
                                AsyncImage(url: URL(string: item.image_url ?? "")) { image in
                                    image
                                        .resizable()
                                        .scaledToFill()
                                } placeholder: {
                                    Color.gray.opacity(0.2)
                                }
                                .frame(width: 60, height: 60)
                                .cornerRadius(12)

                                Text(item.title)
                                    .font(.subheadline)
                                    .lineLimit(3)

                                Spacer()

                                Button {
                                    savedStore.unsave(item)
                                } label: {
                                    Image(systemName: "bookmark.fill")
                                        .foregroundColor(.orange)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.vertical, 6)
                        }
                    }
                    .onDelete(perform: savedStore.remove)
                }
            }
            .navigationTitle("Saved")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        savedStore.load()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .onAppear {
                savedStore.load()
            }
        }
    }
}

#Preview {
    SavedView()
}
