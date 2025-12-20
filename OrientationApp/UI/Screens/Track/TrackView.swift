//
//  TrackView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI
import OSLog
import MapKit

struct TrackView: View {
    @State private var overlayVisible = false
    @State private var didInitialFocus = false
    
    @State private var showSessionSetup = false
    @State private var draftSessionName = ""
    @State private var draftActivity: ActivityType = .orienteering
    
    
    @StateObject private var userLocationManager = UserLocationManager()
    @StateObject private var trackingSessionManager = TrackingSessionManager()
    @StateObject private var mapStateManager = MapStateManager()
    @StateObject private var liveActivityManager = LiveActivityManager()
    
    private let mapControlsTopPadding: CGFloat = 16
    private let mapControlsTrailingPadding: CGFloat = 16
    private let mapControlSize: CGFloat = 44
    private let mapControlSpacing: CGFloat = 12
    private let extraGapBelowControls: CGFloat = 8
    
    private var buttonTopOffsetUnderMapControls: CGFloat {
        let count: CGFloat = 3
        return mapControlsTopPadding
        + (count * mapControlSize)
        + ((count - 1) * mapControlSpacing)
        + extraGapBelowControls
    }
    
    var body: some View {
        TrackMapView(
            overlayVisible: $overlayVisible,
            position: $mapStateManager.position,
            trail: trackingSessionManager.track.map(\.coordinate),
            checkpoints: trackingSessionManager.checkpoints.map(\.coordinate),
            waypoints: trackingSessionManager.waypoints.map(\.coordinate),
            topOffset: buttonTopOffsetUnderMapControls,
            trailingPadding: mapControlsTrailingPadding
        )
        .trackingOverlay(isPresented: $overlayVisible) {
            TrackingActionOverlay(
                isTracking: trackingSessionManager.isTracking,
                elapsed: trackingSessionManager.elapsed,
                onStartTapped: { showSessionSetup = true },
                onFinishConfirmed: {
                    trackingSessionManager.finishSession()
                    liveActivityManager.endActivity()
                },
                onAddCheckpoint: {
                    if let loc = userLocationManager.lastLocation {
                        trackingSessionManager.addCheckpoint(loc)
                    }
                },
                onAddWaypoint: {
                    if let loc = userLocationManager.lastLocation {
                        trackingSessionManager.addWaypoint(loc)
                    }
                }
            )
        }
        .sheet(isPresented: $showSessionSetup) {
            SessionSetupSheet(
                sessionName: $draftSessionName,
                activity: $draftActivity,
                onCancel: { showSessionSetup = false },
                onStart: {
                    showSessionSetup = false
                    trackingSessionManager.startSession(name: draftSessionName)
                    
                    // seed first point if you already have location
                    if let loc = userLocationManager.lastLocation {
                        trackingSessionManager.addLocationPoint(loc)
                    }
                    
                    // Start live activity
                    liveActivityManager.startActivity(initialStartTime: .now)
                }
            )
        }
        .onAppear {
            userLocationManager.requestWhenInUsePermission()
            userLocationManager.startLocationUpdates()
            
            // When Live Activity button is tapped -> add a checkpoint (for now)
            trackingSessionManager.onMarkerRequestedFromLiveActivity = {
                if let loc = userLocationManager.lastLocation {
                    trackingSessionManager.addCheckpoint(loc)
                } else {
                    AppLog.tracking.info("marker intent ignored -> no location yet")
                }
            }

            trackingSessionManager.startListeningForLiveActivityMarkerIntent()
            
        }
        .onChange(of: userLocationManager.lastLocation) { _, loc in
            guard let loc else { return }

            mapStateManager.focusOnce(on: loc)

            if trackingSessionManager.isTracking {
                trackingSessionManager.addLocationPoint(loc)
            }
        }
    }
}

#Preview {
    TrackView()
}
