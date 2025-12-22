//
//  UserProfileStorage.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 22.12.2025.
//

import Foundation

final class UserProfileStorage : IUserProfileStorage {
    private enum Keys {
        static let firstName = "profile.firstName"
        static let lastName = "profile.lastName"
    }
    
    func loadFirstName() -> String? {
        UserDefaults.standard.string(forKey: Keys.firstName)
    }
    
    func loadLastName() -> String? {
        UserDefaults.standard.string(forKey: Keys.lastName)
    }
    
    func save(firstName: String, lastName: String) {
        UserDefaults.standard.set(firstName, forKey: Keys.firstName)
        UserDefaults.standard.set(lastName, forKey: Keys.lastName)
    }
    
    func clear() {
        UserDefaults.standard.removeObject(forKey: Keys.firstName)
        UserDefaults.standard.removeObject(forKey: Keys.firstName)
    }
}
