//
//  RegisterForm.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 03.01.2026.
//

import SwiftUI

struct RegisterForm: View {
    @EnvironmentObject private var authenticationManager: AuthenticationManager
    @EnvironmentObject private var router: Router<AuthRoute>

    @Binding var isLoading: Bool
    let onRegister: (
        _ firstName: String,
        _ lastName: String,
        _ email: String,
        _ password: String,
        _ confirmPassword: String
    ) async -> Void

    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""

    private var canSubmit: Bool {
        authenticationManager.canRegister(
            firstName: firstName,
            lastName: lastName,
            email: email,
            password: password,
            confirmPassword: confirmPassword,
            isLoading: isLoading
        )
    }

    var body: some View {
        AuthCard {
            AuthField(
                title: L10n.Auth.Field.firstName,
                systemImage: Icons.Auth.person,
                text: $firstName,
                submitLabel: .next
            )

            AuthField(
                title: L10n.Auth.Field.lastName,
                systemImage: Icons.Auth.person,
                text: $lastName,
                submitLabel: .next
            )

            AuthField(
                title: L10n.Auth.Field.email,
                systemImage: Icons.Auth.email,
                text: $email,
                keyboardType: .emailAddress,
                textContentType: .username,
                submitLabel: .next
            )

            AuthPasswordField(
                title: L10n.Auth.Field.password,
                systemImage: Icons.Auth.password,
                text: $password,
                textContentType: .newPassword,
                submitLabel: .next
            )

            AuthPasswordField(
                title: L10n.Auth.Field.confirmPaswword,
                systemImage: Icons.Auth.password,
                text: $confirmPassword,
                textContentType: .newPassword,
                submitLabel: .go,
                onSubmit: { Task { await onRegister(firstName, lastName, email, password, confirmPassword) } }
            )

            AuthPrimaryButton(title: L10n.Auth.Register.createAccountButton, isLoading: isLoading) {
                Task { await onRegister(firstName, lastName, email, password, confirmPassword) }
            }
            .disabled(!canSubmit)
            .opacity(canSubmit ? 1 : 0.5)

            Button {
                router.back()
            } label: {
                Text(L10n.Auth.Register.signInLink)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 4)
        }
        .padding(.top, 4)
    }
}
