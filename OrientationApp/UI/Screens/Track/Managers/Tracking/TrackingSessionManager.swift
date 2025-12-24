//
//  TrackingSessionManager.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import Foundation
import CoreLocation
import CoreFoundation
import SwiftData
import Combine
import OSLog

// TODO: LATER IMPLEMENT DELETING THE WAYPOINT
@MainActor
final class TrackingSessionManager: ObservableObject {
    
    @Published private(set) var isTracking: Bool = false
    @Published private(set) var sessionId: UUID?
    @Published private(set) var sessionName: String = "New Session"
    
    // TRACK DATA
    @Published private(set) var track: [CLLocation] = []
    @Published private(set) var checkpoints: [CLLocation] = []
    @Published private(set) var waypoints: [CLLocation] = []
    
    // TIMER
    @Published private(set) var startDate: Date?
    @Published private(set) var elapsed: TimeInterval = 0
    
    private var timer: Timer?
    private var activeSession: GpsSession?
    
    // REPOS
    private let sessionRepository: IGpsSessionRepository
    private let locationRepository: IGpsLocationRepository
    
    private let context: ModelContext
    private let syncService = SyncSessionManager() // TODO: USE INTERFACE
    
    var onMarkerRequestedFromLiveActivity: (() -> Void)?
    
    // TODO: use intefaces
    init(context: ModelContext) {
        self.context = context
        let typeRepo = GpsLocationTypeRepository(context: context)
        self.sessionRepository = GpsSessionRepository(context: context)
        self.locationRepository = GpsLocationRepository(context: context, locationTypeRepository: typeRepo)
        
        resotereActiveSessionFromDatabase()
    }
    
    private func resotereActiveSessionFromDatabase() {
        do {
            guard let session = try sessionRepository.getActiveSession() else { return }
            activeSession = session
            sessionId = session.id
            sessionName = session.name
            isTracking = true
            
            startDate = session.recordedAt
            startTimer()
            
            let locs = try locationRepository.getSessionLocations(for: session)
            
            track = locs
                .filter { $0.type?.id == LocationTypeIds.loc }
                .map { $0.clLocation }
            
            checkpoints = locs
                .filter { $0.type?.id == LocationTypeIds.cp }
                .map { $0.clLocation }
            
            waypoints = locs
                .filter { $0.type?.id == LocationTypeIds.wp }
                .map { $0.clLocation }
        } catch {
            AppLog.tracking.error("restoreFromDatabase failed")
        }
    }
    
