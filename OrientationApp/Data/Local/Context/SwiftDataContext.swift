//
//  SwiftDataContext.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 20.12.2025.
//

import SwiftData
import Foundation

enum SwiftDataContext {
    static let container: ModelContainer = {
        let schema = Schema([
            GpsSession.self,
            GpsLocation.self,
            GpsSessionType.self,
            GpsLocationType.self,
        ])
        
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false);
        
        return try! ModelContainer(for: schema, configurations: [configuration])
    }()
    
    static func seedIfNeeded() {
        DataSeeder.baseDataSeeder.seed(in: container.mainContext)
    }
}

