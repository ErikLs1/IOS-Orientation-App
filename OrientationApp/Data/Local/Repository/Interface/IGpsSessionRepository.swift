//
//  IGpsSessionRepository.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 20.12.2025.
//

protocol IGpsSessionRepository {
    func createSession(name: String, details: String?, sessionType: GpsSessionType?) throws -> GpsSession
    func getAllFinishedSessions() throws -> [GpsSession]
    func getActiveSession() throws -> GpsSession?
    func finishSession(_ session: GpsSession) throws
    func deleteSession(_ session: GpsSession) throws
}
