//
//  IGpsLocationType.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 21.12.2025.
//

import Foundation

protocol IGpsLocationTypeRepository {
    func getLocationType(by id: UUID) throws -> GpsLocationType
    func getAllLocationTypes() throws -> [GpsLocationType]
}
