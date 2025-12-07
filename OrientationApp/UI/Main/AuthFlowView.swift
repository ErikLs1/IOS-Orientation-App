//
//  AuthFlowView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI

struct AuthFlowView: View {
    @StateObject private var router = Router<AuthRoute>()

    var body: some View {
        NavigationStack(path: $router.path) {
            LoginView()
                .environmentObject(router)
                .navigationDestination(for: AuthRoute.self) { route in
                    switch route {
                    case .register:
                        RegisterView()
                            .environmentObject(router)
                    }
                }
        }
    }
}

#Preview {
    AuthFlowView()
}
