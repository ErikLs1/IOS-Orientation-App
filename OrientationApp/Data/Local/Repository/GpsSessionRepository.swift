//
//  GpsSessionRepository.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import Foundation
import SwiftData

@MainActor
final class GpsSessionRepository: IGpsSessionRepository {
    
    private let context: ModelContext
    
    init(context: ModelContext) {
        self.context = context
    }
    
    // TODO: LATER USE REMOTE ID. Add check that only one active session can exists
    func createSession(name: String, details: String?, sessionType: GpsSessionType?) throws -> GpsSession {
        if let activeSession = try getActiveSession() {
            throw RepositoryError.notFound("Active session already exists")
        }
        
        let session = GpsSession(
            name: name,
            details: details,
            recordedAt: .now,
            isActive: true,
            sessionType: sessionType
        )
        
        context.insert(session)
        try context.save()
        return session
    }
    
    func getAllFinishedSessions() throws -> [GpsSession] {
        let request = FetchDescriptor<GpsSession>(
            predicate: #Predicate { $0.isActive == false },
            sortBy: [SortDescriptor(\.recordedAt, order: .reverse)]
        )

        do {
            let result = try context.fetch(request)
            return result
        } catch {
            throw error
        }
    }
    
    func getActiveSession() throws -> GpsSession? {
        let request = FetchDescriptor<GpsSession>(
            predicate: #Predicate { $0.isActive == true },
            sortBy: [SortDescriptor(\.recordedAt, order: .reverse)]
        )

        do {
            let result = try context.fetch(request).first
            return result
        } catch {
            throw error
        }
    }
    
    func finishSession(_ session: GpsSession) throws {
        session.isActive = false
        try context.save()
    }
    
    func deleteSession(_ session: GpsSession) throws {
        do {
            context.delete(session)
            try context.save()
        } catch {
            throw error
        }
    }
}
