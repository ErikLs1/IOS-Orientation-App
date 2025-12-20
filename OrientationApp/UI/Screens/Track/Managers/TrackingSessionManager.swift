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
    
    @Published private(set) var track: [CLLocation] = []
    @Published private(set) var checkpoints: [CLLocation] = []
    @Published private(set) var waypoint: [CLLocation] = []
    
    @Published private(set) var stats: TrackingStats = .empty
    
    // Optional: callback when live activity intent requests a marker
    var onMarkerRequestedFromLiveActivity: (() -> Void)?
    
    
    // SESSION LIFECYCLY
    func startSession() {
        AppLog.tracking.info("startSession() called")
    }
    
    func finishSession() {
        AppLog.tracking.info("finishSession() called")
    }
    
    func resetSession() {
        AppLog.tracking.info("resetSession() called")
    }
    
    // SESSION ACTIONS
    func addLocationPoint() {
        AppLog.tracking.info("addLocationPoint() called")
    }
    
    func addCheckpoint() {
        AppLog.tracking.info("addCheckpoint() called")
    }
    
    func addWaypoint() {
        AppLog.tracking.info("addWaypoint() called")
    }
    
    func removeWaypoint() {
        AppLog.tracking.info("removeWaypoint() called")
    }
    
    // LIVE ACTIVITY INTENT BRIDGE
    func startListeningForLiveActivityMarkerIntent() {
        let notificationName = CFNotificationName("com.mapwithwidget.addMarker" as CFString)
        CFNotificationCenterAddObserver(
            CFNotificationCenterGetDarwinNotifyCenter(),
            Unmanaged.passUnretained(self).toOpaque(),
            { _, observer, _, _, _ in
                guard let observer = observer else { return }
                let viewModel = Unmanaged<LocationViewModel>.fromOpaque(observer).takeUnretainedValue()
                DispatchQueue.main.async {
                    viewModel.addMarker(force: true)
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
