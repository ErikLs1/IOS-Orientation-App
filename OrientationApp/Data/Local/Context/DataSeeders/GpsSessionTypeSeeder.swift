//
//  GpsSessionTypeSeeder.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 20.12.2025.
//


import SwiftData
import Foundation

enum GpsSessionTypeDataSeed {
    static let all: [GpsSessionType] = [
        GpsSessionType(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
            name: "Running - easy",
            details: "Easy normal running-jogging",
            paceMin: 360,
            paceMax: 600
        ),
        GpsSessionType(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000002")!,
            name: "Running",
            details: "Running",
            paceMin: 300,
            paceMax: 420
        ),
        GpsSessionType(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000003")!,
            name: "Orienteering - easy",
            details: "Orienteering easy mode - training",
            paceMin: 360,
            paceMax: 720
        ),
        GpsSessionType(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000004")!,
            name: "Orienteering - competition",
            details: "Orienteering competition",
            paceMin: 300,
            paceMax: 540
        ),
        GpsSessionType(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000005")!,
            name: "Bicycle - easy",
            details: "Bicycle easy mode - training",
            paceMin: 180,
            paceMax: 360
        ),
        GpsSessionType(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000006")!,
            name: "Bicycle - competition",
            details: "Bicycle competition",
            paceMin: 120,
            paceMax: 300
        ),
    ]
    
    
    public static func seedData(context: ModelContext) throws {
        let existing = try context.fetch(FetchDescriptor<GpsSessionType>())
        let existingIds = Set(existing.map(\.id))

        for seed in GpsSessionTypeDataSeed.all where !existingIds.contains(seed.id) {
            context.insert(GpsSessionType(
                id: seed.id,
                name: seed.name,
                details: seed.details,
                paceMin: seed.paceMin,
                paceMax: seed.paceMax,
            ))
        }
    }
}
