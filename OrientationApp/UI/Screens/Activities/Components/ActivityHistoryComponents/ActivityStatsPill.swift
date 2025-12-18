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
            Text("\(Int(distanceMeters)) m")
            Text("•")
            Text(formatDuration(duration))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: Capsule())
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
//    ActivityStatsPill()
}
