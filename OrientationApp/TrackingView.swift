//
//  TrackingView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 06.12.2025.
//

import SwiftUI
import CoreLocation

struct TrackingView: View {
    @EnvironmentObject var locationViewModel: LocationViewModel
    @EnvironmentObject var liveActivityViewModel: LiveActivityViewModel
    
    var body: some View {
        ZStack {
            // Map fills the screen
            MapView(
                track: locationViewModel.track,
                markers: locationViewModel.markers
            )
            .ignoresSafeArea(edges: .bottom)

            // Top overlay: distance + live activity controls
            VStack(spacing: 8) {
                HStack {
                    Text(String(format: "%.2f meters", locationViewModel.distance))
                        .font(.headline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial, in: Capsule())
                    Spacer()
                    Button {
                        locationViewModel.addMarker()
                    } label: {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                            .background(Theme.orange, in: Circle())
                            .shadow(radius: 10, y: 6)
                    }
                    .accessibilityLabel("Add Marker")
                }
                .padding(.horizontal, 16)

                HStack(spacing: 12) {
                    Button("Live") {
                        liveActivityViewModel.startActivity()
                    }
                    .buttonStyle(.borderedProminent)

                    Button("Stop") {
                        liveActivityViewModel.endActivity(dismissTimeInterval: 10.0)
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.horizontal, 16)

                Spacer()
            }
            .padding(.top, 12)
        }
        .onAppear {
            // Start location updates if already authorized; keep Live Activity updates hooked
            if locationViewModel.authorizationStatus == .authorizedAlways ||
               locationViewModel.authorizationStatus == .authorizedWhenInUse {
                // startLocationUpdates is private; authorization change will trigger it,
                // so just ensure authorization is requested if needed.
            } else {
                locationViewModel.requestPermission()
            }
            locationViewModel.locationDataUpdateCallback = liveActivityViewModel.updateActivity
        }
    }
}

#Preview {
    TrackingView()
}
