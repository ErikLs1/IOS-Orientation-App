//
//  TrackingSessionManager.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import Foundation
import CoreLocation
import CoreFoundation
import Combine
import OSLog

// TODO: LATER IMPLEMENT DELETING THE WAYPOINT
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
    
    var onMarkerRequestedFromLiveActivity: (() -> Void)?
    //----------Change later temp solution ----------------
    // PERSISTENCE
    private let persistenceURL: URL = {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = base.appendingPathComponent("Tracking", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("session.json")
    }()

    private struct PersistedState: Codable {
        var isTracking: Bool
        var sessionId: UUID?
        var sessionName: String
        var startDate: Date?
        var track: [CodableLocation]
        var checkpoints: [CodableLocation]
        var waypoints: [CodableLocation]
    }

    private struct CodableLocation: Codable {
        var latitude: Double
        var longitude: Double
        var altitude: Double
        var horizontalAccuracy: Double
        var verticalAccuracy: Double
        var speed: Double
        var course: Double
        var timestamp: Date

        init(_ loc: CLLocation) {
            latitude = loc.coordinate.latitude
            longitude = loc.coordinate.longitude
            altitude = loc.altitude
            horizontalAccuracy = loc.horizontalAccuracy
            verticalAccuracy = loc.verticalAccuracy
            speed = loc.speed
            course = loc.course
            timestamp = loc.timestamp
        }

        var clLocation: CLLocation {
            CLLocation(
                coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: longitude),
                altitude: altitude,
                horizontalAccuracy: horizontalAccuracy,
                verticalAccuracy: verticalAccuracy,
                course: course,
                speed: speed,
                timestamp: timestamp
            )
        }
    }

    init() {
        restoreFromDisk()
    }

    private func persist() {
        let state = PersistedState(
            isTracking: isTracking,
            sessionId: sessionId,
            sessionName: sessionName,
            startDate: startDate,
            track: track.map(CodableLocation.init),
            checkpoints: checkpoints.map(CodableLocation.init),
            waypoints: waypoints.map(CodableLocation.init)
        )
        do {
            let data = try JSONEncoder().encode(state)
            try data.write(to: persistenceURL, options: .atomic)
            AppLog.tracking.debug("persist() wrote state")
        } catch {
            AppLog.tracking.error("persist() failed: \(error.localizedDescription)")
        }
    }

    private func restoreFromDisk() {
        do {
            let data = try Data(contentsOf: persistenceURL)
            let state = try JSONDecoder().decode(PersistedState.self, from: data)
            self.isTracking = state.isTracking
            self.sessionId = state.sessionId
            self.sessionName = state.sessionName
            self.startDate = state.startDate
            self.track = state.track.map { $0.clLocation }
            self.checkpoints = state.checkpoints.map { $0.clLocation }
            self.waypoints = state.waypoints.map { $0.clLocation }
            if isTracking {
                startTimer()
            }
            AppLog.tracking.info("restoreFromDisk() restored state, isTracking=\(self.isTracking)")
        } catch {
            AppLog.tracking.info("restoreFromDisk() no state to restore or failed: \(error.localizedDescription)")
        }
    }

    private func clearPersistence() {
        try? FileManager.default.removeItem(at: persistenceURL)
        AppLog.tracking.debug("clearPersistence() removed file")
    }
    //----------Change later temp solution ----------------
    
    // SESSION LIFECYCLY
    func startSession(name: String? = nil) {
        AppLog.tracking.info("startSession() called")

        sessionId = UUID()
        if let name, !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            sessionName = name
        }

        isTracking = true

        // reset session state
        track.removeAll()
        checkpoints.removeAll()
        waypoints.removeAll()

        startTimer()
        persist()
    }

    func finishSession() {
        AppLog.tracking.info("finishSession() called")
        isTracking = false
        stopTimer(reset: false)
        resetSession()
    }
    
    private func resetSession() {
        AppLog.tracking.info("resetSession() called")
        isTracking = false
        sessionId = nil
        sessionName = "New Session"
        track.removeAll()
        checkpoints.removeAll()
        waypoints.removeAll()
        stopTimer(reset: true)
        clearPersistence()
    }
    
    // SESSION ACTIONS
    func addLocationPoint(_ location: CLLocation) {
        guard isTracking else { return }
        track.append(location)
        persist()
        AppLog.tracking.debug("addLocationPoint lat=\(location.coordinate.latitude), lon=\(location.coordinate.longitude)")
    }
    
    func addCheckpoint(_ location: CLLocation) {
        guard isTracking else { return }
        checkpoints.append(location)
        persist()
        AppLog.tracking.info("addCheckpoint count=\(self.checkpoints.count)")
    }
    
    func addWaypoint(_ location: CLLocation) {
        guard isTracking else { return }
        waypoints.append(location)
        persist()
        AppLog.tracking.info("addWaypoint count=\(self.waypoints.count)")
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

