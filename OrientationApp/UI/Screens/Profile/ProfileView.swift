//
//  ProfileView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var authenticationManager: AuthenticationManager

    var body: some View {
        Text("Profile")
            .font(.title)
            .toolbar(.hidden, for: .tabBar) // ✅ hides bottom nav while on Profile
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        authenticationManager.logout()
                    } label: {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .font(.title3)
                    }
                    .accessibilityLabel("Logout")
                }
            }
    }
}

#Preview {
    ProfileView()
}
