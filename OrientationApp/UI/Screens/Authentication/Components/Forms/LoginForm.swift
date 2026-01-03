//
//  LoginForm.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 03.01.2026.
//

import SwiftUI

struct LoginForm: View {
    @EnvironmentObject private var authenticationManager: AuthenticationManager
    @EnvironmentObject private var router: Router<AuthRoute>

    @Binding var isLoading: Bool
    let onLogin: (_ email: String, _ password: String) async -> Void

    @State private var email = ""
    @State private var password = ""

    @FocusState private var focused: Field?
    private enum Field { case email, password }

    private var canSubmit: Bool {
        authenticationManager.canLogin(email: email, password: password, isLoading: isLoading)
    }

    var body: some View {
        AuthCard {
            AuthField(
                title: L10n.Auth.Field.email,
                systemImage: Icons.Auth.email,
                text: $email,
                keyboardType: .emailAddress,
                textContentType: .username,
                submitLabel: .next,
                onSubmit: { focused = .password }
            )
            .focused($focused, equals: .email)

            AuthPasswordField(
                title: L10n.Auth.Field.password,
                systemImage: Icons.Auth.password,
                text: $password,
                textContentType: .password,
                submitLabel: .go,
                onSubmit: { Task { await onLogin(email, password) } }
            )
            .focused($focused, equals: .password)

            AuthPrimaryButton(title: L10n.Auth.Login.signInButton, isLoading: isLoading) {
                Task { await onLogin(email, password) }
            }
            .disabled(!canSubmit)
            .opacity(canSubmit ? 1 : 0.5)

            Button {
                router.navigate(to: .register)
            } label: {
                Text(L10n.Auth.Login.createAccountLink)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 4)
        }
        .padding(.top, 4)
    }
}
