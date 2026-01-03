//
//  DistanceUtils.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 03.01.2026.
//

import Foundation

enum DistanceUtils {
    static func formatDistance(_ meters: Double) -> String {
        if meters >= 1000 {
            return String(format: "%.2f km", meters / 1000.0)
        }
        return "\(Int(meters)) m"
    }
}
