//
//  HomeView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        VStack(spacing: 16) {
            UserProfileCard(
                firstName: appState.firstName,
                lastName: appState.lastName
            )

            Button("Logout") { appState.logout() }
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
