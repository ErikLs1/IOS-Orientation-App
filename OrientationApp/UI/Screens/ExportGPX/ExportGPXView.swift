//
//  ExportGPXView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI

struct ExportGPXView: View {
    @EnvironmentObject private var router: Router<AppRoute>

    var body: some View {
        Text("ExportGPX")
            .font(.largeTitle)
            .onTapGesture { router.toRoot() }
    }
}

#Preview {
    ExportGPXView()
}
