//
//  L10n.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 23.12.2025.
//

import Foundation
import SwiftUI

enum L10n {
    enum Auth {
        enum Field {
            static let firstName: LocalizedStringKey = "auth.field.firstName"
            static let lastName: LocalizedStringKey = "auth.field.lastName"
            static let email: LocalizedStringKey = "auth.field.email"
            static let password: LocalizedStringKey = "auth.field.password"
            static let confirmPaswword: LocalizedStringKey = "auth.field.confirmPaswword"
        }
        
        enum Login {
            static let welcomeBackHeading: LocalizedStringKey = "auth.login.welcomeBackHeading"
            static let signInButton: LocalizedStringKey = "auth.login.signInButton"
            static let createAccountLink: LocalizedStringKey = "auth.login.createAccountLink"
        }
        
        enum Register {
            static let createAccountTitle: LocalizedStringKey = "auth.register.createAccountTitle"
            static let createAccountButton: LocalizedStringKey = "auth.register.createAccountButton"
            static let signInLink: LocalizedStringKey = "auth.register.signInLink"
        }
    }
}
