//
//  TrackingView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 06.12.2025.
//

import SwiftUI

struct TrackingView: View {
    @EnvironmentObject var locationViewModel: LocationViewModel
    @EnvironmentObject var liveActivityViewModel: LiveActivityViewModel
    
    var body: some View {
        VStack {
            Text(String(format: "%.2f meters", locationViewModel.distance))
            Button("Live") {
                liveActivityViewModel.startActivity()
            }
            Button("Stop") {
                liveActivityViewModel.endActivity(dismissTimeInterval: 10.0)
            }
        }
        .padding()
        MapView(track: locationViewModel.track)
            .onAppear {
                locationViewModel.locationDataUpdateCallback = liveActivityViewModel.updateActivity
            }
    }
}

#Preview {
    TrackingView()
}
