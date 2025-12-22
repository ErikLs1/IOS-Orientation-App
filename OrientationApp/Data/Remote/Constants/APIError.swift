//
//  APIError.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 21.12.2025.
//

import Foundation

enum APIError: LocalizedError, Equatable {
    case invalidURL
    case requestFailed(message: String)
    case badResponse
    case httpError(statusCode: Int, message: String?)
    case decodingFailed(message: String)

    static func requestFailed(_ error: Error) -> APIError {
        .requestFailed(message: error.localizedDescription)
    }

    static func decodingFailed(_ error: Error) -> APIError {
        .decodingFailed(message: error.localizedDescription)
    }

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .requestFailed(let message): return message
        case .badResponse: return "No response from server"
        case .httpError(let statusCode, let message):
            return (message?.isEmpty == false) ? message : "Server error (HTTP \(statusCode))"
        case .decodingFailed: return "Failed to parse server response"
        }
    }
}
