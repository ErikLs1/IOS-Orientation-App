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
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("You can't start live activity.")
            return
        }
        
        do {
            let atttribute = TrackingInfoAttributes(distanceLabel: "Distance")
            let initialState = TrackingInfoAttributes.ContentState(distance: 10.0)
            let activity = try Activity<TrackingInfoAttributes>.request(
                attributes: atttribute,
                content: .init(state:initialState , staleDate: nil),
                pushType: .token
            )
            self.currentActivity = activity
        } catch {
            print(error)
        }
    }
    
    func updateActivity2(alert:Bool) {
        Task {
            guard let activity = currentActivity else {
                return
            }
            
            var alertConfig: AlertConfiguration? = nil
            let contentState: TrackingInfoAttributes.ContentState = TrackingInfoAttributes.ContentState(distance: 15.0)
            
            if alert {
                alertConfig = AlertConfiguration(title: "Emoji Changed", body: "Open the app to check", sound: .default)
            }
            
            await activity.update(ActivityContent(state: contentState, staleDate: Date.now + 15, relevanceScore: alert ? 100 : 50), alertConfiguration: alertConfig)
        }
    }
    
    func updateActivity(distance: Double) {
        Task {
            guard let activity = currentActivity else {
                return
            }
            
            let contentState: TrackingInfoAttributes.ContentState = TrackingInfoAttributes.ContentState(distance: distance)
            
            await activity.update(ActivityContent(state: contentState, staleDate: Date.now + 15, relevanceScore: 50), alertConfiguration: nil)
        }
    }
    
    func endActivity(dismissTimeInterval: Double?) {
        Task {
            guard let activity = currentActivity else {
                return
            }
            let finalState = TrackingInfoAttributes.ContentState(distance: 999.99)
            let dismissalPolicy: ActivityUIDismissalPolicy
            if let dismissTimeInterval = dismissTimeInterval {
                if dismissTimeInterval <= 0 {
                    dismissalPolicy = .immediate
                } else {
                    dismissalPolicy = .after(.now + dismissTimeInterval)
                }
            } else {
                dismissalPolicy = .default
            }
            
            await activity.end(ActivityContent(state: finalState, staleDate: nil), dismissalPolicy: dismissalPolicy)
        }
    }
}
