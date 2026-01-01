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
                .tabItem { Label(L10n.Tabs.home, systemImage: Icons.Tabs.home) }
            
            NavigationStack { ActivitiesView() }
                .tabItem { Label(L10n.Tabs.activities, systemImage: Icons.Tabs.activities) }
            
            NavigationStack { TrackView() }
                .tabItem { Label(L10n.Tabs.track, systemImage: Icons.Tabs.track) }
            
            NavigationStack { YouView() }
                .tabItem { Label(L10n.Tabs.you, systemImage: Icons.Tabs.you) }
        }
        .tint(Theme.orange)
    }
}

#Preview {
    AppTabsView()
}

