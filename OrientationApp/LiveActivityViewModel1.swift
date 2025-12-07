//
//  LiveActivityViewModel.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 06.12.2025.
//

import Foundation
import Combine
import ActivityKit

class LiveActivityViewModel: ObservableObject {
    @Published var currentActivity: Activity<TrackingInfoAttributes>?
    
    func startActivity() {
        let authInfo = ActivityAuthorizationInfo()
        if #available(iOS 16.2, *) {
            print("areFrequentUpdatesAllowed:", authInfo.frequentPushesEnabled)
        }
        
        guard authInfo.areActivitiesEnabled else {
            print("Live Activities are disabled for this app/device. Check Settings > Notifications > Your App > Live Activities.")
            return
        }
        
        do {
            let attributes = TrackingInfoAttributes(distanceLabel: "Distance")
            let initialState = TrackingInfoAttributes.ContentState(distance: 10.0)
            
            // Don’t request a push token unless you’ve enabled the Push to Live Activities capability and target iOS 16.2+.
            let activity = try Activity<TrackingInfoAttributes>.request(
                attributes: attributes,
                content: .init(state: initialState, staleDate: nil)
            )
            self.currentActivity = activity
            print("Started live activity id:", activity.id)
        } catch {
            print("Failed to start live activity:", error)
        }
    }
    
    func updateActivity2(alert:Bool) {
        Task {
            guard let activity = currentActivity else {
                print("No current activity to update.")
                return
            }
            
            var alertConfig: AlertConfiguration? = nil
            let contentState = TrackingInfoAttributes.ContentState(distance: 15.0)
            
            if alert {
                alertConfig = AlertConfiguration(title: "Emoji Changed", body: "Open the app to check", sound: .default)
            }
            
            await activity.update(
                ActivityContent(state: contentState, staleDate: Date.now + 15, relevanceScore: alert ? 100 : 50),
                alertConfiguration: alertConfig
            )
        }
    }
    
    func updateActivity(distance: Double) {
        Task {
            guard let activity = currentActivity else {
                print("No current activity to update.")
                return
            }
            
            let contentState = TrackingInfoAttributes.ContentState(distance: distance)
            
            await activity.update(
                ActivityContent(state: contentState, staleDate: Date.now + 15, relevanceScore: 50),
                alertConfiguration: nil
            )
        }
    }
    
    func endActivity(dismissTimeInterval: Double?) {
        Task {
            guard let activity = currentActivity else {
                print("No current activity to end.")
                return
            }
            let finalState = TrackingInfoAttributes.ContentState(distance: 999.99)
            let dismissalPolicy: ActivityUIDismissalPolicy
            if let dismissTimeInterval = dismissTimeInterval {
                dismissalPolicy = dismissTimeInterval <= 0 ? .immediate : .after(.now + dismissTimeInterval)
            } else {
                dismissalPolicy = .default
            }
            
            await activity.end(
                ActivityContent(state: finalState, staleDate: nil),
                dismissalPolicy: dismissalPolicy
            )
            print("Ended live activity id:", activity.id)
        }
    }
}
