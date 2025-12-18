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

enum ActivityType: String, CaseIterable, Identifiable {
    case orienteering
    case running
    case walking
    case cycling
    case hiking

    var id: Self { self }

    var title: String {
        switch self {
        case .orienteering: return "Orienteering"
        case .running:      return "Running"
        case .walking:      return "Walking"
        case .cycling:      return "Cycling"
        case .hiking:       return "Hiking"
        }
    }

    var icon: String {
        switch self {
        case .orienteering: return "map"
        case .running:      return "figure.run"
        case .walking:      return "figure.walk"
        case .cycling:      return "bicycle"
        case .hiking:       return "figure.hiking"
        }
    }
}


struct SessionSetupSheet: View {
    @Binding var sessionName: String
    @Binding var activity: ActivityType

    let onCancel: () -> Void
    let onStart: () -> Void

    @FocusState private var nameFocused: Bool

    var body: some View {
        VStack(spacing: 14) {
            Capsule()
                .fill(.secondary.opacity(0.35))
                .frame(width: 44, height: 5)
                .padding(.top, 8)

            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("New Session")
                        .font(.title3.weight(.semibold))
                    Text("Name it and choose an activity.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            // Session name
            HStack(spacing: 12) {
                Image(systemName: "pencil.line")
                    .foregroundStyle(.secondary)
                    .frame(width: 22)

                TextField("Session name", text: $sessionName)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .focused($nameFocused)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(.thinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(.white.opacity(0.18), lineWidth: 1)
                    )
            )

            // Activity dropdown (text only when closed)
            HStack(spacing: 12) {
                Image(systemName: activity.icon)
                    .foregroundStyle(.secondary)
                    .frame(width: 22)

                Menu {
                    ForEach(ActivityType.allCases) { type in
                        Button {
                            withAnimation(.snappy) { activity = type }
                        } label: {
                            HStack {
                                Label(type.title, systemImage: type.icon) // icon only in menu
                                Spacer()
                                if type == activity {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    HStack {
                        Text(activity.title)            // <- text only when closed
                            .foregroundStyle(.primary)
                        Spacer()
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                    .contentShape(Rectangle())
                }

                // (Optional) Makes the tap target feel nicer
                .buttonStyle(.plain)

                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(.thinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(.white.opacity(0.18), lineWidth: 1)
                    )
            )


            // Actions
            HStack(spacing: 12) {
                Button("Cancel", action: onCancel)
                    .buttonStyle(.bordered)

                Button {
                    onStart()
                } label: {
                    Label("Start", systemImage: "play.fill")
                }
                .buttonStyle(.borderedProminent)
                .disabled(sessionName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.top, 4)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        .onAppear { DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { nameFocused = true } }
        .presentationDetents([.height(320)])
        .presentationDragIndicator(.visible)
    }
}

