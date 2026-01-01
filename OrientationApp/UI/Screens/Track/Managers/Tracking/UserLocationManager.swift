//
//  UserLocationProvider.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import CoreLocation
import Combine

final class UserLocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published private(set) var lastLocation: CLLocation?
    @Published private(set) var lastHeading: CLHeading?
    
    @Published private(set) var isUpdatingLocation: Bool = false
    @Published private(set) var isUpdatingHeading: Bool = false
    
    private let manager = CLLocationManager()
    
    override init() {
        super.init()
        
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 5
        manager.headingFilter = 5
        
        authorizationStatus = manager.authorizationStatus
    }
    // PERMISSIONS
    func requestWhenInUsePermission() {
        manager.requestWhenInUseAuthorization()
    }
    
    func requestAlwaysPermission() {
        manager.requestAlwaysAuthorization()
    }
    
    // LOCATION UPDATES
    func startLocationUpdates() {
        isUpdatingLocation = true
        manager.startUpdatingLocation()
        manager.pausesLocationUpdatesAutomatically = false
        manager.allowsBackgroundLocationUpdates = true
    }
    
    func stopLocationUpdates() {
        isUpdatingLocation = false
        manager.stopUpdatingLocation()
    }
    
    // HEADING UPDATES
    func startHeadingUpdates() {
        isUpdatingHeading = true
        manager.startUpdatingHeading()
    }
    
    func stopHeadingUpdates() {
        isUpdatingHeading = false
        manager.stopUpdatingHeading()
    }
    
    // CONFIGURATION
    func setDesiredAccuracy(_ accuracy: CLLocationAccuracy) {
        manager.desiredAccuracy = accuracy
    }
    
    func setDesiredFilter(_ meters: CLLocationDistance) {
        manager.distanceFilter = meters
    }
    
    // CLLocationManagerDelegates
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let newest = locations.last else { return }
        lastLocation = newest
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        lastHeading = newHeading
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    }
}

