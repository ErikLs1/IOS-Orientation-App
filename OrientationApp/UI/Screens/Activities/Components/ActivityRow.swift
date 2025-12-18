//
//  ActivityRow.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import SwiftUI

struct ActivityRow: View {
    let session: ActivitySession
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(session.name)
                    .font(.headline)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .layoutPriority(1) // ✅ title gets space first, badge stays compact
                
                ActivitySyncBadge(state: session.syncState)
                    .layoutPriority(0)
            }
            //            .padding(.vertical, 6)
            
            Text(session.recordedAt.formatted(date: .abbreviated, time: .shortened))
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            Text("\(formatMeters(session.distanceMeters)) • \(formatDuration(session.duration))")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 6)
    }
    
    // TODO: MOVE TO UTILS
    private func formatMeters(_ m: Double) -> String {
        if m >= 1000 { return String(format: "%.2f km", m / 1000.0) }
        return "\(Int(m)) m"
    }
    
    // TODO: MOVE TO UTILS
    private func formatDuration(_ t: TimeInterval) -> String {
        let s = Int(t)
        let h = s / 3600
        let m = (s % 3600) / 60
        let sec = s % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, sec) : String(format: "%d:%02d", m, sec)
    }
}

private struct ActivitySyncBadge: View {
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
        .background(.thinMaterial, in: Capsule())    }
}

#Preview {
    //    ActivityRow()
}
