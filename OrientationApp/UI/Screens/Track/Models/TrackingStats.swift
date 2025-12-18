//
//  TrackingStats.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import Foundation

struct TrackingStats: Equatable {
       var distanceMeters: Double = 0
       var duration: TimeInterval = 0
       var paceSecPerKm: Double = 0
       static let empty = TrackingStats()
}
