//
//  IGpsSessionTypeRepository.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 20.12.2025.
//

protocol IGpsSessionTypeRepository {
    func getAllSessionTypes() throws -> [GpsSessionType]
}
