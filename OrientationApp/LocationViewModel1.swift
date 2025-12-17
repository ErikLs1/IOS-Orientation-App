//
//  LocationViewModel.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 06.12.2025.
//

import Foundation
import CoreLocation
import Combine

class LocationViewModel : NSObject, ObservableObject, CLLocationManagerDelegate
{
    static let shared = LocationViewModel()

    @Published var authorizationStatus: CLAuthorizationStatus
    @Published var lastLocation: CLLocation?
    @Published var distance: Double = 0
    @Published var track: [CLLocation] = []
    @Published var markers: [CLLocation] = []
    @Published var isTracking: Bool = false

    var locationDataUpdateCallback: ((_: Double) -> Void)? = nil

    private let locationManager: CLLocationManager
    override init() {
        locationManager = CLLocationManager()
        locationManager.allowsBackgroundLocationUpdates = true

        authorizationStatus = locationManager.authorizationStatus

        super.init()

        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest

        setupMarkerNotificationObserver()
    }

    private func setupMarkerNotificationObserver() {
        let notificationName = CFNotificationName("com.mapwithwidget.addMarker" as CFString)
        CFNotificationCenterAddObserver(
            CFNotificationCenterGetDarwinNotifyCenter(),
            Unmanaged.passUnretained(self).toOpaque(),
            { _, observer, _, _, _ in
                guard let observer = observer else { return }
                let viewModel = Unmanaged<LocationViewModel>.fromOpaque(observer).takeUnretainedValue()
                DispatchQueue.main.async {
                    viewModel.addMarker(force: true)
                }
            },
            notificationName.rawValue,
            nil,
            .deliverImmediately
        )
    }

    deinit {
        CFNotificationCenterRemoveEveryObserver(
            CFNotificationCenterGetDarwinNotifyCenter(),
            Unmanaged.passUnretained(self).toOpaque()
        )
        stopLocationUpdates()
    }
    
    func requestPermission() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        if authorizationStatus == .authorizedAlways || authorizationStatus == .authorizedWhenInUse {
            startLocationUpdates()
        }
    }

    private func startLocationUpdates() {
        // Prevent duplicate starts
        if CLLocationManager.locationServicesEnabled() {
            locationManager.startUpdatingLocation()
        }
    }

    private func stopLocationUpdates() {
        locationManager.stopUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        for location in locations {
            if lastLocation == nil {
                lastLocation = location
                track.append(location)
                continue
            }
            if let last = lastLocation {
                distance += location.distance(from: last)
            }
            lastLocation = location
            track.append(location)
        }
        
        if let locationDataUpdateCallback = locationDataUpdateCallback {
            locationDataUpdateCallback(distance)
        }
    }

    // MARK: - Markers

    /// Adds a checkpoint/marker at the user's current location (lastLocation).
    /// If no location is available yet, this is a no-op.
    func addMarker(force: Bool = false) {
        guard let current = lastLocation else {
            return
        }
        if !force, let last = markers.last {
            let sameCoord = last.coordinate.latitude == current.coordinate.latitude &&
                            last.coordinate.longitude == current.coordinate.longitude
            let sameTime = abs(last.timestamp.timeIntervalSince1970 - current.timestamp.timeIntervalSince1970) < 0.5
            if sameCoord && sameTime { return }
        }
        markers.append(current)
    }
}
