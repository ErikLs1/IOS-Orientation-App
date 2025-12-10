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
    @State private var showPassword = false
    
    @FocusState private var focus: Field?
    private enum Field { case email, password }
    
    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 18) {
                    
                    // Header
                    VStack(spacing: 10) {
                        Image(systemName: "location.fill.viewfinder")
                            .font(.system(size: 42, weight: .semibold))
                            .foregroundStyle(Theme.orange)
                    }
                    .padding(.bottom, 6)
                    
                    // Card
                    VStack(spacing: 14) {
                        
                        // Email
                        HStack(spacing: 10) {
                            Image(systemName: "envelope")
                                .frame(width: 22)
                                .foregroundStyle(.secondary)
                            
                            TextField("Email", text: $email)
                                .keyboardType(.emailAddress)
                                .textContentType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .focused($focus, equals: .email)
                                .submitLabel(.next)
                                .onSubmit { focus = .password }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 12)
                        .background(
                            Color(.secondarySystemGroupedBackground),
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                        )
                        
                        // Password
                        HStack(spacing: 10) {
                            Image(systemName: "lock")
                                .frame(width: 22)
                                .foregroundStyle(.secondary)
                            
                            Group {
                                if showPassword {
                                    TextField("Password", text: $password)
                                        .textContentType(.password)
                                } else {
                                    SecureField("Password", text: $password)
                                        .textContentType(.password)
                                }
                            }
                            .focused($focus, equals: .password)
                            .submitLabel(.go)
                            .onSubmit { loginTapped() }
                            
                            Button {
                                showPassword.toggle()
                            } label: {
                                Image(systemName: showPassword ? "eye.slash" : "eye")
                                    .foregroundStyle(.secondary)
                                    .padding(.leading, 6)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 12)
                        .background(
                            Color(.secondarySystemGroupedBackground),
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                        )
                        
                        Button("Forgot password?") {
                            // UI-only placeholder
                        }
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        
                    }
                    .padding(16)
                    .background(
                        .ultraThinMaterial,
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(Color.black.opacity(0.06), lineWidth: 1)
                    )
                    
                    // Primary button
                    Button(action: loginTapped) {
                        Label("Login", systemImage: "arrow.right.circle.fill")
                            .frame(maxWidth: .infinity)
                            .font(.headline)
                            .padding(.vertical, 14)
                            .foregroundStyle(.white)
                            .background(Theme.orange, in: Capsule())
                    }
                    .opacity(
                        email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                        password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        ? 0.7 : 1.0
                    )
                    
                    // Switch to register
                    HStack(spacing: 6) {
                        Text("No account?")
                            .foregroundStyle(.secondary)
                        
                        Button("Register") {
                            router.navigate(to: .register)
                        }
                        .fontWeight(.semibold)
                    }
                    .font(.footnote)
                    .padding(.top, 6)
                }
                .padding(.horizontal, 16)
                .padding(.top, 28)
                
                // ✅ center vertically inside ScrollView
                .frame(maxWidth: .infinity)
                .frame(minHeight: geo.size.height, alignment: .center)
            }
            .scrollIndicators(.hidden)
            .background(Color(.systemGroupedBackground))
            .onTapGesture { focus = nil }
        }
        .navigationBarTitleDisplayMode(.large)
        .tint(Theme.orange)
    }
    
    private func loginTapped() {
        appState.login()
    }
}

#Preview {
    NavigationStack { LoginView() }
}
