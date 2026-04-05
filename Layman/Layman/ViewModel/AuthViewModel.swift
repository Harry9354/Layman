//
//  AuthViewModel.swift
//  Layman
//
//  Created by Hariom Kumar on 02/04/26.
//

import Foundation
import Combine
import Supabase

@MainActor
class AuthViewModel: ObservableObject {
    
    @Published var email = ""
    @Published var password = ""
    @Published var isAuthenticated = false
    @Published var isCheckingAuth = true
    @Published var errorMessage: String?
    
    private let supabase = SupabaseManager.shared.client

    private var hasSupabaseConfig: Bool {
        let url = Secrets.value("SUPABASE_URL")
        let key = Secrets.value("SUPABASE_ANON_KEY")
        return !url.isEmpty && !key.isEmpty
    }

    init() {
        Task {
            await refreshAuthState()
        }
    }

    private func refreshAuthState() async {
        isCheckingAuth = true
        defer { isCheckingAuth = false }
        // Don't show "session missing" as an error in Login/Register UI.
        // If there's no session yet, we simply keep the user unauthenticated.
        errorMessage = nil
        isAuthenticated = false

        guard hasSupabaseConfig else {
            // Don't block app startup; just treat as logged out.
            return
        }

        // In the latest SupabaseSwift, relying on "session" can throw when missing.
        // The most reliable check is: can we fetch the current user?
        do {
            _ = try await supabase.auth.user()
            isAuthenticated = true
        } catch {
            // Not logged in yet (common case) — keep silent.
            let desc = error.localizedDescription.lowercased()
            if desc.contains("session") && (desc.contains("missing") || desc.contains("not found") || desc.contains("nil")) {
                isAuthenticated = false
                return
            }
            isAuthenticated = false
        }
    }
    
    // SIGN UP
    func signUp() async {
        guard hasSupabaseConfig else {
            errorMessage = "Missing Supabase config. Add SUPABASE_URL and SUPABASE_ANON_KEY to Layman/Secrets.plist."
            return
        }
        do {
            try await supabase.auth.signUp(
                email: email,
                password: password
            )
            await refreshAuthState()
        } catch {
            let desc = error.localizedDescription
            if desc.lowercased().contains("rate limit") {
                errorMessage = "Too many attempts. Please wait a bit and try again."
            } else {
                errorMessage = mapAuthError(desc)
            }
        }
    }
    
    // LOGIN
    func login() async {
        guard hasSupabaseConfig else {
            errorMessage = "Missing Supabase config. Add SUPABASE_URL and SUPABASE_ANON_KEY to Layman/Secrets.plist."
            return
        }
        do {
            try await supabase.auth.signIn(
                email: email,
                password: password
            )
            await refreshAuthState()
        } catch {
            errorMessage = mapAuthError(error.localizedDescription)
        }
    }
    
    // LOGOUT
    func logout() async {
        try? await supabase.auth.signOut()
        await refreshAuthState()
    }

    private func mapAuthError(_ raw: String) -> String {
        let lower = raw.lowercased()
        if lower.contains("invalid") && lower.contains("apikey") {
            return "Supabase key is invalid. Please re-check SUPABASE_ANON_KEY in Secrets.plist."
        }
        if lower.contains("failed") && lower.contains("url") {
            return "Supabase URL looks invalid. Please re-check SUPABASE_URL in Secrets.plist."
        }
        if lower.contains("email not confirmed") || lower.contains("confirm") && lower.contains("email") {
            return "Please confirm your email first, then login."
        }
        if lower.contains("invalid login credentials") {
            return "Invalid email or password."
        }
        return raw
    }
}
