//
//  RegisterView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI

struct RegisterView: View {
    @EnvironmentObject private var router: Router<AuthRoute>
    
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var showPassword = false
    @State private var showConfirm = false
    
    @FocusState private var focus: Field?
    private enum Field { case first, last, email, password, confirm }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                
                // Header
                VStack(spacing: 10) {
                    Image(systemName: "person.crop.circle.badge.plus")
                        .font(.system(size: 42, weight: .semibold))
                        .foregroundStyle(Theme.orange)
                    
                    Text("Create account")
                        .font(.largeTitle).bold()
                    
                    Text("Set up your profile to start tracking.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
                }
                .padding(.bottom, 6)
                
                // Card
                VStack(spacing: 14) {
                    
                    // First + Last name row
                    HStack(spacing: 12) {
                        HStack(spacing: 10) {
                            Image(systemName: "person")
                                .frame(width: 22)
                                .foregroundStyle(.secondary)
                            
                            TextField("First name", text: $firstName)
                                .textContentType(.givenName)
                                .focused($focus, equals: .first)
                                .submitLabel(.next)
                                .onSubmit { focus = .last }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 12)
                        .background(Color(.secondarySystemGroupedBackground),
                                    in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        
                        TextField("Last name", text: $lastName)
                            .textContentType(.familyName)
                            .focused($focus, equals: .last)
                            .submitLabel(.next)
                            .onSubmit { focus = .email }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 12)
                            .background(Color(.secondarySystemGroupedBackground),
                                        in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    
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
                    .background(Color(.secondarySystemGroupedBackground),
                                in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    
                    // Password
                    HStack(spacing: 10) {
                        Image(systemName: "lock")
                            .frame(width: 22)
                            .foregroundStyle(.secondary)
                        
                        Group {
                            if showPassword {
                                TextField("Password", text: $password)
                                    .textContentType(.newPassword)
                            } else {
                                SecureField("Password", text: $password)
                                    .textContentType(.newPassword)
                            }
                        }
                        .focused($focus, equals: .password)
                        .submitLabel(.next)
                        .onSubmit { focus = .confirm }
                        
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
                    .background(Color(.secondarySystemGroupedBackground),
                                in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    
                    // Confirm password
                    HStack(spacing: 10) {
                        Image(systemName: "lock.rotation")
                            .frame(width: 22)
                            .foregroundStyle(.secondary)
                        
                        Group {
                            if showConfirm {
                                TextField("Confirm password", text: $confirmPassword)
                                    .textContentType(.newPassword)
                            } else {
                                SecureField("Confirm password", text: $confirmPassword)
                                    .textContentType(.newPassword)
                            }
                        }
                        .focused($focus, equals: .confirm)
                        .submitLabel(.done)
                        .onSubmit { createTapped() }
                        
                        Button {
                            showConfirm.toggle()
                        } label: {
                            Image(systemName: showConfirm ? "eye.slash" : "eye")
                                .foregroundStyle(.secondary)
                                .padding(.leading, 6)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 12)
                    .background(Color(.secondarySystemGroupedBackground),
                                in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    
                    Text("By continuing, you agree to the Terms & Privacy Policy.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 2)
                }
                .padding(16)
                .background(.ultraThinMaterial,
                            in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(Color.black.opacity(0.06), lineWidth: 1)
                )
                
                // Primary button
                Button(action: createTapped) {
                    Label("Create account", systemImage: "checkmark.circle.fill")
                        .frame(maxWidth: .infinity)
                        .font(.headline)
                        .padding(.vertical, 14)
                        .foregroundStyle(.white)
                        .background(Theme.orange, in: Capsule())
                }
                .opacity(canSubmit ? 1.0 : 0.7)
                
                // Switch to login
                HStack(spacing: 6) {
                    Text("Already have an account?")
                        .foregroundStyle(.secondary)
                    
                    Button("Login") {
                        router.back()
                    }
                    .fontWeight(.semibold)
                }
                .font(.footnote)
                .padding(.top, 6)
                
                Spacer(minLength: 24)
            }
            .padding(.horizontal, 16)
            .padding(.top, 28)
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.large)
        .tint(Theme.orange)
        .onTapGesture { focus = nil }
    }
    
    private var canSubmit: Bool {
        !firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !confirmPassword.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private func createTapped() {
        router.back()
    }
}

#Preview {
    NavigationStack { RegisterView() }
}
