//
//  SupabaseManager.swift
//  Layman
//
//  Created by Hariom Kumar on 02/04/26.
//

import Foundation
import Supabase

class SupabaseManager {
    
    static let shared = SupabaseManager()
    
    let client: SupabaseClient
    
    private init() {
        let urlString = Secrets.value("SUPABASE_URL")
        let anonKey = Secrets.value("SUPABASE_ANON_KEY")

        guard let url = URL(string: urlString), !anonKey.isEmpty else {
            // Keep app running in previews/dev; auth calls will fail with a clear message later.
            client = SupabaseClient(supabaseURL: URL(string: "https://example.com")!, supabaseKey: "missing")
            return
        }

        client = SupabaseClient(
            supabaseURL: url,
            supabaseKey: anonKey
        )
    }
}
