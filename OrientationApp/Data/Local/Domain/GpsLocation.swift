//
//  GpsLocation.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import SwiftData
import SwiftUI
import CoreLocation

@Model
final class GpsLocation {
    @Attribute(.unique) var id: UUID
    
    var recordedAt: Date
    var latitude: Double
    var longitude: Double

    var accuracy: Double?
    var altitude: Double?
    var verticalAccuracy: Double?
    var speed: Double?
    var course: Double?

    var type: GpsLocationType?
    var session: GpsSession?
    
    var isSynced: Bool
    var remoteId: UUID?

    init(
        id: UUID = UUID(),
        recordedAt: Date,
        latitude: Double,
        longitude: Double,
        accuracy: Double? = nil,
        altitude: Double? = nil,
        verticalAccuracy: Double? = nil,
        speed: Double? = nil,
        course: Double? = nil,
        type: GpsLocationType? = nil,
        session: GpsSession? = nil,
        isSynced: Bool = false,
          remoteId: UUID? = nil
    ) {
        self.id = id
        self.recordedAt = recordedAt
        self.latitude = latitude
        self.longitude = longitude
        self.accuracy = accuracy
        self.altitude = altitude
        self.verticalAccuracy = verticalAccuracy
        self.speed = speed
        self.course = course
        self.type = type
        self.session = session
        self.isSynced = isSynced
        self.remoteId = remoteId
    }
}

extension GpsLocation {
    var clLocation: CLLocation {
        CLLocation(
            coordinate: .init(latitude: latitude, longitude: longitude),
            altitude: altitude ?? 0,
            horizontalAccuracy: accuracy ?? -1,
            verticalAccuracy: verticalAccuracy ?? -1,
            course: course ?? -1,
            speed: speed ?? -1,
            timestamp: recordedAt
        )
    }
}
