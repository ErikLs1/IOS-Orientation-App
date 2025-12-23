//
//  LocationsRemote.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 23.12.2025.
//

final class LocationsRemote {
    private let client: APIClient
    
    init(client: APIClient) {
        self.client = client
    }
    
    func createLocation(_ dto: CreateGpsLocationRequestDto) async throws -> GpsLocationDto {
        try await client.post(
            ApiConstants.apiBasePath + "/GpsLocations",
            body: dto,
            auth: true
        )
    }
}
