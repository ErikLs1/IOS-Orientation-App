//
//  TrackMapView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import SwiftUI
import MapKit

struct TrackMapView: View {
    @Binding var overlayVisible: Bool
    @Binding var position: MapCameraPosition
    
    let trail: [CLLocationCoordinate2D]
    let checkpoints: [CLLocationCoordinate2D]
    let waypoints: [CLLocationCoordinate2D]
    
    let topOffset: CGFloat
    let trailingPadding: CGFloat
    
    var body: some View {
        ZStack {
            Map(position: $position){
                UserAnnotation() // shows user on the map
                // ✅ Orange trail
                if trail.count > 1 {
                    MapPolyline(coordinates: trail)
                        .stroke(Theme.orange, lineWidth: 4)
                }
                
                // ✅ CP markers
                ForEach(Array(checkpoints.enumerated()), id: \.offset) { idx, cp in
                    Marker("CP \(idx + 1)", systemImage: "flag.fill", coordinate: cp)
                }
                
                // ✅ WP markers (since you keep all of them)
                ForEach(Array(waypoints.enumerated()), id: \.offset) { idx, wp in
                    Marker("WP \(idx + 1)", systemImage: "mappin.circle.fill", coordinate: wp)
                }
            }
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
                    .padding(.trailing, trailingPadding)
                }
                Spacer()
            }
            .padding(.top, topOffset)
        }
    }
}

#Preview {
    //    TrackMapView()
}
