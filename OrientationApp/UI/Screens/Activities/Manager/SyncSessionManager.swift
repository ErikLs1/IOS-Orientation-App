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
        local: GpsSession,
        sessionTypeId: UUID,
        context: ModelContext
    ) async throws -> UUID {
        if let rid = local.remoteId {return rid }
        
        let paceMin = local.sessionType?.paceMin
        let paceMax = local.sessionType?.paceMax
        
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
        
        print("REMOTE: \(created.id)")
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
        
        var uploaded = 0
        
        for location in unsynced {
            let typeId = location.type?.id ?? LocationTypeIds.loc
            
            let created = try await locationsRemote.createLocation(
                CreateGpsLocationRequestDto(
                    recordedAt: location.recordedAt,
                    latitude: location.latitude,
                    longitude: location.longitude,
                    accuracy: location.accuracy,
                    altitude: location.altitude,
                    verticalAccuracy: location.verticalAccuracy,
                    gpsSessionId: sessionRemoteId,
                    gpsLocationTypeId: typeId
                )
            )
            
            location.remoteId = created.id
            location.isSynced = true
            uploaded += 1
        }
        
        if uploaded > 0 {
            try context.save()
        }
        
        return uploaded
    }
}

