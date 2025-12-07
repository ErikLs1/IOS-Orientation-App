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
            Text("Home")
            Button("Logout") { appState.logout() }
        }
        .font(.title)
        .padding()
    }
}

#Preview {
    HomeView()
}
