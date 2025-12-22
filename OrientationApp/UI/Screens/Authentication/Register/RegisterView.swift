//
//  RegisterView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI

struct RegisterView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router<AuthRoute>

    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var password = ""

    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        ZStack {
            AuthBackground()

            ScrollView {
                VStack(spacing: 18) {
                    header

                    AuthCard {
                        AuthField(
                            title: "First name",
                            systemImage: "person.fill",
                            text: $firstName, submitLabel: .next
                        )
                        AuthField(
                            title: "Last name",
                            systemImage: "person.fill",
                            text: $lastName,
                            submitLabel: .next
                        )

                        AuthField(
                            title: "Email",
                            systemImage: "envelope.fill",
                            text: $email,
                            keyboardType: .emailAddress,
                            textContentType: .username,
                            submitLabel: .next
                        )

                        AuthField(
                            title: "Password",
                            systemImage: "lock.fill",
                            isSecure: true,
                            text: $password,
                            textContentType: .newPassword,
                            submitLabel: .go,
                            onSubmit: { Task { await doRegister() } }
                        )

                        AuthPrimaryButton(title: "Create Account", isLoading: isLoading) {
                            Task { await doRegister() }
                        }
                        .disabled(!canSubmit)
                        .opacity(canSubmit ? 1 : 0.5)

                        Button {
                            router.back()
                        } label: {
                            Text("Already have an account? **Sign in**")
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
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    router.back()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                }
            }
        }
        .alert("Register failed", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }

    private var header: some View {
        VStack(spacing: 10) {
            Image(systemName: "person.crop.circle.badge.plus")
                .font(.system(size: 40, weight: .semibold))
                .foregroundStyle(Theme.orange)

            Text("Create account")
                .font(.largeTitle.bold())

            Text("Join to save and sync your tracked sessions.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var canSubmit: Bool {
        !isLoading &&
        !firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        password.count >= 6
    }

    @MainActor
    private func doRegister() async {
        guard canSubmit else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            try await appState.register(
                email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                password: password,
                firstName: firstName.trimmingCharacters(in: .whitespacesAndNewlines),
                lastName: lastName.trimmingCharacters(in: .whitespacesAndNewlines)
            )
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}

