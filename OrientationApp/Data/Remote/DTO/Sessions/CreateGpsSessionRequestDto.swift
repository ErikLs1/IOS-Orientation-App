//
//  CreateGpsSessionRequestDto.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 23.12.2025.
//

import Foundation

struct CreateGpsSessionRequestDto : Codable {
    let name: String
    let description: String?
    let gpsSessionTypeId: UUID
    let recordedAt: Date
    let paceMin: Int?
    let paceMax: Int?
}
