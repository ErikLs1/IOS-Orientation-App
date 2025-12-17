//
//  AddMarkerIntent.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 12.12.2025.
//

import AppIntents
import Foundation

struct AddMarkerIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Add Marker"
    
    
    static var openAppWhenRun: Bool = false
    static var authenticationPolicy: IntentAuthenticationPolicy = .alwaysAllowed

    func perform() async throws -> some IntentResult {

        let notificationName = CFNotificationName("com.mapwithwidget.addMarker" as CFString)

        CFNotificationCenterPostNotification(
            CFNotificationCenterGetDarwinNotifyCenter(),
            notificationName,
            nil,
            nil,
            true
        )

        return .result()
    }
}
