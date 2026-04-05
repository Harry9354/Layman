//
//  ProfileView.swift
//  Layman
//
//  Created by Hariom Kumar on 31/03/26.
//

import SwiftUI

struct ProfileView: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("Name")
            Text("email@example.com")

            Button("Sign Out") {}
                .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}


#Preview {
    ProfileView()
}
