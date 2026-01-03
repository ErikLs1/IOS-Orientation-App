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
            
            Text("\(DistanceUtils.formatDistance(session.distanceMeters)) • \(DurationUtils.formatDurationShort(session.duration))")
                .font(.footnote)
                .foregroundStyle(.secondary)
            
            ActivitySyncBadge(state: session.syncState)
                .layoutPriority(0)
                .padding(.top, 10)
        }
        .padding(.vertical, 6)
    }
}
