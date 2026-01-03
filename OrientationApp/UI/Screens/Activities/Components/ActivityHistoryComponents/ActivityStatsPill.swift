//
//  ActivityStatsPill.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import SwiftUI

struct ActivityStatsPill: View {
    let title: String
    let distanceMeters: Double
    let duration: TimeInterval

    var body: some View {
        HStack(spacing: 12) {
            Text(title).font(.subheadline).bold()
            Text("•")
            Text(DistanceUtils.formatDistance(distanceMeters))
            Text("•")
            Text(DurationUtils.formatDurationShort(duration))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: Capsule())
    }
}
