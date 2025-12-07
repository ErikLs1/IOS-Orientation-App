//
//  TrackingControlsSheet.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI

struct TrackingControlsSheet: View {
    enum Detent { case compact, expanded }

    @Binding var detent: Detent
    @Binding var isTracking: Bool

    let onStart: () -> Void
    let onFinish: () -> Void
    let onAddCheckpoint: () -> Void
    let onAddWaypoint: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            // “handle” + expand/collapse
            Capsule()
                .fill(.secondary.opacity(0.55))
                .frame(width: 44, height: 5)
                .padding(.top, 10)
                .onTapGesture {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.9)) {
                        detent = (detent == .expanded) ? .compact : .expanded
                    }
                }

            if detent == .expanded {
                Text("Tracking controls")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 4)
            }

            HStack(spacing: 16) {
                ControlCircleButton(
                    title: isTracking ? "Finish" : "Start",
                    systemImage: isTracking ? "flag.checkered" : "play.fill",
                    tint: isTracking ? .red : Theme.orange
                ) {
                    isTracking ? onFinish() : onStart()
                }

                ControlCircleButton(
                    title: "Add CP",
                    systemImage: "mappin.and.ellipse",
                    tint: Theme.orange
                ) {
                    onAddCheckpoint()
                }

                ControlCircleButton(
                    title: "Add WP",
                    systemImage: "mappin.circle.fill",
                    tint: Theme.orange
                ) {
                    onAddWaypoint()
                }
            }

            if detent == .expanded {
                Text("Start/Finish • Checkpoint (CP) • Waypoint (WP)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 4)
                    .padding(.bottom, 6)
            } else {
                // compact spacer so it still feels like a “sheet”
                Spacer().frame(height: 6)
            }
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 12)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial)
        )
        .shadow(radius: 16, y: 8)
        .accessibilityElement(children: .contain)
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
    TrackingControlsSheet(
        detent: .constant(.expanded),
        isTracking: .constant(false),
        onStart: {},
        onFinish: {},
        onAddCheckpoint: {},
        onAddWaypoint: {}
    )
    .padding()
}
