//
//  GpsSessionTypeSeeder.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 20.12.2025.
//


import SwiftData
import Foundation

struct GpsSessionTypeDataSeed : ISeeder{
    var name: String = "GpsSessionTypeSeeder"
    
    func seed(in context: ModelContext) throws {
        let existing = try context.fetch(FetchDescriptor<GpsSessionType>())
        let existingIds = Set(existing.map(\.id))

        for seed in seedData where !existingIds.contains(seed.id) {
            context.insert(GpsSessionType(
                id: seed.id,
                name: seed.name,
                details: seed.details,
                paceMin: seed.paceMin,
                paceMax: seed.paceMax
            ))
        }
    }
    
    private let seedData: [GpsSessionType] = [
        GpsSessionType(
            id: SessionTypeIds.runningEasy,
            name: "Running - easy",
            details: "Easy normal running-jogging",
            paceMin: 360,
            paceMax: 600
        ),
        GpsSessionType(
            id: SessionTypeIds.running,
            name: "Running",
            details: "Running",
            paceMin: 300,
            paceMax: 420
        ),
        GpsSessionType(
            id: SessionTypeIds.orienteeringEasy,
            name: "Orienteering - easy",
            details: "Orienteering easy mode - training",
            paceMin: 360,
            paceMax: 720
        ),
        GpsSessionType(
            id: SessionTypeIds.orienteeringCompetition,
            name: "Orienteering - competition",
            details: "Orienteering competition",
            paceMin: 300,
            paceMax: 540
        ),
        GpsSessionType(
            id: SessionTypeIds.bicycleEasy,
            name: "Bicycle - easy",
            details: "Bicycle easy mode - training",
            paceMin: 180,
            paceMax: 360
        ),
        GpsSessionType(
            id: SessionTypeIds.bicycleCompetition,
            name: "Bicycle - competition",
            details: "Bicycle competition",
            paceMin: 120,
            paceMax: 300
        ),
    ]
}
