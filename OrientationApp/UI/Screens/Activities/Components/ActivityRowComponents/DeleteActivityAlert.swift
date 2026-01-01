//
//  DeleteActivityAlert.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import SwiftUI

extension View {
    func deleteActivityAlert(
        candidate: Binding<ActivitySession?>,
        onConfirmDelete: @escaping (ActivitySession) -> Void
    ) -> some View {
        alert(
            L10n.Activities.DeleteAlert.title,
            isPresented: Binding(
                get: { candidate.wrappedValue != nil },
                set: { if !$0 { candidate.wrappedValue = nil } }
            )
        ) {
            Button(L10n.Common.delete, role: .destructive) {
                if let session = candidate.wrappedValue {
                    onConfirmDelete(session)
                }
                candidate.wrappedValue = nil
            }
            Button(L10n.Common.cancel, role: .cancel) {
                candidate.wrappedValue = nil
            }
        } message: {
            Text(candidate.wrappedValue?.name ?? "")
        }
    }
}
