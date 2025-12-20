//
//  GpsSessionType.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import SwiftData
import SwiftUI

@Model
final class GpsSessionType {
    @Attribute(.unique) var id: UUID
    var name: String
    var details: String?
    var paceMin: Int?
    var paceMax: Int?

    init(id: UUID, name: String, details: String? = nil, paceMin: Int? = nil, paceMax: Int? = nil) {
        self.id = id
        self.name = name
        self.details = details
        self.paceMin = paceMin
        self.paceMax = paceMax
    }
}
