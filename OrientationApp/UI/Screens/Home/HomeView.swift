//
//  HomeView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var authenticationManager: AuthenticationManager
    @EnvironmentObject private var languageManager: LanguageManager

    var body: some View {
        VStack(spacing: 16) {
            UserProfileCard(
                firstName: authenticationManager.firstName,
                lastName: authenticationManager.lastName
            )
            
            LanguageCard(
                selected: Binding(
                    get: { languageManager.language },
                    set: { languageManager.language = $0 }
                )
            )

            Button(L10n.Home.logoutButton) { authenticationManager.logout() }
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

