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
                        Image(systemName: Icons.Auth.headerRegister)
                            .font(.system(size: 40, weight: .semibold))
                            .foregroundStyle(Theme.orange)
                        
                        Text(L10n.Auth.Register.createAccountTitle)
                            .font(.largeTitle.bold())
                    }
                    
                    // FORM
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
                            onSubmit: { Task { await performLogin() } }
                        )
                        
                        AuthPrimaryButton(title: L10n.Auth.Register.createAccountButton, isLoading: isLoading) {
                            Task { await performLogin() }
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
                    Image(systemName: Icons.Navigation.chevronLeft)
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

