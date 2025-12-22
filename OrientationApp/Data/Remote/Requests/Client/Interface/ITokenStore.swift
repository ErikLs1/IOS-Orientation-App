//
//  ITokenStore.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 21.12.2025.
//

protocol TokenStore {
    func readToken() -> String?
    func saveToken(_ token: String) throws
    func deleteToken() throws
}
