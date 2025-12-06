//
//  TrackingInfoLiveActivity.swift
//  TrackingInfo
//
//  Created by Erik Lihhats on 06.12.2025.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct TrackingInfoLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TrackingInfoAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Distance: \(context.state.distance, specifier: "%.2f")")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.distance, specifier: "%.2f")")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.distance)")
            } minimal: {
                Text("\(context.state.distance)")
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
