//
//  RegisterRequestDto.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 21.12.2025.
//


struct RegisterRequestDto: Codable {
    let email: String
    let password: String
    let firstName: String
    let lastName: String
}
