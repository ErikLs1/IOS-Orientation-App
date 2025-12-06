//
//  LocationViewModel.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 06.12.2025.
//

import Foundation
import CoreLocation
import Combine

class LocationViewModel : NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var authorizationStatus: CLAuthorizationStatus
    @Published var lastLocation: CLLocation?
    @Published var distance: Double = 0
    @Published var track: [CLLocation] = []
    
    var locationDataUpdateCallback: ((_: Double) -> Void)? = nil
    
    private let locationManager: CLLocationManager
    
    override init() {
        locationManager = CLLocationManager()
        locationManager.allowsBackgroundLocationUpdates = true
        
        authorizationStatus = locationManager.authorizationStatus
        
        super.init()
        
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.startUpdatingLocation()
    }
    
    func requestPermission() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        for location in locations {
            if lastLocation == nil {
                lastLocation = location
                track.append(location)
                continue
            }
            distance += location.distance(from: lastLocation!)
            lastLocation = location
            track.append(location)
        }
        
        if let locationDataUpdateCallback = locationDataUpdateCallback {
            locationDataUpdateCallback(distance)
        }
    }
}
