//
//  AppTabsView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI

struct AppTabsView: View {
    
    @State private var selectedTab: AppTab = .home
    @State private var lastNonTrackTab: AppTab = .home
    @State private var showTrackSheet = false
    
    var body: some View {
        TabView {
            NavigationStack { HomeView() }
                .tabItem { Label("Home", systemImage: "house.fill") }
            
            NavigationStack { ActivitiesView() }
                .tabItem { Label("Activities", systemImage: "list.bullet.rectangle") }
            
            NavigationStack { TrackView() }
                .tabItem { Label("Track", systemImage: "location.fill.viewfinder") }
            
            NavigationStack { YouView() }
                .tabItem { Label("You", systemImage: "person.fill") }
        }
        .tint(Theme.orange)
    }
}

enum Theme {
    static let orange = Color(hex: 0xFC4C02)
}

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

#Preview {
    AppTabsView()
}

