//
//  GpsLocation.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import SwiftData
import SwiftUI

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
    
    init(
        id: UUID,
        recordedAt: Date,
        latitude: Double,
        longitude: Double,
        accuracy: Double? = nil,
        altitude: Double? = nil, v
        erticalAccuracy: Double? = nil,
        speed: Double? = nil,
        course: Double? = nil,
        type: GpsLocationType? = nil,
        session: GpsSession? = nil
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
    }
}
