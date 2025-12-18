//
//  AppLog.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import Foundation
import OSLog

enum AppLog {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "OrientationApp"
    
    static let location = Logger(subsystem: subsystem, category: "Location")
    static let heading = Logger(subsystem: subsystem, category: "Heading")
}
