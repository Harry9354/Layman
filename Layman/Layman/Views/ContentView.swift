//
//  ContentView.swift
//  Layman
//
//  Created by Hariom Kumar on 02/04/26.
//

import SwiftUI

struct ContentView: View {
    
    @StateObject private var viewModel = AuthViewModel()
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome: Bool = false
    
    var body: some View {
        
        Group {
            if viewModel.isCheckingAuth {
                ProgressView("Loading...")
            } else if viewModel.isAuthenticated {
                MainTabView()
            } else if !hasSeenWelcome {
                WelcomeView {
                    hasSeenWelcome = true
                }
            } else {
                LoginView(viewModel: viewModel)
            }
        }
    }
}

#Preview {
    ContentView()
}
