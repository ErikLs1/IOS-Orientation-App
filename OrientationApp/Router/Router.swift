//
//  Router.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class Router<Route: Hashable>: ObservableObject {
    @Published var path = NavigationPath()

    func navigate(to route: Route) { path.append(route) }

    func back() {
        if path.count > 0 { path.removeLast() }
    }

    func toRoot() {
        path = NavigationPath()
    }
}
