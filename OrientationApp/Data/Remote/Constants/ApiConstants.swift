//
//  ApiConstants.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 21.12.2025.
//

import Foundation

enum ApiConstants {

    static let baseURL = URL(string: "https://sportmap.akaver.com")!
    static let apiBasePath = "/api/v1"
    
    enum GET {
    }
    
    enum POST {
        enum Account {
            static let login = "/Account/Login";
            static let register = "/Account/Register";
        }
        enum Session {
            static let create = "/GpsSessions";
        }
    }
}
