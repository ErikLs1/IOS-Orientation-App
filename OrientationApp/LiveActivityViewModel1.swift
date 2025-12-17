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
    
    init() {
        restoreExistingActivity()
    }
    
    
    // look for currently running activities if app was closed and opened again
    func restoreExistingActivity() {
        if let existing = Activity<TrackingInfoAttributes>.activities.first {
            currentActivity = existing
        } else {
            currentActivity = nil
        }
    }
    
    func startActivity(initialStartTime: Date = .now) {
        let authInfo = ActivityAuthorizationInfo()
        guard authInfo.areActivitiesEnabled else { return }
        
        // Prevent starting twice
        if let existing = Activity<TrackingInfoAttributes>.activities.first {
            currentActivity = existing
            return
        }
        
        do {
            let attributes = TrackingInfoAttributes()
            let initialState = TrackingInfoAttributes.ContentState(startDate: initialStartTime)
            
            let activity = try Activity<TrackingInfoAttributes>.request(
                attributes: attributes,
                content: .init(state: initialState, staleDate: nil)
            )
            
            self.currentActivity = activity
        } catch {
            print("Failed to start live activity:", error)
        }
    }
    
    func endActivity(dismissTimeInterval: Double? = nil) {
        Task {
            guard let activity = currentActivity else { return }
            
            let startTime = activity.content.state.startDate
            let finalState = TrackingInfoAttributes.ContentState(
                startDate: startTime,
            )
            
            await activity.end(
                ActivityContent(state: finalState, staleDate: nil),
                dismissalPolicy: .immediate
            )
            
            self.currentActivity = nil
        }
    }
}
