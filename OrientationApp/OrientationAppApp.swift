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
    @StateObject private var languageManager = LanguageManager()

    init() {
        SwiftDataContext.seedIfNeeded()
    }
    
    var body: some Scene {
        WindowGroup {
            MainView()
                .environmentObject(authenticationManager)
                .environmentObject(languageManager)
                .environment(\.locale, languageManager.locale)
        }
        .modelContainer(SwiftDataContext.container)
    }
}
