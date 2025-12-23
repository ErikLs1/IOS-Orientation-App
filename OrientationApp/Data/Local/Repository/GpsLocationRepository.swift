//
//  GpsLocationRepository.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import CoreLocation
import Foundation
import SwiftData

@MainActor
final class GpsLocationRepository : IGpsLocationRepository {
    private let context: ModelContext
    private let locationTypeRepository: IGpsLocationTypeRepository
    
    init(
        context: ModelContext,
        locationTypeRepository: IGpsLocationTypeRepository
    ) {
        self.context = context
        self.locationTypeRepository = locationTypeRepository
    }
    
    func addLocation(session: GpsSession, typeId: UUID, location: CLLocation) throws -> Void {
        let locationType = try locationTypeRepository.getLocationType(by: typeId)
        
        let location = GpsLocation(
            recordedAt: location.timestamp,
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            accuracy: location.horizontalAccuracy,
            altitude: location.altitude,
            verticalAccuracy: location.verticalAccuracy,
            speed: location.speed,
            course: location.course,
            type: locationType,
            session: session
        )
        
        context.insert(location)
        try context.save()
    }
    
    func getSessionLocations(for session: GpsSession) throws -> [GpsLocation] {
        let sessionId = session.id

         let request = FetchDescriptor<GpsLocation>(
             predicate: #Predicate { loc in
                 loc.session?.id == sessionId
             },
             sortBy: [SortDescriptor(\GpsLocation.recordedAt, order: .forward)]
         )

        do {
            let result = try context.fetch(request)
            return result
        } catch {
            throw error
        }
        
    }
    
    
}
