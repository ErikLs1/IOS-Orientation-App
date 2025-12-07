//
//  AppState.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import Foundation
import Combine

enum AppTab: Hashable {
    case home
    case track
    case activities
    case you
}

@MainActor
final class AppState: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var selectedTab: AppTab = .home

    func login() { isAuthenticated = true }
    func logout() { isAuthenticated = false }
}
