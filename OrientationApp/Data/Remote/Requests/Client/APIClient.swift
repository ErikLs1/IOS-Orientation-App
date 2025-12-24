//
//  APIClient.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 21.12.2025.
//

import Foundation

final class APIClient {
    private let baseURL: URL
    private let session: URLSession
    private let tokenStore: ITokenStore

    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(
        baseURL: URL = ApiConstants.baseURL,
        session: URLSession = .shared,
        tokenStore: ITokenStore = KeychainTokenStore()
    ) {
        self.baseURL = baseURL
        self.session = session
        self.tokenStore = tokenStore

        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .iso8601
        self.encoder = enc

        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        self.decoder = dec
    }
    
    func post<Response: Decodable, Body: Encodable>(
        _ path: String,
        body: Body,
        auth: Bool = false
    ) async throws -> Response {
        let data = try encoder.encode(body)
        let request = try makePostRequest(path: path, body: data, auth: auth)

        let (responseData, http) = try await send(request)

        do {
            return try decoder.decode(Response.self, from: responseData)
        } catch {
            throw APIError.decodingFailed(message: error.localizedDescription)
        }
    }
    
    func postVoid<Body: Encodable>(
        _ path: String,
        body: Body,
        auth: Bool = false
    ) async throws {
        let data = try encoder.encode(body)
        let request = try makePostRequest(path: path, body: data, auth: auth)
        _ = try await send(request)
    }
    
    private func makePostRequest(path: String, body: Data, auth: Bool) throws -> URLRequest {
        guard let url = URL(string: path, relativeTo: baseURL) else {
            throw APIError.invalidURL
        }

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.httpBody = body
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("application/json", forHTTPHeaderField: "Accept")

        if auth {
            guard let token = tokenStore.readToken(), !token.isEmpty else {
                throw APIError.httpError(statusCode: 401, message: "Not authenticated")
            }
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        return req
    }

    private func send(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.requestFailed(message: error.localizedDescription)
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.badResponse
        }
        
        let url = request.url?.absoluteString ?? "<nil url>"
        print("[HTTP] \(request.httpMethod ?? "") \(url) -> \(http.statusCode) bytes=\(data.count)")
        print("[HTTP] response headers:", http.allHeaderFields)

        if let bodyText = String(data: data, encoding: .utf8), !bodyText.isEmpty {
            print("[HTTP] response body:", bodyText)
        } else {
            print("[HTTP] response body: <EMPTY>")
        }

        guard (200...299).contains(http.statusCode) else {
            let bodyText = String(data: data, encoding: .utf8)
            throw APIError.httpError(statusCode: http.statusCode, message: bodyText)
        }

        return (data, http)
    }
}
