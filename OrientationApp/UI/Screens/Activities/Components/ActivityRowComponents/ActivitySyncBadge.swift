//
//  ActivitySyncBadge.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import SwiftUI


struct ActivitySyncBadge: View {
    let state: SyncState
    
    var body: some View {
        Group {
            switch state {
            case .notSynced:
                Label("Not synced", systemImage: "icloud.slash")
            case .syncing:
                HStack(spacing: 6) {
                    ProgressView().controlSize(.small)
                    Text("Syncing")
                }
            case .synced:
                Label("Synced", systemImage: "checkmark.icloud")
            case .failed:
                Label("Failed", systemImage: "exclamationmark.icloud")
            }
        }
        .font(.caption2)
        .lineLimit(1)
        .foregroundStyle(.secondary)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(.thinMaterial, in: Capsule())
    }
}

#Preview {
//    ActivitySyncBadge()
}
