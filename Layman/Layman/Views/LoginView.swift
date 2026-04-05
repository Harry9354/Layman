//
//  LoginView.swift
//  Layman
//
//  Created by Hariom Kumar on 02/04/26.
//

import SwiftUI

struct LoginView: View {
    
    @ObservedObject var viewModel: AuthViewModel
    
    var body: some View {
        
        NavigationView {
            
            ZStack {
                
                // 🌈 Background Gradient (same as Register)
                LinearGradient(
                    colors: [
                        Color(red: 1.0, green: 0.85, blue: 0.75),
                        Color.orange
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                
                VStack(spacing: 20) {
                    
                    Spacer()
                    
                    // 📰 Title
                    Text("Welcome Back")
                        .font(.system(size: 28, weight: .bold))
                    
                    // 📧 Email
                    TextField("Email", text: $viewModel.email)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    
                    // 🔒 Password
                    SecureField("Password", text: $viewModel.password)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    
                    // ❗ Error
                    if let error = viewModel.errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                    
                    // 🔘 Login Button
                    Button {
                        Task {
                            await handleLogin()
                        }
                    } label: {
                        Text("Login")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.black)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    
                    // 🔗 Go to Register
                    NavigationLink {
                        RegisterView(viewModel: viewModel)
                    } label: {
                        Text("Don't have an account? Sign Up")
                            .font(.footnote)
                            .foregroundColor(.black.opacity(0.7))
                    }
                    
                    Spacer()
                }
                .padding()
            }
        }
    }
    
    // 🧠 Validation + Supabase Login
    func handleLogin() async {
        
        if viewModel.email.isEmpty || viewModel.password.isEmpty {
            viewModel.errorMessage = "Please fill all fields"
            return
        }
        
        viewModel.errorMessage = nil
        
        await viewModel.login()
    }
}

#Preview {
    LoginView(viewModel: AuthViewModel())
}

