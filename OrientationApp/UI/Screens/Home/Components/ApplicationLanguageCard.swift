//
//  ApplicationLanguageCard.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 22.12.2025.
//

import SwiftUI

enum AppLanguage: String, CaseIterable, Identifiable {
    case english
    case estonian
    case russian

    var id: Self { self }

    var title: String {
        switch self {
        case .english: return "English"
        case .estonian: return "Eesti"
        case .russian: return "Русский"
        }
    }

    /// These must match your translations in the String Catalog
    var localeIdentifier: String {
        switch self {
        case .english: return "en"
        case .estonian: return "et"
        case .russian: return "ru"
        }
    }

    var flag: String {
        switch self {
        case .english: return "🇬🇧"
        case .estonian: return "🇪🇪"
        case .russian: return "🇷🇺"
        }
    }
}

struct LanguageCard: View {
    @Binding var selected: AppLanguage

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(.thinMaterial)
                        .frame(width: 44, height: 44)
                        .overlay(Circle().stroke(.white.opacity(0.18), lineWidth: 1))

                    Text(selected.flag)
                        .font(.system(size: 22))
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Language")
                        .font(.headline)
                    Text("Choose app language (UI only)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }

            Divider().opacity(0.6)

            HStack {
                Text("Selected:")
                    .foregroundStyle(.secondary)

                Spacer()

                // Menu dropdown (no flag when closed; only text)
                Menu {
                    ForEach(AppLanguage.allCases) { lang in
                        Button {
                            withAnimation(.snappy) { selected = lang }
                        } label: {
                            HStack {
                                Text("\(lang.flag)  \(lang.title)") // flag shown inside menu
                                Spacer()
                                if lang == selected {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 8) {
                        Text(selected.title) // text only when closed
                            .font(.body.weight(.semibold))
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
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
}
