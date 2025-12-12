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


struct TrackingInfoLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TrackingInfoAttributes.self) { context in
            // Lock screen/banner UI goes here
            HStack {
                Text("Distance: \(context.state.distance, specifier: "%.2f")")
                Spacer()
                Button(intent: AddMarkerIntent()) {
                    Image(systemName: "mappin.and.ellipse")
                }
                .buttonStyle(.bordered)
            }
            .padding()
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Distance")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Button(intent: AddMarkerIntent()) {
                        Image(systemName: "mappin.and.ellipse")
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("\(context.state.distance, specifier: "%.2f") m")
                }
            } compactLeading: {
                Image(systemName: "figure.walk")
            } compactTrailing: {
                Text("\(context.state.distance, specifier: "%.0f")")
            } minimal: {
                Image(systemName: "figure.walk")
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension TrackingInfoAttributes {
    fileprivate static var preview: TrackingInfoAttributes {
        TrackingInfoAttributes(distanceLabel: "distance")
    }
}

extension TrackingInfoAttributes.ContentState {
    fileprivate static var smiley: TrackingInfoAttributes.ContentState {
        TrackingInfoAttributes.ContentState(distance: 10.0)
     }
     
     fileprivate static var starEyes: TrackingInfoAttributes.ContentState {
         TrackingInfoAttributes.ContentState(distance: 20.0)
     }
}

#Preview("Notification", as: .content, using: TrackingInfoAttributes.preview) {
   TrackingInfoLiveActivity()
} contentStates: {
    TrackingInfoAttributes.ContentState.smiley
    TrackingInfoAttributes.ContentState.starEyes
}
