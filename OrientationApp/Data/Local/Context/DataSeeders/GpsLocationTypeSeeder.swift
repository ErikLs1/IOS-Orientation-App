//
//  GpsLocationTypeSeeder.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 20.12.2025.
//

import SwiftData
import Foundation

enum GpsLocationTypeDataSeed {
    static let all: [GpsLocationType] = [
        GpsLocationType(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
            name: "LOC",
            details: "Regular periodic location update"
        ),
        GpsLocationType(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000002")!,
            name: "WP",
            details: "Waypoint - temporary location"
        ),
        GpsLocationType(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000003")!,
            name: "CP",
            details: "Checkpoint - saved location"
        ),
    ]
    
    public static func seedData(context: ModelContext) throws {
        let existing = try context.fetch(FetchDescriptor<GpsLocationType>())
        let existingIds = Set(existing.map(\.id))

        for seed in GpsLocationTypeDataSeed.all where !existingIds.contains(seed.id) {
            context.insert(GpsLocationType(
                id: seed.id,
                name: seed.name,
                details: seed.details
            ))
        }
    }
}
