//
//  OrientationAppApp.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 06.12.2025.
//

import SwiftUI

@main
struct OrientationAppApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            MainView1()
//            MainView()
//                .environmentObject(appState)
        }
    }
}
