//
//  RegisterView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI

struct RegisterView: View {
    @EnvironmentObject private var router: Router<AuthRoute>
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Register")
            
            Button("Back to Login") {
                router.back()
            }
        }
        .font(.title)
        .padding()
    }

}

#Preview {
    NavigationStack { RegisterView() }
}
