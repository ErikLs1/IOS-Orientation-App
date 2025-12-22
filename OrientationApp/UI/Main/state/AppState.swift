//
//  AppState.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import Foundation
import Combine

enum AppTab: Hashable {
    case home
    case track
    case activities
    case you
}

// TODO: LATER SEPARATE AUTHENTICATION MANAGER
final class AppState: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var selectedTab: AppTab = .home
    
    @Published var firstName: String = ""
    @Published var lastName: String = ""
    
    private let tokenStore: TokenStore
    private let accountRemote: AccountRemote
    
    init(
        tokenStore: TokenStore = KeychainTokenStore(),
        apiClient: APIClient? = nil
    ) {
        self.tokenStore = tokenStore

        let client = apiClient ?? APIClient(tokenStore: tokenStore)
        self.accountRemote = AccountRemote(client: client)

        self.isAuthenticated = tokenStore.readToken() != nil
    }

    func login(
        email: String,
        password: String
    ) async throws {
        let result = try await accountRemote.login(
            email: email,
            password: password
        )
        try tokenStore.saveToken(result.token)
        
        self.firstName = result.firstName ?? "name"
        self.lastName  = result.lastName ?? "name"
        
        isAuthenticated = true
    }
    
    func register(
        email: String,
        password: String,
        firstName: String,
        lastName: String
    ) async throws {
        let result = try await accountRemote.register(
            email: email,
            password: password,
            firstName: firstName,
            lastName: lastName
        )
        try tokenStore.saveToken(result.token)
        
        self.firstName = firstName
        self.lastName  = lastName
        
        isAuthenticated = true
    }
    
    func logout() {
        try? tokenStore.deleteToken()
        isAuthenticated = false
        
        self.firstName = ""
        self.lastName  = ""
    }
}
