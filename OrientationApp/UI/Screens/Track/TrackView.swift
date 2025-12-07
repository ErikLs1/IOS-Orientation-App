//
//  TrackView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI
import MapKit
import Combine

struct TrackView: View {
    let onBack: () -> Void

    // Timer UI-state (simple)
    @State private var isRunning = false
    @State private var elapsedSeconds: Int = 0
    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    // Bottom panel
    @State private var isExpanded = false


    var body: some View {
        ZStack(alignment: .topLeading) {
            Map()

            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.title3.weight(.semibold))
                    .padding(12)
            }
            .background(.ultraThinMaterial)
            .clipShape(Circle())
            .padding(.leading, 16)
            .padding(.top, 12)
            .accessibilityLabel("Back")
        }
        .onReceive(ticker) { _ in
            if isRunning { elapsedSeconds += 1 }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            ExpandableControlsPanel(
                isExpanded: $isExpanded,
                isRunning: $isRunning,
                elapsedSeconds: $elapsedSeconds
            )
        }
    }
}

// MARK: - Expandable bottom panel (no sheet, so closing Track works)

struct ExpandableControlsPanel: View {
    @Binding var isExpanded: Bool
    @Binding var isRunning: Bool
    @Binding var elapsedSeconds: Int

    private let collapsedHeight: CGFloat = 110
    private let expandedHeight: CGFloat = 280

    var body: some View {
        VStack(spacing: 12) {

            // Grab handle + expand toggle
            HStack {
                Capsule()
                    .fill(Color.secondary.opacity(0.35))
                    .frame(width: 44, height: 5)
                    .padding(.top, 8)

                Spacer()

                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                        isExpanded.toggle()
                    }
                } label: {
                    Image(systemName: isExpanded ? "chevron.down" : "chevron.up")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                        .padding(.top, 6)
                }
            }
            .padding(.horizontal, 16)

            // Main row (works in collapsed + expanded)
            HStack(spacing: 12) {
                Button {
                    isRunning.toggle()
                } label: {
                    Image(systemName: isRunning ? "pause.fill" : "play.fill")
                        .font(.title2.weight(.semibold))
                        .frame(width: 52, height: 52)
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.orange)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Timer")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Text(format(seconds: elapsedSeconds))
                        .font(.title2.monospacedDigit().bold())
                }

                Spacer()

                Button("Reset") {
                    elapsedSeconds = 0
                    isRunning = false
                }
                .buttonStyle(.bordered)
            }
            .padding(.horizontal, 16)

            if isExpanded {
                Divider().padding(.horizontal, 16)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Controls")
                        .font(.headline)

                    Text("More stuff later (pace, distance, CP/WP buttons).")
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 16)

                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: isExpanded ? expandedHeight : collapsedHeight)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .padding(.horizontal, 12)
        .padding(.bottom, 10)
        .gesture(
            DragGesture(minimumDistance: 12)
                .onEnded { value in
                    // swipe up expands, swipe down collapses
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                        if value.translation.height < -20 { isExpanded = true }
                        if value.translation.height >  20 { isExpanded = false }
                    }
                }
        )
    }

    private func format(seconds: Int) -> String {
        let h = seconds / 3600
        let m = (seconds % 3600) / 60
        let s = seconds % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }
}

#Preview {
//    TrackView()
}
