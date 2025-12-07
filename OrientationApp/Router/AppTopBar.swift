//
//  AppTopBar.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI

struct AppTopBar: ViewModifier {
    func body(content: Content) -> some View {
        content
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    NavigationLink {
                        ProfileView()
                    } label: {
                        Image(systemName: "person.crop.circle.fill")
                            .font(.title3)
                    }
                    .accessibilityLabel("Profile")
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        // TODO: notifications UI later
                    } label: {
                        Image(systemName: "bell.fill")
                            .font(.title3)
                    }
                    .accessibilityLabel("Notifications")
                }
            }
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarBackground(Color(.systemBackground), for: .navigationBar)
    }
}

extension View {
    func appTopBar() -> some View { modifier(AppTopBar()) }
}

