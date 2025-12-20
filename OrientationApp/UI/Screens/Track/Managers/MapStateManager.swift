//
//  MapStateManager.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import Foundation
import MapKit
import CoreLocation
import SwiftUI
import Combine
import OSLog

final class MapStateManager: ObservableObject {
       enum FollowMode: String, CaseIterable {
            case followUser
            case free
        }

        enum OrientationMode: String, CaseIterable {
            case northUp
            case headingUp
            case userChosenUp
        }

        @Published var position: MapCameraPosition = .automatic
        @Published var followMode: FollowMode = .followUser
        @Published var orientationMode: OrientationMode = .northUp

        @Published var didInitialFocus: Bool = false

        func focusOnUserOnce(using location: CLLocation?) {
            AppLog.map.info("focusOnUserOnce() called")
            guard !didInitialFocus else { return }
            didInitialFocus = true

            recenterOnUser(using: location)
        }

        func recenterOnUser(using location: CLLocation?) {
            AppLog.map.info("recenterOnUser() called")
            guard let location else {
                print("🗺️ recenterOnUser: no location yet")
                return
            }

            position = .region(MKCoordinateRegion(
                center: location.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            ))
        }

        func updateForNewLocation(_ location: CLLocation) {
            AppLog.map.info("updateForNewLocation() called")
            // If you want follow behavior:
            guard followMode == .followUser else { return }

            // Later: respect orientationMode, smooth camera, etc.
            position = .region(MKCoordinateRegion(
                center: location.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            ))
        }

        func setFollowMode(_ mode: FollowMode) {
            AppLog.map.info("setFollowMode() called")
            followMode = mode
        }

        func userDidPanOrZoomMap() {
            AppLog.map.info("userDidPanOrZoomMap() called")
            // Call this when you implement gesture detection for map interaction.
            followMode = .free
        }

        func setOrientationMode(_ mode: OrientationMode) {
            AppLog.map.info("setOrientationMode() called")
            orientationMode = mode
        }

        func fitTrack(_ coords: [CLLocationCoordinate2D]) {
            AppLog.map.info("fitTrack() called")
            // Later: compute MKMapRect and set position = .rect(...)
        }
}
