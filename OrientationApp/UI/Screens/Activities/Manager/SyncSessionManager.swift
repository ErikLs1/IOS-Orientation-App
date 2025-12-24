//
//  SyncSessionManager.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 23.12.2025.
//

import SwiftData
import Foundation

final class SyncSessionManager {
    private let sessionsRemote: SessionRemote
    private let locationsRemote: LocationsRemote
    
    init(client: APIClient = APIClient(tokenStore: KeychainTokenStore())) {
        self.sessionsRemote = SessionRemote(client: client)
        self.locationsRemote = LocationsRemote(client: client)
    }
    
    func syncRemoteSession(
        for local: GpsSession,
        sessionTypeId: UUID,
        context: ModelContext
    ) async throws -> UUID {
        if let rid = local.remoteId {return rid }
        
        let paceMin = local.sessionType?.paceMin
        let paceMax = local.sessionType?.paceMax
        debugPrint(local)

        
        let created = try await sessionsRemote.createSession(
            CreateGpsSessionRequestDto(
                name: local.name,
                description: local.details,
                gpsSessionTypeId: sessionTypeId,
                recordedAt: local.recordedAt,
                paceMin: paceMin,
                paceMax: paceMax
            )
        )
        
        let dto = CreateGpsSessionRequestDto(
            name: local.name,
            description: local.details,
            gpsSessionTypeId: sessionTypeId,
            recordedAt: local.recordedAt,
            paceMin: paceMin,
            paceMax: paceMax
        )

        local.remoteId = created.id
        try context.save()
        return created.id
    }
    
    func synRemoteLocations(
        sessionRemoteId: UUID,
        localLocations: [GpsLocation],
        context: ModelContext
    ) async throws -> Int {
        let unsynced = localLocations
            .filter { !$0.isSynced }
            .sorted { $0.recordedAt < $1.recordedAt }
        
        guard !unsynced.isEmpty else { return 0 }

        let payload: [CreateGpsLocationRequestDto] = unsynced.map { loc in
            let typeId = loc.type?.id ?? LocationTypeIds.loc
            return CreateGpsLocationRequestDto(
                recordedAt: loc.recordedAt,
                latitude: loc.latitude,
                longitude: loc.longitude,
                accuracy: loc.accuracy,
                altitude: loc.altitude,
                verticalAccuracy: loc.verticalAccuracy,
                gpsLocationTypeId: typeId
            )
        }
        
        let result = try await locationsRemote.createLocation(sessionId: sessionRemoteId, body: payload)
        
        guard result.locationsReceived == payload.count,
              result.locationsAdded == payload.count else {
            throw APIError.requestFailed(
                message: "Bulk mismatch: sent=\(payload.count) received=\(result.locationsReceived) added=\(result.locationsAdded)"
            )
        }
        
        await MainActor.run {
            for loc in unsynced {
                loc.isSynced = true
                loc.remoteId = nil // cannot know per-location id from this endpoint
            }
            try? context.save()
        }

        return payload.count
    }
}

