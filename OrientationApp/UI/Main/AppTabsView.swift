//
//  AppTabsView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI

struct AppTabsView: View {
    enum Tab: Hashable { case home, activities, track, you }

    @State private var selectedTab: Tab = .home
    @State private var lastNonTrackTab: Tab = .home
    @State private var showTrackSheet = false

    var body: some View {
        TabView(selection: $selectedTab) {

            NavigationStack { HomeView() }
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(Tab.home)

            NavigationStack { ActivitiesView() }
                .tabItem { Label("Activities", systemImage: "list.bullet.rectangle") }
                .tag(Tab.activities)

            // Track “tab” triggers the modal
            Color.clear
                .tabItem { Label("Track", systemImage: "location.fill.viewfinder") }
                .tag(Tab.track)

            NavigationStack { YouView() }
                .tabItem { Label("You", systemImage: "person.fill") }
                .tag(Tab.you)
        }
        .tint(Theme.orange)
        .onChange(of: selectedTab) { newValue in
            if newValue == .track {
                showTrackSheet = true
                selectedTab = lastNonTrackTab
            } else {
                lastNonTrackTab = newValue
            }
        }
        .sheet(isPresented: $showTrackSheet) {
            TrackView {
                showTrackSheet = false
            }
            // makes it feel “full screen” but still slides up from bottom
            .presentationDetents([.large])
            .presentationDragIndicator(.hidden)
            .presentationCornerRadius(0)
        }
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
