//
//  AppLog.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import OSLog

enum AppLog {
    private static let subsystem = Bundle.main.bundleIdentifier!
    
    static let location = Logger(subsystem: subsystem, category: "Location")
    static let heading = Logger(subsystem: subsystem, category: "Heading")
    static let activity = Logger(subsystem: subsystem, category: "Activity")
    static let tracking = Logger(subsystem: subsystem, category: "Tracking")
    static let map = Logger(subsystem: subsystem, category: "Map")
    static let liveActivity = Logger(subsystem: subsystem, category: "LiveActivity")
    static let swiftData = Logger(subsystem: subsystem, category: "SwiftData")
}

