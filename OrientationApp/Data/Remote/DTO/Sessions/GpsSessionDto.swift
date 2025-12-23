//
//  GpsSessionDto.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 23.12.2025.
//

import Foundation

struct GpsSessionDto: Codable {
    let id: UUID
    let name: String
    let description: String?
    let recordedAt: Date
    let paceMin: Int?
    let paceMax: Int?
    let gpsSessionTypeId: UUID
}
