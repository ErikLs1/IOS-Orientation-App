//
//  SessionRemote.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 23.12.2025.
//

final class SessionRemote {
    private let client: APIClient
    
    init(client: APIClient) {
        self.client = client
    }
    
    func createSession(_ dto: CreateGpsSessionRequestDto) async throws -> GpsSessionDto {
        try await client.post(
            ApiConstants.apiBasePath + ApiConstants.POST.Session.create,
            body: dto,
            auth: true
        )
    }
}
