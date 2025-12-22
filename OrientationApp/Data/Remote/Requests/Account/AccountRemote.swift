//
//  AccountRemote.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 21.12.2025.
//

// TODO: MAYBE CACHE FIRST AND LAST NAME
final class AccountRemote {
    private let client: APIClient
    
    init(client: APIClient) {
        self.client = client
    }
    
    func login(email: String, password: String) async throws -> AuthResponseDto {
        try await client.post(
            ApiConstants.apiBasePath + "/Account/Login", // TODO: USE CONSTANTS
            body: LoginRequestDto(
                email: email,
                password: password
            ),
            auth: false
        )
    }
    
    func register(email: String, password: String, firstName: String, lastName: String) async throws -> AuthResponseDto {
        try await client.post(
            ApiConstants.apiBasePath + "/Account/Register", // TODO: USE CONSTANTS
            body: RegisterRequestDto(
                email: email,
                password: password,
                firstName: firstName,
                lastName: lastName
            ),
            auth: false
        )
    }
}
