//
//  TabView.swift
//  Layman
//
//  Created by Hariom Kumar on 31/03/26.
//

import SwiftUI

struct MainTabView: View {
    
    @State private var selectedTab = 0
    @StateObject private var savedStore = SavedArticlesStore()
    
    var body: some View {
        Group {
            switch selectedTab {
            case 0:
                HomeView()
            case 1:
                SavedView()
            case 2:
                ProfileView()
            default:
                HomeView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            CustomTabBar(selectedTab: $selectedTab)
                .padding(.horizontal, 10)
                .padding(.top, 6)
                .padding(.bottom, 2)
                .background(.ultraThinMaterial)
        }
        .ignoresSafeArea(.keyboard)
        .environmentObject(savedStore)
        .onAppear {
            savedStore.load()
        }
        .onChange(of: savedStore.shouldShowSavedTab) { _, show in
            if show {
                selectedTab = 1
                savedStore.shouldShowSavedTab = false
            }
        }
    }
}
struct CustomTabBar: View {
    
    @Binding var selectedTab: Int
    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .frame(height: 0.5)
                .foregroundColor(.gray.opacity(0.2))

            HStack(spacing: 12) {
                TabItem(icon: "house.fill", title: "Home", index: 0, selectedTab: $selectedTab)
                TabItem(icon: "bookmark.fill", title: "Saved", index: 1, selectedTab: $selectedTab)
                TabItem(icon: "person.fill", title: "Profile", index: 2, selectedTab: $selectedTab)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
        }
    }
}
    

struct TabItem: View {
    
    let icon: String
    let title: String
    let index: Int
    
    @Binding var selectedTab: Int
    
    var isSelected: Bool {
        selectedTab == index
    }
    
    var body: some View {
        
        Button {
            selectedTab = index
        } label: {
            
            VStack(spacing: 4) {
                
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .semibold)) // bigger icon
                
                Text(title)
                    .font(.system(size: 12, weight: .semibold)) // bigger text
            }
            .foregroundColor(isSelected ? .orange : .gray)
            .frame(width: 90, height: 52) // bigger tap target
        }
    }
}
#Preview {
    MainTabView()
}
