//
//  L10n.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 23.12.2025.
//

import Foundation
import SwiftUI

enum L10n {
    // COMMON
    enum Common {
        static let cancel: LocalizedStringKey = "common.cancel"
        static let delete: LocalizedStringKey = "common.delete"
        static let save: LocalizedStringKey = "common.save"
        static let edit: LocalizedStringKey = "common.edit"
    }
    
    // TABS
    enum Tabs {
        static let home: LocalizedStringKey = "tabs.home"
        static let activities: LocalizedStringKey = "tabs.activities"
        static let track: LocalizedStringKey = "tabs.track"
        static let you: LocalizedStringKey = "tabs.you"
    }
    
    // AUTHNTICATION PAGE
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
    
    // HOME PAGE
    enum Home {
        static let logoutButton: LocalizedStringKey = "home.logout"

        static let profileTitle: LocalizedStringKey = "home.profile.title"
        static let firstName: LocalizedStringKey = "home.profile.firstName"
        static let lastName: LocalizedStringKey = "home.profile.lastName"

        static let languageTitle: LocalizedStringKey = "home.language.title"
        static let selected: LocalizedStringKey = "home.language.selected"
    }
    
    // ACTIVITES PAGE
    enum Activities {
        static let title: LocalizedStringKey = "activities.title"
        
        enum SyncState {
            static let notSynced: LocalizedStringKey = "activities.syncState.notSynced"
            static let syncing: LocalizedStringKey = "activities.syncState.syncing"
            static let synced: LocalizedStringKey = "activities.syncState.synced"
            static let failed: LocalizedStringKey = "activities.syncState.failed"
        }
        
        enum Menu {
            static let sync: LocalizedStringKey = "activities.menu.sync"
            static let syncing: LocalizedStringKey = "activities.menu.syncing"
            static let exportGpx: LocalizedStringKey = "activities.menu.exportGpx"
        }
    
        enum DeleteAlert {
            static let title: LocalizedStringKey = "activities.deleteAlert.title"
        }
        
        enum Edit {
            static let title: LocalizedStringKey = "activities.edit.title"
            static let sectionTitle: LocalizedStringKey = "activities.edit.sectionTitle"
            static let namePlaceholder: LocalizedStringKey = "activities.edit.namePlaceholder"
        }
        
        enum History {
            static let title: LocalizedStringKey = "activities.history.title"

            static let start: LocalizedStringKey = "activities.history.marker.start"
            static let finish: LocalizedStringKey = "activities.history.marker.finish"
            static let waypoint: LocalizedStringKey = "activities.history.marker.waypoint"

            static func checkpoint(_ number: Int) -> String {
                String.localizedStringWithFormat(
                    NSLocalizedString("activities.history.marker.checkpointFormat", comment: ""),
                    number
                )
            }
        }
    }
    
}
