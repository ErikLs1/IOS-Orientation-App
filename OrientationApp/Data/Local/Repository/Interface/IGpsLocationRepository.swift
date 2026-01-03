//
//  IGpsLocationType.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 21.12.2025.
//

import CoreLocation
import Foundation

protocol IGpsLocationRepository {
    func addLocation(session: GpsSession, typeId: UUID, location: CLLocation) throws -> Void
    func getSessionLocations(for session: GpsSession) throws -> [GpsLocation]
}
