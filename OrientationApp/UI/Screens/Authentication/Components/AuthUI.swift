//
//  AuthUI.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 22.12.2025.
//

import SwiftUI

// TODO: DIVIDE INTO SEPARATE FILES/COMPONENTS
struct AuthBackground: View {
    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()

            // subtle orange glow, matches Theme.orange usage
            Circle()
                .fill(Theme.orange.opacity(0.18))
                .blur(radius: 80)
                .offset(x: 140, y: -140)

            Circle()
                .fill(Color.primary.opacity(0.06))
                .blur(radius: 90)
                .offset(x: -160, y: 220)
        }
    }
}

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

struct AuthField: View {
    let title: LocalizedStringKey
    let systemImage: String
    var isSecure: Bool = false

    @Binding var text: String

    var keyboardType: UIKeyboardType = .default
    var textContentType: UITextContentType? = nil
    var submitLabel: SubmitLabel = .next
    var onSubmit: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.orange)
                .frame(width: 22)

            Group {
                if isSecure {
                    SecureField(title, text: $text)
                } else {
                    TextField(title, text: $text)
                }
            }
            .keyboardType(keyboardType)
            .textContentType(textContentType)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .submitLabel(submitLabel)
            .onSubmit { onSubmit?() }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        )
    }
}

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
