//
//  LoginView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router<AuthRoute>

    @State private var email = ""
    @State private var password = ""

    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""

    @FocusState private var focused: Field?
    private enum Field { case email, password }

    var body: some View {
        ZStack {
            AuthBackground()

            ScrollView {
                VStack(spacing: 18) {
                    header

                    AuthCard {
                        AuthField(
                            title: "Email",
                            systemImage: "envelope.fill",
                            text: $email,
                            keyboardType: .emailAddress,
                            textContentType: .username,
                            submitLabel: .next,
                            onSubmit: { focused = .password }
                        )
                        .focused($focused, equals: .email)

                        AuthField(
                            title: "Password",
                            systemImage: "lock.fill",
                            isSecure: true,
                            text: $password,
                            textContentType: .password,
                            submitLabel: .go,
                            onSubmit: { Task { await doLogin() } }
                        )
                        .focused($focused, equals: .password)

                        AuthPrimaryButton(title: "Sign In", isLoading: isLoading) {
                            Task { await doLogin() }
                        }
                        .disabled(!canSubmit)
                        .opacity(canSubmit ? 1 : 0.5)

                        Button {
                            router.navigate(to: .register)
                        } label: {
                            Text("Don’t have an account? **Create one**")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 4)
                    }
                    .padding(.top, 4)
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
        .onAppear { focused = .email }
    }

    private var header: some View {
        VStack(spacing: 10) {
            Image(systemName: "location.fill.viewfinder")
                .font(.system(size: 40, weight: .semibold))
                .foregroundStyle(Theme.orange)

            Text("Welcome back")
                .font(.largeTitle.bold())

            Text("Sign in to sync your sessions and continue tracking.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var canSubmit: Bool {
        !isLoading &&
        !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !password.isEmpty
    }

    @MainActor
    private func doLogin() async {
        guard canSubmit else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            try await appState.login(
                email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                password: password
            )
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}

