//
//  AuthResponseDto.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 21.12.2025.
//

struct AuthResponseDto: Codable, Hashable {
    let token: String
    let status: String?
    let firstName: String?
    let lastName: String?
}
