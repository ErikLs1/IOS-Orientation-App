//
//  TrackView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI
import MapKit

struct TrackView: View {
    @State private var controlsVisible = false
    @State private var isTracking = false
    
    // ✅ timer state lives here (persists when sheet closes)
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
            
            if controlsVisible {
                Color.black.opacity(0.18)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
                            controlsVisible = false
                        }
                    }
                    .transition(.opacity)
            }
            
            if controlsVisible {
                TrackingControlsSheet(
                    isTracking: $isTracking,
                    elapsed: elapsed,                       // ✅ pass elapsed
                    onStart: {
                        isTracking = true
                        startTimerIfNeeded()              // ✅ start in parent
                    },
                    onFinish: {
                        isTracking = false
                        stopTimer(reset: true)            // ✅ stop in parent
                    },
                    onAddCheckpoint: { print("Add CP") },
                    onAddWaypoint: { print("Add WP") }
                )
                .padding(.horizontal, 16)
                .padding(.bottom, 84)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            
            VStack {
                HStack {
                    Spacer()
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
                            controlsVisible.toggle()
                        }
                    } label: {
                        Image(systemName: controlsVisible ? "xmark" : "slider.horizontal.3")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.primary)
                            .frame(width: 44, height: 44)
                            .background(.ultraThinMaterial, in: Circle())
                            .shadow(radius: 10, y: 6)
                    }
                    .padding(.trailing, mapControlsTrailingPadding)
                }
                Spacer()
            }
            .padding(.top, buttonTopOffsetUnderMapControls)
        }
        .onChange(of: isTracking) { _, newValue in
            if newValue {
                startTimerIfNeeded()
            } else {
                stopTimer(reset: true)
            }
        }
        .onDisappear {
            // optional: if you want to keep tracking even if you navigate away, remove this
            stopTimer(reset: false)
        }
    }
    
    // MARK: - Timer helpers (parent)
    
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
