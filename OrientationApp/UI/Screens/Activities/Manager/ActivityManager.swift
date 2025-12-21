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
import OSLog
import SwiftData

final class ActivityManager: ObservableObject {
    @Published private(set) var sessions: [ActivitySession] = [] {
        didSet {
            AppLog.activity.debug("sessions updated -> count=\(self.sessions.count)")
        }
    }
    
    @Published var lastErrorMessage: String?
    
    private var context: ModelContext?
    private var sessionRepository: IGpsSessionRepository?
    private var locationRepository: IGpsLocationRepository?
    
    // TODO: LATER USE INTERFACES
    private func ensureRepositoriesLoaded(using context: ModelContext) {
        if self.context != nil { return }
        
        self.context = context
        let typeRepo = GpsLocationTypeRepository(context: context)
        self.sessionRepository = GpsSessionRepository(context: context)
        self.locationRepository = GpsLocationRepository(context: context, locationTypeRepository: typeRepo)
    }
    
    // MARK: - Loading
    
    func loadSessions(using context: ModelContext) {
        AppLog.activity.info("loadSessions() called")
        ensureRepositoriesLoaded(using: context)
        
        guard let sessionRepository, let locationRepository else { return }
        
        do {
            let finished = try sessionRepository.getAllFinishedSessions() ?? []
            
            var mapped: [ActivitySession] = []
            mapped.reserveCapacity(finished.count)
            for s in finished {
                let locs = try locationRepository.getSessionLocations(for: s)
                mapped.append(makeActivitySession(from: s, locations: locs))
            }
            
            self.sessions = mapped
            AppLog.activity.info("Session loaded successfully")
        } catch {
            lastErrorMessage = "Failed to load session"
            AppLog.activity.error("Failed to load sessions")
        }
    }
    
    private func makeActivitySession(from session: GpsSession, locations: [GpsLocation]) -> ActivitySession {
        let sorted = locations.sorted { $0.recordedAt < $1.recordedAt }
        
        let locPoints = sorted.filter { $0.type?.id == LocationTypeIds.loc }
        let cpPoints  = sorted.filter { $0.type?.id == LocationTypeIds.cp }
        
        let trackCoords = locPoints.map { $0.clLocation.coordinate }
        let checkpointCoords = cpPoints.map { $0.clLocation.coordinate }
        
        // distance from LOC points
        let locCL = locPoints.map { $0.clLocation }
        var distance: Double = 0
        if locCL.count >= 2 {
            for i in 1..<locCL.count {
                distance += locCL[i].distance(from: locCL[i - 1])
            }
        }
        // duration: start at session.recordedAt, end at last LOC (or session start)
        let endTime = locPoints.last?.recordedAt ?? session.recordedAt
        let duration = max(0, endTime.timeIntervalSince(session.recordedAt))

        return ActivitySession(
            id: session.id,
            name: session.name,
            recordedAt: session.recordedAt,
            distanceMeters: distance,
            duration: duration,
            track: trackCoords,
            checkpoints: checkpointCoords,
            waypoint: nil,
            syncState: .notSynced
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

            // update UI (or call loadSessions(using:) if you prefer)
            if let idx = sessions.firstIndex(where: { $0.id == id }) {
                sessions[idx].name = cleaned
            }
            AppLog.activity.info("Session renamed successfully")
        } catch {
            lastErrorMessage = error.localizedDescription
            AppLog.activity.error("Failed to rename session")
        }
    }
    
    func deleteSession(id: UUID) {
        guard let context else { return }

        do {
            let fd = FetchDescriptor<GpsSession>(predicate: #Predicate { $0.id == id })
            guard let s = try context.fetch(fd).first else { return }

            context.delete(s)       // with cascade rule, locations should be deleted too
            try context.save()

            sessions.removeAll { $0.id == id }
            AppLog.activity.info("Loaded session successfully")
        } catch {
            lastErrorMessage = error.localizedDescription
            AppLog.activity.error("Failed to delete session")
        }
    }
    
    func exportGpx(id: UUID) -> URL? {
        guard let session = sessions.first(where: { $0.id == id }) else { return nil }
        AppLog.activity.info("exportGpx id=\(id.uuidString) name=\(session.name)")
        
        // For now reuse your GPXExporter (global enum).
        return GPXExporter.writeTempGpx(for: session)
    }
    
    func syncSession(id: UUID) async{
        guard let idx = sessions.firstIndex(where: { $0.id == id }) else { return }
        
        if sessions[idx].syncState == .syncing {
            AppLog.activity.info("syncSession ignored -> already syncing id=\(id.uuidString)")
            return
        }
        
        AppLog.activity.info("syncSession start id=\(id.uuidString)")
        sessions[idx].syncState = .syncing
        
        // Stub: fake network delay
        try? await Task.sleep(nanoseconds: 800_000_000)
        
        // Stub result
        sessions[idx].syncState = .synced
        AppLog.activity.info("syncSession success id=\(id.uuidString)")
    }
}
