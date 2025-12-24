//
//  LoginView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var authenticationManager: AuthenticationManager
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
                    // HEADER
                    VStack(spacing: 10) {
                        Image(systemName: "location.fill.viewfinder")
                            .font(.system(size: 40, weight: .semibold))
                            .foregroundStyle(Theme.orange)
                        
                        Text("Welcome back")
                            .font(.largeTitle.bold())
                    }
                    
                    // FORM
                    AuthCard {
                        AuthField(
                            title: "auth.field.email",
                            systemImage: "envelope.fill",
                            text: $email,
                            keyboardType: .emailAddress,
                            textContentType: .username,
                            submitLabel: .next,
                            onSubmit: { focused = .password }
                        )
                        .focused($focused, equals: .email)
                        
                        AuthPasswordField(
                            title: "Password",
                            systemImage: "lock.fill",
                            text: $password,
                            textContentType: .password,
                            submitLabel: .go,
                            onSubmit: { Task { await performLogin() } }
                        )
                        .focused($focused, equals: .password)
                        
                        AuthPrimaryButton(title: "Sign In", isLoading: isLoading) {
                            Task { await performLogin() }
                        }
                        .disabled(!canSubmit)
                        .opacity(canSubmit ? 1 : 0.5)
                        
                        Button {
                            router.navigate(to: .register)
                        } label: {
                            Text("**Create account**")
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
    }
    
    private var canSubmit: Bool {
        authenticationManager.canLogin(email: email, password: password, isLoading: isLoading)
    }

    private func performLogin() async {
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

