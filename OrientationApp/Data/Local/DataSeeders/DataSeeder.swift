//
//  DataSeeder.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 03.01.2026.
//

import Foundation
import SwiftData

final class DataSeeder {
    private let seeders: [any ISeeder]

    init(seeders: [any ISeeder]) {
        self.seeders = seeders
    }

    static var baseDataSeeder: DataSeeder {
        DataSeeder(seeders: [
            GpsLocationTypeDataSeed(),
            GpsSessionTypeDataSeed()
        ])
    }

    func seed(in context: ModelContext) {
        do {
            for seeder in seeders {
                try seeder.seed(in: context)
            }
            try context.save()
        } catch {
        }
    }
}
