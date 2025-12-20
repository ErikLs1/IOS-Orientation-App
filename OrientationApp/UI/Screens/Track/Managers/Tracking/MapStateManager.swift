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
    @Published var position: MapCameraPosition = .automatic
    private var didFocus = false

    func focusOnce(on location: CLLocation) {
        guard !didFocus else { return }
        didFocus = true
        position = .region(.init(
            center: location.coordinate,
            span: .init(latitudeDelta: 0.01, longitudeDelta: 0.01)
        ))
    }
}
