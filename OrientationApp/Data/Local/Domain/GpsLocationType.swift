//
//  GpsLocationType.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import SwiftData
import SwiftUI

@Model
final class GpsLocationType {
    @Attribute(.unique) var id: UUID
    var name: String
    var details: String?

    init(id: UUID, name: String, details: String? = nil) {
        self.id = id
        self.name = name
        self.details = details
    }
}
