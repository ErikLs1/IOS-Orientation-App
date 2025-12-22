//
//  UserProfileCard.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 22.12.2025.
//

import SwiftUI

struct UserProfileCard: View {
    let firstName: String
    let lastName: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 34))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(Theme.orange)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Profile")
                        .font(.headline)
                    Text("Your cached account details")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }

            Divider().opacity(0.6)

            VStack(alignment: .leading, spacing: 8) {
                infoRow(label: "First name", value: firstName)
                infoRow(label: "Last name", value: lastName)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(.white.opacity(0.18), lineWidth: 1)
                )
        )
        .shadow(radius: 18, y: 10)
    }

    @ViewBuilder
    private func infoRow(label: String, value: String) -> some View {
        HStack {
            Text("\(label):")
                .foregroundStyle(.secondary)
            Spacer()
            Text(value.isEmpty ? "—" : value)
                .font(.body.weight(.semibold))
        }
        .font(.body)
    }
}
