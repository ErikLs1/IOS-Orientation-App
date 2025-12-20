//
//  GpsSession.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import SwiftData
import SwiftUI

@Model
final class GpsSession {
    @Attribute(.unique) var id: UUID
    
    var name: String
    var details: String?
    var recordedAt: Date
    var isActive: Bool
    
    var remoteId: UUID?
    
    @Relationship(deleteRule: .cascade, inverse: \GpsLocation.session)
    var locations: [GpsLocation] = []
    var sessionType: GpsSessionType?
    
    init(
        id: UUID,
        name: String,
        details: String? = nil,
        recordedAt: Date,
        isActive: Bool,
        remoteId: UUID? = nil,
        locations: [GpsLocation],
        sessionType: GpsSessionType? = nil
    ) {
        self.id = id
        self.name = name
        self.details = details
        self.recordedAt = recordedAt
        self.isActive = isActive
        self.remoteId = remoteId
        self.locations = locations
        self.sessionType = sessionType
    }
}
