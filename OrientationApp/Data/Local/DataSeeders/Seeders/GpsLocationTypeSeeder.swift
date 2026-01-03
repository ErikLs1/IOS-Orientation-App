//
//  GpsLocationTypeSeeder.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 20.12.2025.
//

import SwiftData
import Foundation

struct GpsLocationTypeDataSeed : ISeeder {
    var name: String = "GpsLocationTypeSeeder"
    
    func seed(in context: ModelContext) throws {
        let existing = try context.fetch(FetchDescriptor<GpsLocationType>())
        let existingIds = Set(existing.map(\.id))

        for seed in seedData where !existingIds.contains(seed.id) {
            context.insert(GpsLocationType(
                id: seed.id,
                name: seed.name,
                details: seed.details
            ))
        }
    }
    
    private let seedData: [GpsLocationType] = [
        GpsLocationType(
            id: LocationTypeIds.loc,
            name: "LOC",
            details: "Regular periodic location update"
        ),
        GpsLocationType(
            id: LocationTypeIds.wp,
            name: "WP",
            details: "Waypoint - temporary location"
        ),
        GpsLocationType(
            id: LocationTypeIds.cp,
            name: "CP",
            details: "Checkpoint - saved location"
        ),
    ]
}
