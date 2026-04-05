//
//  RegisterView.swift
//  Layman
//
//  Created by Hariom Kumar on 02/04/26.
//

import SwiftUI

struct RegisterView: View {
    
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: AuthViewModel
    
    @State private var name = ""
    
    var body: some View {
        
        ZStack {
            
            // 🌈 Background Gradient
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
                Text("Create Account")
                    .font(.system(size: 28, weight: .bold))
                
                // 👤 Name
                TextField("Full Name", text: $name)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                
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
                
                // 🔘 Sign Up Button
                Button {
                    Task {
                        await handleRegister()
                    }
                } label: {
                    Text("Sign Up")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.black)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                
                // 🔁 Back to Login
                Button {
                    dismiss()
                } label: {
                    Text("Already have an account? Login")
                        .font(.footnote)
                        .foregroundColor(.black.opacity(0.7))
                }
                
                Spacer()
            }
            .padding()
        }
        .navigationBarBackButtonHidden(true)
    }
    
    // 🧠 Validation + Supabase Signup
    func handleRegister() async {
        
        if name.isEmpty || viewModel.email.isEmpty || viewModel.password.isEmpty {
            viewModel.errorMessage = "Please fill all fields"
            return
        }
        
        if viewModel.password.count < 6 {
            viewModel.errorMessage = "Password must be at least 6 characters"
            return
        }
        
        viewModel.errorMessage = nil
        
        await viewModel.signUp()
    }
}

#Preview {
    RegisterView(viewModel: AuthViewModel())
}

