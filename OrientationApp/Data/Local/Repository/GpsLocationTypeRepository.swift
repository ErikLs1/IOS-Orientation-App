//
//  GpsLocationTypeRepository.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import Foundation
import SwiftData
import CoreLocation

// TODO: ADD CACHING LATER
@MainActor
final class GpsLocationTypeRepository: IGpsLocationTypeRepository {
    private let context: ModelContext
    
    init(context: ModelContext) {
        self.context = context
    }
    
    func getLocationType(by id: UUID) throws -> GpsLocationType {
        let request = FetchDescriptor<GpsLocationType>(predicate: #Predicate { $0.id == id })

        do {
            let result = try context.fetch(request).first
            return result!
        } catch {
            throw error
        }
    }
    
    func getAllLocationTypes() throws -> [GpsLocationType] {
        let request = FetchDescriptor<GpsLocationType>()

        do {
            let result = try context.fetch(request)
            return result
        } catch {
            throw error
        }
    }
}
