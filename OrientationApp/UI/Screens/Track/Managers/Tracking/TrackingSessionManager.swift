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
    }
    
    // SESSION ACTIONS
    func addLocationPoint(_ location: CLLocation) {
        guard isTracking else { return }
        track.append(location)
        AppLog.tracking.debug("addLocationPoint lat=\(location.coordinate.latitude), lon=\(location.coordinate.longitude)")
    }
    
    func addCheckpoint(_ location: CLLocation) {
        guard isTracking else { return }
        checkpoints.append(location)
        AppLog.tracking.info("addCheckpoint count=\(self.checkpoints.count)")
    }
    
    func addWaypoint(_ location: CLLocation) {
        guard isTracking else { return }
        waypoints.append(location)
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

