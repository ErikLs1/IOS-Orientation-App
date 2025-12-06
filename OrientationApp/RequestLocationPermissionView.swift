//
//  RequestLocationPermissionView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 06.12.2025.
//

import SwiftUI

struct RequestLocationPermissionView: View {
    @EnvironmentObject var locationViewModel: LocationViewModel
    
    var body: some View {
        Button("Allow tracking") {
            locationViewModel.requestPermission()
        }
    }
}

// be sure of backgoround modes an privacy strings in project settings
#Preview {
    RequestLocationPermissionView()
}
