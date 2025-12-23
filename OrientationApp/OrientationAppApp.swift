//
//  OrientationAppApp.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 06.12.2025.
//

import SwiftUI
import SwiftData

@main
struct OrientationAppApp: App {
    @StateObject private var authenticationManager = AuthenticationManager()

    init() {
        SwiftDataContext.seedIfNeeded()
    }
    
    var body: some Scene {
        WindowGroup {
            MainView()
                .environmentObject(authenticationManager)
        }
        .modelContainer(SwiftDataContext.container)
    }
}
