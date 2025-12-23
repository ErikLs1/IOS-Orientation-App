//
//  HomeView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var authenticationManager: AuthenticationManager
    @State private var language: AppLanguage = .english

    var body: some View {
        VStack(spacing: 16) {
            UserProfileCard(
                firstName: authenticationManager.firstName,
                lastName: authenticationManager.lastName
            )
            
            LanguageCard(selected: $language)

            Button("Logout") { authenticationManager.logout() }
                .buttonStyle(.borderedProminent)
                .tint(Theme.orange)

            Spacer()
        }
        .padding()
    }
}

#Preview {
    HomeView()
}

