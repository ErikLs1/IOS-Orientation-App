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
        HStack(spacing: 6) {
            if state == .syncing {
                ProgressView().controlSize(.small)
            } else {
                Image(systemName: state.systemImage)
            }

            Text(state.title)
        }
        .font(.caption2.weight(.semibold))
        .lineLimit(1)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .foregroundStyle(state.textColor)
        .background(state.tint, in: Capsule())
    }
}

