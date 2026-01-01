//
//  EditActivitySheet.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import SwiftUI

struct EditActivitySheet: View {
    struct Model: Identifiable {
        let id = UUID()
        let sessionId: UUID
        let initialName: String
    }

    @Environment(\.dismiss) private var dismiss
    @State private var name: String

    let sessionId: UUID
    let onSave: (UUID, String) -> Void

    init(model: Model, onSave: @escaping (UUID, String) -> Void) {
        self.sessionId = model.sessionId
        self.onSave = onSave
        _name = State(initialValue: model.initialName)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(L10n.Activities.Edit.sectionTitle) {
                    TextField(L10n.Activities.Edit.namePlaceholder, text: $name)
                }
            }
            .navigationTitle(L10n.Activities.Edit.title)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.Common.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.Common.save) {
                        onSave(sessionId, name)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

// MARK: - Presentation helper

extension View {
    func editActivitySheet(
        model: Binding<EditActivitySheet.Model?>,
        onSave: @escaping (UUID, String) -> Void
    ) -> some View {
        sheet(item: model) { m in
            EditActivitySheet(model: m, onSave: onSave)
                .presentationDetents([.medium])
        }
    }
}

