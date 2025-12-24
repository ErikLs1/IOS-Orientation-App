//
//  GpsLocationDto.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 23.12.2025.
//

import Foundation

struct GpsLocationDto: Codable {
    let locationsAdded: Int
    let locationsReceived: Int
    let gpsSessionId: UUID
}
