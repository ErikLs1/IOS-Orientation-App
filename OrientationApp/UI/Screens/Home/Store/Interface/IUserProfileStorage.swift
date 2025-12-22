//
//  IUserProfileStorage.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 22.12.2025.
//

protocol IUserProfileStorage {
    func loadFirstName() -> String?
    func loadLastName() -> String?
    func save(firstName: String, lastName: String)
    func clear()
}
