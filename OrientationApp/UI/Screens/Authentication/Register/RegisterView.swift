import SwiftUI

struct RegisterView: View {
    @EnvironmentObject private var authenticationManager: AuthenticationManager
    @EnvironmentObject private var router: Router<AuthRoute>
    
    // FORM FIELDS
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    
    // FORM STATE
    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        ZStack {
            AuthBackground()
            
            ScrollView {
                VStack(spacing: 18) {
                    // REGISTER HEADER
                    VStack(spacing: 10) {
                        Image(systemName: "person.crop.circle.badge.plus")
                            .font(.system(size: 40, weight: .semibold))
                            .foregroundStyle(Theme.orange)
                        
                        Text("Create account")
                            .font(.largeTitle.bold())
                    }
                    
                    // FORM
                    AuthCard {
                        AuthField(
                            title: "First name",
                            systemImage: "person.fill",
                            text: $firstName,
                            submitLabel: .next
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
                        
                        AuthPasswordField(
                            title: "Password",
                            systemImage: "lock.fill",
                            text: $password,
                            textContentType: .newPassword,
                            submitLabel: .next
                        )
                        
                        AuthPasswordField(
                            title: "Confirm password",
                            systemImage: "lock.fill",
                            text: $confirmPassword,
                            textContentType: .newPassword,
                            submitLabel: .go,
                            onSubmit: { Task { await performLogin() } }
                        )
                        
                        AuthPrimaryButton(title: "Create Account", isLoading: isLoading) {
                            Task { await performLogin() }
                        }
                        .disabled(!canSubmit)
                        .opacity(canSubmit ? 1 : 0.5)
                        
                        Button {
                            router.back()
                        } label: {
                            Text("**Sign in**")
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

    private func performLogin() async {
        isLoading = true
        defer { isLoading = false }

        do {
            try await authenticationManager.register(
                email: email,
                password: password,
                firstName: firstName,
                lastName: lastName,
                confirmPassword: confirmPassword
            )
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

}

