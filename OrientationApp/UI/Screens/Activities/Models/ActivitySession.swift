//
//  ActivitySession.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 03.01.2026.
//

import Foundation
import MapKit

struct ActivitySession: Identifiable, Hashable {
    let id: UUID
    var name: String
    let recordedAt: Date
    let distanceMeters: Double
    let duration: TimeInterval
    
    let track: [CLLocationCoordinate2D]
    let checkpoints: [CLLocationCoordinate2D]
    let waypoint: CLLocationCoordinate2D?
    
    var syncState: SyncState = .notSynced
    
    static func == (lhs: ActivitySession, rhs: ActivitySession) -> Bool {
        lhs.id == rhs.id &&
        lhs.name == rhs.name &&
        lhs.recordedAt == rhs.recordedAt &&
        lhs.distanceMeters == rhs.distanceMeters &&
        lhs.duration == rhs.duration &&
        lhs.syncState == rhs.syncState
    }
    
        func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
