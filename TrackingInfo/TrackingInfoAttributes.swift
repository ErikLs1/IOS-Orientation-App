//
//  TrackingInfoAttributes.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 06.12.2025.
//

import ActivityKit

// It is visible in other target project so here we putt all the necessary info that ;ater is used in the activity
struct TrackingInfoAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var distance: Double
    }

    // Fixed non-changing properties about your activity go here!
    var distanceLabel: String
}
