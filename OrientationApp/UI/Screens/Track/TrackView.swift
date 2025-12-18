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
        ZStack {
            Map()
                .mapControls {
                    MapCompass()
                    MapUserLocationButton()
                    MapPitchToggle()
                }
                .mapControlVisibility(.visible)
                .mapStyle(.hybrid(elevation: .realistic))
                .ignoresSafeArea(edges: [.bottom])

            VStack {
                HStack {
                    Spacer()
                    Button {
                        withAnimation(TrackingOverlayAnimation.animation) {
                            overlayVisible.toggle()
                        }
                    } label: {
                        Image(systemName: overlayVisible ? "xmark" : "slider.horizontal.3")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.primary)
                            .frame(width: 44, height: 44)
                            .background(.ultraThinMaterial, in: Circle())
                            .shadow(radius: 10, y: 6)
                    }
                    .padding(.trailing, mapControlsTopPadding)
                }
                Spacer()
            }
            .padding(.top, buttonTopOffsetUnderMapControls)
        }
        .trackingOverlay(isPresented: $overlayVisible) {
            TrackingActionOverlay(
                isTracking: isTracking,
                elapsed: elapsed,
                onStartTapped: { isTracking = true },
                onFinishConfirmed: { isTracking = false },
                onAddCheckpoint: { print("Add CP") },
                onAddWaypoint: { print("Add WP") }
            )
        }
        .onChange(of: isTracking) { _, newValue in
            if newValue { startTimerIfNeeded() }
            else { stopTimer(reset: true) }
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
