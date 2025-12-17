//
//  LoginView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router<AuthRoute>
    
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Login")
            
            Button("Login") {
                appState.login()
            }
            
            Button("Register") {
                router.navigate(to: .register)
            }
        }
        .font(.title)
        .padding()
    }

}

#Preview {
    NavigationStack { LoginView() }
}
