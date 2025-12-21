//
//  IGpsLocationType.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 21.12.2025.
//
import CoreLocation
import Foundation

protocol IGpsLocation {
    func addLocation(session: GpsSession, typeId: UUID, location: CLLocation) throws -> GpsLocation
    func getLocations(for session: GpsSession) throws -> [GpsLocation]
}
