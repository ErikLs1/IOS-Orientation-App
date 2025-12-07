//
//  TrackingControlsSheet.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI

struct TrackingControlsSheet: View {
    @Binding var isTracking: Bool
    let elapsed: TimeInterval
    
    let onStart: () -> Void
    let onFinish: () -> Void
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
                ControlCircleButton(
                    title: isTracking ? "Finish" : "Start",
                    systemImage: isTracking ? "flag.checkered" : "play.fill",
                    tint: isTracking ? .red : Theme.orange
                ) {
                    if isTracking {
                        showFinishConfirm = true
                    } else {
                        isTracking = true
                        onStart()
                    }
                }
                
                ControlCircleButton(
                    title: "Add CP",
                    systemImage: "mappin.and.ellipse",
                    tint: Theme.orange,
                    action: onAddCheckpoint
                )
                
                ControlCircleButton(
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
                .fill(.ultraThinMaterial)
        )
        .shadow(radius: 16, y: 8)
        .alert("Finish session?", isPresented: $showFinishConfirm) {
            Button("Yes", role: .destructive) {
                isTracking = false
                onFinish()
            }
            Button("No", role: .cancel) { }
        } message: {
            Text("Are you sure you want to finish the session?")
        }
    }
    
    private func formattedDuration(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds.rounded(.down)))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }
}


private struct ControlCircleButton: View {
    let title: String
    let systemImage: String
    let tint: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 54, height: 54)
                    .background(tint, in: Circle())
                
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}

#Preview {
}
