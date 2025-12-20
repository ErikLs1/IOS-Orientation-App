//
//  IGpsSessionRepository.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 20.12.2025.
//

protocol IGpsSessionRepository {
    func createSession(name: String) throws -> GpsSession
    func getSessions() throws -> [GpsSession]
    func getActiveSession(name: String) throws -> GpsSession?
    func finishSession(_ session: GpsSession) throws
    func deleteSession(_ session: GpsSession) throws
}
