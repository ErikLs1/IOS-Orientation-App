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
    static var description = IntentDescription("Adds a marker at the current location")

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
