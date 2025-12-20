//
//  LiveActivityManager.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import Foundation
import Combine
import ActivityKit
import OSLog

final class LiveActivityManager: ObservableObject {
    @Published private(set) var isRunning: Bool = false
    @Published var currentActivity: Activity<TrackingInfoAttributes>?
    
    init() {
        restoreExistingActivity()
    }
    
    func restoreExistingActivity() {
        AppLog.liveActivity.info("restoreExistingActivity() called")
        if let existing = Activity<TrackingInfoAttributes>.activities.first {
            currentActivity = existing
            isRunning = true
        } else {
            currentActivity = nil
            isRunning = false
        }
    }
    
    func startActivity(initialStartTime: Date = .now) {
        AppLog.liveActivity.info("startActivity() called")
        let authInfo = ActivityAuthorizationInfo()
        
        guard authInfo.areActivitiesEnabled else { return }
        
        // Prevent starting twice
        if let existing = Activity<TrackingInfoAttributes>.activities.first {
            currentActivity = existing
            isRunning = true
            return
        }
        
        do {
            let attributes = TrackingInfoAttributes()
            let initialState = TrackingInfoAttributes.ContentState(startDate: initialStartTime)
            
            let activity = try Activity<TrackingInfoAttributes>.request(
                attributes: attributes,
                content: .init(state: initialState, staleDate: nil)
            )
            
            currentActivity = activity
            isRunning = true
        } catch {
            AppLog.liveActivity.error("Failed to start live activity: \(error.localizedDescription)")
        }
    }
    
    func updateActivity() async {
       // TODO: IMPLEMENT LATER IF NEEDED
        AppLog.liveActivity.info("updateActivity() called")
    }
    
    func endActivity(dismissTimeInterval: Double? = nil) {
        AppLog.liveActivity.info("endActivity() called")
        Task {
            guard let activity = currentActivity else { return }
            
            let startTime = activity.content.state.startDate
            let finalState = TrackingInfoAttributes.ContentState(startDate: startTime)
            
            await activity.end(
                ActivityContent(state: finalState, staleDate: nil),
                dismissalPolicy: .immediate
            )
            
            currentActivity = nil
            isRunning = false
        }
    }
}
