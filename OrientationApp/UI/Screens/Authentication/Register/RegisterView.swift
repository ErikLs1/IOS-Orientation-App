import SwiftUI

struct RegisterView: View {
    @EnvironmentObject private var authenticationManager: AuthenticationManager
    @EnvironmentObject private var router: Router<AuthRoute>

    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        ZStack {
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
                    RegisterForm(isLoading: $isLoading) { firstName, lastName, email, password, confirmPassword in
                        await performRegister(
                            firstName: firstName,
                            lastName: lastName,
                            email: email,
                            password: password,
                            confirmPassword: confirmPassword
                        )
                    }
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

    private func performRegister(
        firstName: String,
        lastName: String,
        email: String,
        password: String,
        confirmPassword: String
    ) async {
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
