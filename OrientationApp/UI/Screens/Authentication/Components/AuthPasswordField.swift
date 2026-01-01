//
//  AuthPasswordField.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 23.12.2025.
//

import SwiftUI

struct AuthPasswordField: View {
    let title: LocalizedStringKey
    let systemImage: String

    @Binding var text: String

    var textContentType: UITextContentType? = .password
    var submitLabel: SubmitLabel = .go
    var onSubmit: (() -> Void)? = nil

    @State private var isRevealed = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.orange)
                .frame(width: 22)

            Group {
                if isRevealed {
                    TextField(title, text: $text)
                } else {
                    SecureField(title, text: $text)
                }
            }
            .textContentType(textContentType)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .submitLabel(submitLabel)
            .onSubmit { onSubmit?() }

            Button {
                isRevealed.toggle()
            } label: {
                Image(systemName: isRevealed ? Icons.Auth.eyeSlash : Icons.Auth.eye)
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isRevealed ? "Hide password" : "Show password")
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
