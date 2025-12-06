//
//  MapView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 06.12.2025.
//

import SwiftUI
import MapKit

struct MapView: View {
    var track: [CLLocation] // view parameter
    
    var body: some View {
        Map {
            if track.count > 1 {
                MapPolyline(coordinates: track.map{$0.coordinate})
                    .stroke(Color.orange, lineWidth: 4)
            }
        }
        .mapControls{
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
    MapView(track: [])
}
