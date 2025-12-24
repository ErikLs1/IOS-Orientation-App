//
//  LocationsRemote.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 23.12.2025.
//

import Foundation

final class LocationsRemote {
    private let client: APIClient
    
    init(client: APIClient) {
        self.client = client
    }
    
    func createLocation(sessionId: UUID, body: [CreateGpsLocationRequestDto]) async throws -> GpsLocationDto {
        try await client.post(
            ApiConstants.apiBasePath + "/GpsLocations/bulk/\(sessionId.uuidString)",
            body: body,
            auth: true
        )
    }
}
