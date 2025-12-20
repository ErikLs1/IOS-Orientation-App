//
//  UserLocationProvider.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import CoreLocation
import Combine
import OSLog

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
        AppLog.location.debug("UserLocationManager init, auth: \(self.authorizationStatus.rawValue)")
    }
    // PERMISSIONS
    func requestWhenInUsePermission() {
        AppLog.location.info("requestWhenInUsePermission()")
        manager.requestWhenInUseAuthorization()
    }
    
    func requestAlwaysPermission() {
        AppLog.location.info("requestAlwaysPermission()")
        manager.requestAlwaysAuthorization()
    }
    
    // LOCATION UPDATES
    func startLocationUpdates() {
        AppLog.location.info("startLocationUpdates()")
        isUpdatingLocation = true
        manager.startUpdatingLocation()
    }
    
    func stopLocationUpdates() {
        AppLog.location.info("stopLocationUpdates()")
        isUpdatingLocation = false
        manager.stopUpdatingLocation()
    }
    
    // HEADING UPDATES
    func startHeadingUpdates() {
        AppLog.heading.info("startHeadingUpdates()")
        isUpdatingHeading = true
        manager.startUpdatingHeading()
    }
    
    func stopHeadingUpdates() {
        AppLog.heading.info("stopHeadingUpdates()")
        isUpdatingHeading = false
        manager.stopUpdatingHeading()
    }
    
    // CONFIGURATION
    func setDesiredAccuracy(_ accuracy: CLLocationAccuracy) {
        AppLog.location.debug("setDesiredAccuracy(\(accuracy))")
        manager.desiredAccuracy = accuracy
    }
    
    func setDesiredFilter(_ meters: CLLocationDistance) {
        AppLog.location.debug("setDistanceFilter(\(meters))")
        manager.distanceFilter = meters
    }
    
    // CLLocationManagerDelegates
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        AppLog.location.info("authorization changed: \(self.authorizationStatus.rawValue)")
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let newest = locations.last else { return }
        lastLocation = newest
        print("📍 didUpdateLocations:", newest.coordinate.latitude, newest.coordinate.longitude, "acc:", newest.horizontalAccuracy)
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        lastHeading = newHeading
        AppLog.heading.debug("didUpdateHeading true=\(newHeading.trueHeading, format: .fixed(precision: 1))")
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        AppLog.location.error("didFailWithError: \(error.localizedDescription)")
    }
}

