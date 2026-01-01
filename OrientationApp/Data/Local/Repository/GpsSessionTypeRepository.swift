//
//  GpsSessionTypeRepository.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import SwiftData
import Foundation

// TODO: LATER PROPER ERROR HANDLING
@MainActor
final class GpsSessionTypeRepository: IGpsSessionTypeRepository {
    private let context: ModelContext
    
    init(context: ModelContext) {
        self.context = context
    }
    
    func getAllSessionTypes() throws -> [GpsSessionType] {
        let request = FetchDescriptor<GpsSessionType>(
            sortBy: [SortDescriptor(\GpsSessionType.name, order: .forward)]
        )

        do {
            let result = try context.fetch(request)
            return result
        } catch {
            throw error
        }
    }
}
