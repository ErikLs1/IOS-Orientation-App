//
//  ActivityRowMenu.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import SwiftUI

struct ActivityRowMenu: View {
    let onEdit: () -> Void
    let onSync: () -> Void
    let onDelete: () -> Void
    let onExport: () -> Void
    
    var body: some View {
        Menu {
            Button("Edit", systemImage: "pencil", action: onEdit)
            Button("Sync", systemImage: "arrow.triangle.2.circlepath", action: onSync)
            Button("Export GPX", systemImage: "square.and.arrow.up", action: onExport)
            Divider()
            Button("Delete", systemImage: "trash", role: .destructive, action: onDelete)
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 18, weight: .semibold))
                .frame(width: 36, height: 36)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
    }
}

#Preview {
//    ActivityRowMenu()
}
