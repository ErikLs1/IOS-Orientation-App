//
//  TrackingInfoLiveActivity.swift
//  TrackingInfo
//
//  Created by Erik Lihhats on 06.12.2025.
//
import ActivityKit
import WidgetKit
import SwiftUI
import AppIntents

// Optional: a no-op intent for the "Add WP" button so it renders as a button but does nothing.
struct AddWaypointNoOpIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Add WP"
    
    static var openAppWhenRun: Bool = false
    static var authenticationPolicy: IntentAuthenticationPolicy = .alwaysAllowed
    
    func perform() async throws -> some IntentResult {
        return .result()
    }
}

struct TrackingInfoLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TrackingInfoAttributes.self) { context in
            // LOCK SCREEN / BANNER
            let start = context.state.startDate
            
            VStack(spacing: 12) {
                // TIMER
                Text(start, style: .timer)
                    .font(.system(size: 22, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .transaction { $0.animation = nil }
                
                // ACTIONS / BUTTONS
                HStack(spacing: 12) {
                    // Add CP
                    Button(intent: AddMarkerIntent()) {
                        ActivityActionButtonLabel(
                            icon: "mappin.and.ellipse",
                            title: "Add CP",
                            gradient: LinearGradient(
                                colors: [Color.orange, Color.orange.opacity(0.75)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    }
                    .buttonStyle(.plain)
                    
                    // Add WP
                    Button(intent: AddWaypointNoOpIntent()) {
                        ActivityActionButtonLabel(
                            icon: "mappin.circle",
                            title: "Add WP",
                            gradient: LinearGradient(
                                colors: [Color.gray.opacity(0.6), Color.gray.opacity(0.45)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    }
                    .buttonStyle(.plain)
                    .opacity(0.5)
                }
            }
            .widgetURL(URL(string: "orientationapp://tracking")!)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(.secondarySystemBackground).opacity(0.9),
                                Color(.secondarySystemBackground).opacity(0.7)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )
            )
            .activityBackgroundTint(.clear) // show our custom background
            .activitySystemActionForegroundColor(.white)
            
        } dynamicIsland: { context in
            // DYNAMIC ISLAND
            let start = context.state.startDate
            
            return DynamicIsland {
                // Expanded
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 4) {
                        Image(systemName: "figure.walk")
                    }
                }
                
                DynamicIslandExpandedRegion(.trailing) {
                    Button(intent: AddMarkerIntent()) {
                        Label("CP", systemImage: "mappin.and.ellipse")
                            .labelStyle(.iconOnly)
                    }
                }
                
                // TIMER
                DynamicIslandExpandedRegion(.center) {
                        Text(start, style: .timer)
                            .font(.system(.headline, design: .monospaced))
                }
                
                DynamicIslandExpandedRegion(.bottom) {
                    HStack(spacing: 10) {
                        Button(intent: AddMarkerIntent()) {
                            ActivityIslandButtonLabel(icon: "mappin.and.ellipse", title: "Add CP")
                        }
                        Button(intent: AddWaypointNoOpIntent()) {
                            ActivityIslandButtonLabel(icon: "mappin.circle", title: "Add WP")
                        }
                        .opacity(0.5)
                    }
                    .padding(.top, 2)
                }
                
            } compactLeading: {
                   Image(systemName: "timer")
               } compactTrailing: {
                   Button(intent: AddMarkerIntent()) {
                       Image(systemName: "mappin.and.ellipse")
                   }
               } minimal: {
                   Image(systemName: "timer")
               }
               .keylineTint(Color.orange)
        }
    }
}

// MARK: - UI helpers

private func formattedDistance(_ meters: Double) -> String {
    if meters >= 1000 {
        return String(format: "%.2f km", meters / 1000.0)
    } else {
        return "\(Int(meters)) m"
    }
}

private func shortDistance(_ meters: Double) -> String {
    if meters >= 1000 {
        return String(format: "%.1fkm", meters / 1000.0)
    } else {
        return "\(Int(meters))m"
    }
}

private struct ActivityActionButtonLabel: View {
    let icon: String
    let title: String
    let gradient: LinearGradient
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
            Text(title)
                .font(.system(size: 14, weight: .semibold))
        }
        .foregroundStyle(.white)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(gradient)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(.white.opacity(0.15), lineWidth: 1)
                )
        )
        .contentShape(Rectangle())
    }
}

private struct ActivityIslandButtonLabel: View {
    let icon: String
    let title: String
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
            Text(title)
        }
        .font(.system(size: 13, weight: .semibold))
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule(style: .continuous)
                .fill(Color.secondary.opacity(0.25))
        )
    }
}

// MARK: - Previews

extension TrackingInfoAttributes {
    fileprivate static var preview: TrackingInfoAttributes {
        TrackingInfoAttributes()
    }
}

extension TrackingInfoAttributes.ContentState {
    fileprivate static var runningShort: TrackingInfoAttributes.ContentState {
        TrackingInfoAttributes.ContentState(startDate: Date().addingTimeInterval(-45))
    }
    
    fileprivate static var runningLong: TrackingInfoAttributes.ContentState {
        TrackingInfoAttributes.ContentState(startDate: Date().addingTimeInterval(-3723))
    }
}

#Preview("Lock Screen", as: .content, using: TrackingInfoAttributes.preview) {
    TrackingInfoLiveActivity()
} contentStates: {
    TrackingInfoAttributes.ContentState.runningShort
    TrackingInfoAttributes.ContentState.runningLong
}
