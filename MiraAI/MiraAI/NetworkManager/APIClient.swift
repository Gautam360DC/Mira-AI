//
//  APIClient.swift
//  MiraAI
//
//  Created by Gautam on 19/09/25.
//

import Foundation

final class APIClient {
    static let shared = APIClient()
    private init() {}
    
    func request<T: Decodable>(_ endpoint: AuthEndpoint, responseType: T.Type) async throws -> T {
        guard let url = URL(string: endpoint.baseURL + endpoint.path) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.allHTTPHeaderFields = endpoint.headers
        request.httpBody = endpoint.body
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(code: httpResponse.statusCode)
        }
        
        // Debug: print raw response
        if let responseString = String(data: data, encoding: .utf8) {
            print("API Response: \(responseString)")
        } else {
            print("API Response: Raw data length \(data.count) bytes")
        }
        
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decodingFailed
        }
    }
    
    func ensureAuthToken() async throws {
        if AuthTokenStorage.token == nil {
            let response = try await APIClient.shared.request(AuthEndpoint.fetchAuthKey, responseType: AuthKeyResponse.self)
            AuthTokenStorage.token = response.encodedKey
        }
    }
}
