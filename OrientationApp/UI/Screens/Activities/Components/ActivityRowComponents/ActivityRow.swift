//
//  ActivityRow.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import SwiftUI

// TODO: MYABE CREATE DEDICATED FILE FORE COMPONENT STYLES
struct ActivityRow: View {
    let session: ActivitySession
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(session.name)
                    .font(.headline)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .layoutPriority(1)
            }
            
            Text(session.recordedAt.formatted(date: .abbreviated, time: .shortened))
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            Text("\(formatMeters(session.distanceMeters)) • \(formatDuration(session.duration))")
                .font(.footnote)
                .foregroundStyle(.secondary)
            
            ActivitySyncBadge(state: session.syncState)
                .layoutPriority(0)
                .padding(.top, 10)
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

#Preview {
    //    ActivityRow()
}
