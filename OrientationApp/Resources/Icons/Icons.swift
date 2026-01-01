//
//  Icons.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 01.01.2026.
//

enum Icons {
    enum Navigation {
        static let chevronRight = "chevron.right"
        static let chevronLeft = "chevron.left"
    }
    
    enum Actions {
        static let more = "ellipsis"
        static let edit = "pencil"
        static let sync = "arrow.triangle.2.circlepath"
        static let export = "square.and.arrow.up"
        static let delete = "trash"
    }
    
    enum Tabs {
        static let home = "house.fill"
        static let activities = "list.bullet.rectangle"
        static let track = "location.fill.viewfinder"
        static let you = "person.fill"
    }
    
    
    enum Auth {
        static let email = "envelope.fill"
        static let person = "person.fill"
        static let password = "lock.fill"
        static let headerLogin = "location.fill.viewfinder"
        static let headerRegister = "person.crop.circle.badge.plus"
        static let eyeSlash = "eye.slash"
        static let eye = "eye"
    }
    
    enum Activities {
        enum SyncState {
            static let notSynced = "icloud.slash"
            static let syncing = "arrow.triangle.2.circlepath"
            static let synced = "checkmark.icloud"
            static let failed = "exclamationmark.icloud"
        }
        
        enum Map {
            static let start = "play.fill"
            static let finish = "stop.fill"
            static let checkpoint = "flag.fill"
            static let waypoint = "mappin.circle.fill"
        }
    }
}
