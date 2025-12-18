//
//  TrackView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI
import MapKit

struct TrackView: View {
    @State private var overlayVisible = false
    @State private var isTracking = false
    
    @State private var startDate: Date? = nil
    @State private var elapsed: TimeInterval = 0
    @State private var timer: Timer? = nil
    
    @State private var position:MapCameraPosition = .automatic
    @State private var didInitialFocus = false
    
    @StateObject private var userLocationManager = UserLocationManager()
    
    @State private var showSessionSetup = false
    @State private var draftSessionName = ""
    @State private var draftActivity: ActivityType = .orienteering

    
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
            position: $position,
            topOffset: buttonTopOffsetUnderMapControls,
            trailingPadding: mapControlsTrailingPadding
        )
        .trackingOverlay(isPresented: $overlayVisible) {
            TrackingActionOverlay(
                isTracking: isTracking,
                elapsed: elapsed,
                onStartTapped: { showSessionSetup = true },
                onFinishConfirmed: { isTracking = false },
                onAddCheckpoint: { print("Add CP") },
                onAddWaypoint: { print("Add WP") }
            )
        }
        .sheet(isPresented: $showSessionSetup) {
            SessionSetupSheet(
                sessionName: $draftSessionName,
                activity: $draftActivity,
                onCancel: { showSessionSetup = false },
                onStart: {
                    showSessionSetup = false
                    isTracking = true
                    // UI-only: you now have draftSessionName + draftActivity available
                    // (hook up logic later if you want)
                }
            )
        }
        .onAppear {
            userLocationManager.requestWhenInUsePermission()
        }
        .onChange(of: userLocationManager.lastLocation) { _, newLoc in
            guard !didInitialFocus, let newLoc else { return }
            didInitialFocus = true
            
            withAnimation {
                position = .region(MKCoordinateRegion(
                    center: newLoc.coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                ))
            }
        }
        .onDisappear { stopTimer(reset: false) }
    }
    
    private func startTimerIfNeeded() {
        if startDate == nil { startDate = Date() }
        
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            guard let startDate else { return }
            elapsed = Date().timeIntervalSince(startDate)
        }
        if let timer { RunLoop.main.add(timer, forMode: .common) }
    }
    
    private func stopTimer(reset: Bool) {
        timer?.invalidate()
        timer = nil
        if reset {
            startDate = nil
            elapsed = 0
        }
    }
}

#Preview {
    TrackView()
}