    // SESSION LIFECYCLY
    // TODO: PASS SESSION TYPE SINCE NOW FEELS LIKE DO NOT PASS
    func startSession(name: String? = nil, sessionTypeId: UUID) {
        do {
            // GET SESSION TYPE BY ID METHOD
            let fd = FetchDescriptor<GpsSessionType>(predicate: #Predicate { $0.id == sessionTypeId })
            let sessionType = try context.fetch(fd).first
            
            let cleanName = (name?.trimmingCharacters(in: .whitespacesAndNewlines)).flatMap { $0.isEmpty ? nil : $0 }
            let session = try sessionRepository.createSession(
                name: cleanName ?? "New Session",
                details: "some details of the sesssion",
                sessionType: sessionType
            )
            
            activeSession = session
            sessionId = session.id
            sessionName = session.name
            isTracking = true
            
            track.removeAll()
            checkpoints.removeAll()
            waypoints.removeAll()
            
            startDate = session.recordedAt
            startTimer()
            
            // ✅ best-effort remote creation (don’t block local tracking)
              Task {
                  do {
                      _ = try await self.syncService.syncRemoteSession(
                          for: session,
                          sessionTypeId: sessionTypeId,
                          context: self.context
                      )
                  } catch {
                      // offline / not logged in → fine, you’ll create remote later on manual Sync
                      AppLog.tracking.error("Remote session create failed: \(error.localizedDescription)")
                  }
              }
        } catch {
            AppLog.tracking.error("startSession failed: \(error.localizedDescription)")
        }
        startTimer()
    }
    
    func finishSession() {
        guard let session = activeSession else {
            resetUIState()
            return
        }
        
        do {
            try sessionRepository.finishSession(session)
            AppLog.tracking.info("Session finished successfully")
        } catch {
            AppLog.tracking.error("Failed to finish sesssion")
        }
        
        resetUIState()
    }
    
    private func resetUIState() {
        AppLog.tracking.info("resetSession() called")
        isTracking = false
        sessionId = nil
        sessionName = "New Session"
        
        track.removeAll()
        checkpoints.removeAll()
        waypoints.removeAll()
        
        stopTimer(reset: true)
    }
    
    // SESSION ACTIONS
    func addLocationPoint(_ location: CLLocation) {
        guard isTracking, let session = activeSession else { return }
        
        do {
            try locationRepository.addLocation(
                session: session,
                typeId: LocationTypeIds.loc,
                location: location
            )
            track.append(location)
            AppLog.tracking.info("Location `LOC` added successfully")
        } catch {
            AppLog.tracking.error("Failed to add location")
        }
    }
    
    func addCheckpoint(_ location: CLLocation) {
        guard isTracking, let session = activeSession else { return } // todo: add helper
        
        do {
            try locationRepository.addLocation(
                session: session,
                typeId: LocationTypeIds.cp,
                location: location
            )
            checkpoints.append(location)
            AppLog.tracking.info("Location `CP` added successfully")
        } catch {
            AppLog.tracking.error("Failed to add location")
        }
    }
    
    func addWaypoint(_ location: CLLocation) {
        guard isTracking, let session = activeSession else { return }
        
        do {
            try locationRepository.addLocation(
                session: session,
                typeId: LocationTypeIds.wp,
                location: location
            )
            waypoints.append(location)
            AppLog.tracking.info("Location `WP` added successfully")
        } catch {
            AppLog.tracking.error("Failed to add location")
        }
    }
    
    func removeAllWaypoints() {
        AppLog.tracking.info("removeAllWaypoints()")
        waypoints.removeAll()
    }
    
    // TIMER
    private func startTimer() {
        if startDate == nil { startDate = Date() }
        
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self, let startDate = self.startDate else { return }
            self.elapsed = Date().timeIntervalSince(startDate)
        }
        if let timer { RunLoop.main.add(timer, forMode: .common) }
        AppLog.tracking.debug("timer started")
    }
    
    private func stopTimer(reset: Bool) {
        timer?.invalidate()
        timer = nil
        if reset {
            startDate = nil
            elapsed = 0
        }
        AppLog.tracking.debug("timer stopped reset=\(reset)")
    }
    
    // TODO: MORE TO LIVE ACTIVITY? AND SIMPLY CALL START ACTIVITY?
    
    // LIVE ACTIVITY INTENT BRIDGE
    func startListeningForLiveActivityMarkerIntent() {
        let notificationName = CFNotificationName("com.mapwithwidget.addMarker" as CFString)
        CFNotificationCenterAddObserver(
            CFNotificationCenterGetDarwinNotifyCenter(),
            Unmanaged.passUnretained(self).toOpaque(),
            { _, observer, _, _, _ in
                guard let observer = observer else { return }
                let manager = Unmanaged<TrackingSessionManager>.fromOpaque(observer).takeUnretainedValue()
                DispatchQueue.main.async {
                    manager.onMarkerRequestedFromLiveActivity?()
                }
            },
            notificationName.rawValue,
            nil,
            .deliverImmediately
        )
        AppLog.tracking.info("startListeningForLiveActivityMarkerIntent() called")
    }
    
    func stopListeningForLiveActivityMarkerIntent() {
        CFNotificationCenterRemoveEveryObserver(
            CFNotificationCenterGetDarwinNotifyCenter(),
            Unmanaged.passUnretained(self).toOpaque()
        )
        AppLog.tracking.info("stopListeningForLiveActivityMarkerIntent() called")
    }
}

