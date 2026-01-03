//
//  AuthPrimaryButton.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 03.01.2026.
//

import SwiftUI

struct AuthPrimaryButton: View {
    let title: LocalizedStringKey
    let isLoading: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                }
                Text(isLoading ? "Please wait…" : title)
                    .font(.headline)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
        .foregroundStyle(.white)
        .background(Theme.orange, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .opacity(isLoading ? 0.85 : 1.0)
    }
}
