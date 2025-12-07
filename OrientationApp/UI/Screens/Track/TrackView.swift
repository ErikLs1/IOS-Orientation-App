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
    @State private var controlsDetent: TrackingControlsSheet.Detent = .expanded

    // UI-only state for now
    @State private var isTracking = false

    // Layout constants to place our button under the built-in Map controls cluster
    private let mapControlsTopPadding: CGFloat = 16
    private let mapControlsTrailingPadding: CGFloat = 16
    private let mapControlSize: CGFloat = 44
    private let mapControlSpacing: CGFloat = 12
    private let extraGapBelowControls: CGFloat = 8

    private var buttonTopOffsetUnderMapControls: CGFloat {
        // You currently have 3 map controls:
        // MapCompass(), MapUserLocationButton(), MapPitchToggle()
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

            // Tap outside to close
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

            // Bottom overlay sheet
            if controlsVisible {
                TrackingControlsSheet(
                    detent: $controlsDetent,
                    isTracking: $isTracking,
                    onStart: { isTracking = true },
                    onFinish: { isTracking = false },
                    onAddCheckpoint: { print("Add CP") },
                    onAddWaypoint: { print("Add WP") }
                )
                .padding(.horizontal, 16)
                .padding(.bottom, 84) // keep above tab bar (adjust if needed)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            // Top-right round button UNDER MapCompass/UserLocation/Pitch
            VStack {
                HStack {
                    Spacer()
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
                            controlsVisible.toggle()
                            controlsDetent = .expanded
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
    }
}


#Preview {
    TrackView()
}
