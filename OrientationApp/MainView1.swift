//
//  ContentView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 06.12.2025.
//

import SwiftUI
import CoreLocation

// THIS WILL GO TO TRACKING SCREEN
struct MainView1: View {
    @StateObject var locationViewModel = LocationViewModel()
    @StateObject var liveActivityViewModel = LiveActivityViewModel()
    
    var body: some View {
        switch locationViewModel.authorizationStatus {
        case .notDetermined:
            RequestLocationPermissionView()
                .environmentObject(locationViewModel)
        case .restricted:
            // TODO: NICER VIEW
            Text("Restricted")
        case .denied:
            // TODO: NICER VIEW
            Text("Denied")
        case .authorizedAlways, .authorizedWhenInUse:
            TrackingView()
                .environmentObject(locationViewModel)
                .environmentObject(liveActivityViewModel)
        @unknown default:
            Text("Unknown")
        }
    }
}

#Preview {
    MainView1()
}
