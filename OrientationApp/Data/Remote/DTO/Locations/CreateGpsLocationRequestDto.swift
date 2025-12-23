//
//  CreateGpsLocationRequestDto.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 23.12.2025.
//

import Foundation

struct CreateGpsLocationRequestDto: Codable {
    let recordedAt: Date
    let latitude: Double
    let longitude: Double
    let accuracy: Double?
    let altitude: Double?
    let verticalAccuracy: Double?
    let gpsSessionId: UUID
    let gpsLocationTypeId: UUID
}
