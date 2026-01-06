//
//  ActivityManager.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import Foundation
import CoreLocation
import MapKit
import Combine
import SwiftData

@MainActor
final class ActivityManager: ObservableObject {
    @Published private(set) var sessions: [ActivitySession] = [] 
    @Published var lastErrorMessage: String?
    
    private var context: ModelContext?
    private var sessionRepository: IGpsSessionRepository?
    private var locationRepository: IGpsLocationRepository?
    private let syncSessionManager = SyncSessionManager()
    private let gpxExportManager = GPXExportManager()
    
    // TODO: LATER USE INTERFACES
    private func ensureRepositoriesLoaded(using context: ModelContext) {
        if self.context != nil { return }
        
        self.context = context
        let typeRepo = GpsLocationTypeRepository(context: context)
        self.sessionRepository = GpsSessionRepository(context: context)
        self.locationRepository = GpsLocationRepository(context: context, locationTypeRepository: typeRepo)
    }
    
    
    func loadSessions(using context: ModelContext) {
        ensureRepositoriesLoaded(using: context)
        
        guard let sessionRepository, let locationRepository else { return }
        
        do {
            let finished = try sessionRepository.getAllFinishedSessions()
            
            var mapped: [ActivitySession] = []
            mapped.reserveCapacity(finished.count)
            for s in finished {
                let locs = try locationRepository.getSessionLocations(for: s)
                mapped.append(makeActivitySession(from: s, locations: locs))
            }
            
            self.sessions = mapped
        } catch {
            lastErrorMessage = "Failed to load session"
        }
    }
    
    private func makeActivitySession(from session: GpsSession, locations: [GpsLocation]) -> ActivitySession {
        let sorted = locations.sorted { $0.recordedAt < $1.recordedAt }
        
        let locPoints = sorted.filter { $0.type?.id == LocationTypeIds.loc }
        let cpPoints  = sorted.filter { $0.type?.id == LocationTypeIds.cp }
        
        let trackCoords = locPoints.map { $0.clLocation.coordinate }
        let checkpointCoords = cpPoints.map { $0.clLocation.coordinate }
        
        let locCL = locPoints.map { $0.clLocation }
        var distance: Double = 0
        if locCL.count >= 2 {
            for i in 1..<locCL.count {
                distance += locCL[i].distance(from: locCL[i - 1])
            }
        }
        let endTime = locPoints.last?.recordedAt ?? session.recordedAt
        let duration = max(0, endTime.timeIntervalSince(session.recordedAt))
        let hasUnsynced = locations.contains { !$0.isSynced }
        let derivedSyncState: SyncState = (!hasUnsynced && session.remoteId != nil) ? .synced : .notSynced


        return ActivitySession(
            id: session.id,
            name: session.name,
            recordedAt: session.recordedAt,
            distanceMeters: distance,
            duration: duration,
            track: trackCoords,
            checkpoints: checkpointCoords,
            waypoint: nil,
            syncState: derivedSyncState
        )
    }
    
    // ACTIONS
    func renameSession(id: UUID, newName: String) {
        let cleaned = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return }
        guard let context else { return }

        do {
            let fd = FetchDescriptor<GpsSession>(predicate: #Predicate { $0.id == id })
            guard let s = try context.fetch(fd).first else { return }
            s.name = cleaned
            try context.save()

            if let idx = sessions.firstIndex(where: { $0.id == id }) {
                sessions[idx].name = cleaned
            }
        } catch {
            lastErrorMessage = error.localizedDescription
        }
    }
    
    func deleteSession(id: UUID) {
        guard let context else { return }

        do {
            let fd = FetchDescriptor<GpsSession>(predicate: #Predicate { $0.id == id })
            guard let s = try context.fetch(fd).first else { return }

            context.delete(s)
            try context.save()

            sessions.removeAll { $0.id == id }
        } catch {
            lastErrorMessage = error.localizedDescription
        }
    }
    
    func exportGpx(id: UUID) -> URL? {
        guard let session = sessions.first(where: { $0.id == id }) else { return nil }

        do {
            return try gpxExportManager.writeTempGpx(for: session)
        } catch {
            lastErrorMessage = error.localizedDescription
            return nil
        }
    }
    
    func syncSession(id: UUID) async{
        guard let context, let sessionRepository, let locationRepository else { return }
        guard let idx = sessions.firstIndex(where: { $0.id == id }) else { return }
        
        if sessions[idx].syncState == .syncing { return }
        sessions[idx].syncState = .syncing
        lastErrorMessage = nil
        
        do {
            // TODO: METHOD GET SESSSION BY ID
            let fd = FetchDescriptor<GpsSession>(predicate: #Predicate { $0.id == id })
            guard let localSession = try context.fetch(fd).first else {
                throw APIError.requestFailed(message: "Local session not found")
            }
            
            guard let sessionTypeId = localSession.sessionType?.id else {
                throw APIError.requestFailed(message: "Session type missing (cannot create remote session)")
            }
            
            let remoteId: UUID
            if let rid = localSession.remoteId {
                remoteId = rid
            } else {
                remoteId = try await syncSessionManager.syncRemoteSession(
                    for: localSession,
                    sessionTypeId: sessionTypeId,
                    context: context
                )
            }
            
            let locs = try locationRepository.getSessionLocations(for: localSession)
            
            _ = try await syncSessionManager.syncRemoteLocations(
                sessionRemoteId: remoteId,
                localLocations: locs,
                context: context
            )
            sessions[idx].syncState = .synced
        } catch {
            sessions[idx].syncState = .failed
            lastErrorMessage = error.localizedDescription
        }
    }
}
