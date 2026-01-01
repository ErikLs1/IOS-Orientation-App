//
//  ActivityRowMenu.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import SwiftUI

struct ActivityRowMenu: View {
    let syncState: SyncState
    let onEdit: () -> Void
    let onSync: () -> Void
    let onDelete: () -> Void
    let onExport: () -> Void
    
    var body: some View {
        Menu {
            // EDIT BUTTON
            Button(
                L10n.Common.edit,
                systemImage: Icons.Actions.edit,
                action: onEdit
            )
            
            // SYNC BUTTON
            Button(
                syncState == .syncing ? L10n.Activities.Menu.syncing : L10n.Activities.Menu.sync,
                systemImage: Icons.Actions.sync,
                action: onSync
            )
            .disabled(syncState == .syncing)
            
            // EXPORT BUTTON
            Button(
                L10n.Activities.Menu.exportGpx,
                systemImage: Icons.Actions.export,
                action: onExport
            )
            
            Divider()
            
            // DELETE BUTTON
            Button(
                L10n.Common.delete,
                systemImage: Icons.Actions.delete,
                role: .destructive, action: onDelete
            )
        } label: {
            Image(systemName: Icons.Actions.more)
                .font(.system(size: 18, weight: .semibold))
                .frame(width: 36, height: 36)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
    }
}
