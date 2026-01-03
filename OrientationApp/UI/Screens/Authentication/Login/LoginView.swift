//
//  LoginView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var authenticationManager: AuthenticationManager

    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        ZStack {

            ScrollView {
                VStack(spacing: 18) {
                    // HEADER
                    VStack(spacing: 10) {
                        Image(systemName: Icons.Auth.headerLogin)
                            .font(.system(size: 40, weight: .semibold))
                            .foregroundStyle(Theme.orange)

                        Text(L10n.Auth.Login.welcomeBackHeading)
                            .font(.largeTitle.bold())
                    }

                    // FORM
                    LoginForm(isLoading: $isLoading) { email, password in
                        await performLogin(email: email, password: password)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 48)
                .padding(.bottom, 24)
            }
        }
        .tint(Theme.orange)
        .navigationBarBackButtonHidden(true)
        .alert("Login failed", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }

    private func performLogin(email: String, password: String) async {
        isLoading = true
        defer { isLoading = false }

        do {
            try await authenticationManager.login(email: email, password: password)
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}

