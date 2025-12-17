//
//  TrackingInfoAttributes.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 06.12.2025.
//

import ActivityKit
import Foundation

// Data contract between "MAIN APP (APP TARGET THAT HOLDS THE REAL DATA)" and "LIVE ACTIVITY UI (WIDGET EXTENSION TARGET does not run app logic constantly btu only receives snapshot state)"
struct TrackingInfoAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var startDate: Date
    }
}

