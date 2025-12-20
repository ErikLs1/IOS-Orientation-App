//
//  TrackingActionOverlay.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 17.12.2025.
//

import SwiftUI

struct TrackingActionOverlay: View {
    let isTracking: Bool
    let elapsed: TimeInterval
    
    // Actions
    let onStartTapped: () -> Void
    let onFinishConfirmed: () -> Void
    let onAddCheckpoint: () -> Void
    let onAddWaypoint: () -> Void
    
    @State private var showFinishConfirm = false
    
    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Text("Time")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(formattedDuration(elapsed))
                    .font(.system(.headline, design: .monospaced))
            }
            .padding(.horizontal, 4)
            .padding(.top, 30)
            
            HStack(spacing: 16) {
                TrackingActionButton(
                    title: isTracking ? "Finish" : "Start",
                    systemImage: isTracking ? "flag.checkered" : "play.fill",
                    tint: isTracking ? .red : Theme.orange
                ) {
                    if isTracking { showFinishConfirm = true }
                    else { onStartTapped() }
                }
                
                TrackingActionButton(
                    title: "Add CP",
                    systemImage: "mappin.and.ellipse",
                    tint: Theme.orange,
                    action: onAddCheckpoint
                )
                
                TrackingActionButton(
                    title: "Add WP",
                    systemImage: "mappin.circle.fill",
                    tint: Theme.orange,
                    action: onAddWaypoint
                )
            }
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 12)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial) // “glass”
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(.white.opacity(0.20), lineWidth: 1)
                )
        )
        .shadow(radius: 16, y: 8)
        .alert("Finish session?", isPresented: $showFinishConfirm) {
            Button("Yes", role: .destructive) { onFinishConfirmed() }
            Button("No", role: .cancel) { }
        } message: {
            Text("Are you sure you want to finish the session?")
        }
    }
    
    // TODO: LATER MOVE TO UTILS
    private func formattedDuration(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds.rounded(.down)))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }
}

