//
//  TrackingSessionManager.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import Foundation
import CoreLocation
import CoreFoundation
import Combine

final class TrackingSessionManager: ObservableObject {
    
    @Published private(set) var isTracking: Bool = false
    @Published private(set) var sessionId: UUID?
    @Published private(set) var sessionName: String = "New Session"
    
    @Published private(set) var track: [CLLocation] = []
    @Published private(set) var checkpoints: [CLLocation] = []
    @Published private(set) var waypoint: CLLocation?
    
    @Published private(set) var stats: TrackingStats = .empty
    
    // Optional: callback when live activity intent requests a marker
    var onMarkerRequestedFromLiveActivity: (() -> Void)?
    
    
    func startSession(name: String? = nil) {
        
    }
}
