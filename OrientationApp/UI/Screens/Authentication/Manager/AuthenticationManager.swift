
import Foundation
import Combine

enum AppTab: Hashable {
    case home
    case track
    case activities
    case you
}

// TODO: LATER SEPARATE AUTHENTICATION MANAGER
final class AuthenticationManager: ObservableObject {
    @Published private(set) var isAuthenticated: Bool = false
    @Published private(set) var firstName: String = ""
    @Published private(set) var lastName: String = ""
    @Published private(set) var selectedTab: AppTab = .home
    
    private let tokenStore: ITokenStore
    private let accountRemote: AccountRemote
    private let profileStorage: UserProfileStorage
    
    init(
        tokenStore: ITokenStore = KeychainTokenStore(),
        apiClient: APIClient? = nil,
        profileStorage: UserProfileStorage = UserProfileStorage()
    ) {
        self.tokenStore = tokenStore
        self.profileStorage = profileStorage

        let client = apiClient ?? APIClient(tokenStore: tokenStore)
        self.accountRemote = AccountRemote(client: client)

        // RESTORE DATA ON COLD START
        restoreAuthState()
    }
    
    func canLogin(email: String, password: String, isLoading: Bool) -> Bool {
        if isLoading { return false }
        return AuthenticationValidators.validateLogin(
            email: email,
            password: password
        ) == nil
    }

    func canRegister(
        firstName: String,
        lastName: String,
        email: String,
        password: String,
        confirmPassword: String,
        isLoading: Bool
    ) -> Bool {
        if isLoading { return false }
        return AuthenticationValidators.validateRegister(
            firstName: firstName,
            lastName: lastName,
            email: email,
            password: password,
            confirmPassword: confirmPassword
        ) == nil
    }

    // ====== AUTH ACTIONS ======
    func login(
        email: String,
        password: String
    ) async throws {
        if let error = AuthenticationValidators.validateLogin(
            email: email,
            password: password
        ) {
            return
        }
        
        let result = try await accountRemote.login(
            email: email,
            password: password
        )
        
        try saveProfileDataWithToken(
            firstName: result.firstName!,
            lastName: result.lastName!,
            token: result.token
        )
        
    }
    
    func register(
        email: String,
        password: String,
        firstName: String,
        lastName: String,
        confirmPassword: String
    ) async throws {
        if let error = AuthenticationValidators.validateRegister(
            firstName: firstName,
            lastName: lastName,
            email: email,
            password: password,
            confirmPassword: confirmPassword,
        ) {
            return
        }
    
        let result = try await accountRemote.register(
            email: email,
            password: password,
            firstName: firstName,
            lastName: lastName
        )
        try saveProfileDataWithToken(
            firstName: result.firstName!,
            lastName: result.lastName!,
            token: result.token
        )
        
    }
    
    func logout() {
        try? tokenStore.deleteToken()
        profileStorage.clear()
        
        isAuthenticated = false
        self.firstName = ""
        self.lastName  = ""
    }
    
    
    // ====== AUTH HELPERS ======
    private func restoreAuthState() {
        isAuthenticated = (tokenStore.readToken() != nil)
        firstName = profileStorage.loadFirstName() ?? ""
        lastName = profileStorage.loadLastName() ?? ""
    }
    
    private func saveProfileDataWithToken(firstName: String, lastName: String, token: String) throws {
        try tokenStore.saveToken(token)
        
        self.firstName = firstName
        self.lastName = lastName
        profileStorage.save(
            firstName: firstName,
            lastName: lastName
        )
        
        isAuthenticated = true
    }
}
