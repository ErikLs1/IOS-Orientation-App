//
//  MainView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI

struct MainView: View {
    @EnvironmentObject private var authenticationManager: AuthenticationManager

    var body: some View {
        if authenticationManager.isAuthenticated {
            AppTabsView()
        } else {
            AuthFlowView()
        }
    }
}

#Preview {
    MainView()
}
