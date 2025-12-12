//
//  MapView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 06.12.2025.
//

import SwiftUI
import MapKit
import CoreLocation

struct MapView: View {
    var track: [CLLocation]
    var markers: [CLLocation] = []

    var body: some View {
        Map {
            // Track polyline
            if track.count > 1 {
                MapPolyline(coordinates: track.map { $0.coordinate })
                    .stroke(Theme.orange, lineWidth: 4)
            }

            // Markers
            ForEach(Array(markers.enumerated()), id: \.offset) { idx, loc in
                Marker("CP \(idx + 1)", systemImage: "mappin.and.ellipse", coordinate: loc.coordinate)
            }
        }
        .mapControls {
            MapCompass()
            MapScaleView()
            MapUserLocationButton()
            MapPitchToggle()
        }
        .mapControlVisibility(.visible)
        .mapStyle(.hybrid(elevation: .realistic))
    }
}

#Preview {
    MapView(track: [], markers: [])
}
