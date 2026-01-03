//
//  AuthCard.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 03.01.2026.
//

import SwiftUI

struct AuthCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 14) {
            content
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(.white.opacity(0.16), lineWidth: 1)
                )
        )
        .shadow(radius: 16, y: 8)
    }
}
