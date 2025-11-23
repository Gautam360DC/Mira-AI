//
//  Endpoints.swift
//  MiraAI
//
//  Created by Gautam on 19/09/25.
//

import Foundation

enum AuthEndpoint {
    case checkEmail(email: String)
    case sendOTP(email: String)
    case saveOTP(email: String, otp: String)
    case verifyOTP(email: String, otp: String)
    case fetchAuthKey
    case initiateCall(sessionId: String, message: String)
    
    var baseURL: String { "https://ai.360degreecloud.in" }
    
    var path: String {
        switch self {
        case .checkEmail: return "/api/check-email"
        case .saveOTP: return "/api/save-otp"
        case .verifyOTP: return "/api/verify-otp"
        case .fetchAuthKey: return "/fetch-authrization-key"
        case .sendOTP(email: let email): return  "/api/send-otp"
        case .initiateCall: return "/api/call"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .fetchAuthKey:
            return .get // ⚠️ Use .post if your backend expects POST
        default:
            return .post
        }
    }
    
    var headers: [String: String] {
        var h: [String: String] = [:]
        switch self {
        case .fetchAuthKey:
            break
        default:
            if let token = AuthTokenStorage.token {
                h["Authorization"] = "Bearer \(token)"
            }
//            try await APIClient.shared.ensureAuthToken()
            h["Content-Type"] = "application/json"
        }
        return h
    }
    
    var body: Data? {
        switch self {
        case .checkEmail(let email):
            return try? JSONSerialization.data(withJSONObject: ["email": email])
        case .saveOTP(let email, let otp):
            return try? JSONSerialization.data(withJSONObject: ["email": email, "otp": otp])
        case .verifyOTP(let email, let otp):
            return try? JSONSerialization.data(withJSONObject: ["email": email, "otp": otp])
        case .fetchAuthKey:
            return nil
        case .sendOTP(email: let email):
            return try? JSONSerialization.data(withJSONObject: ["email": email])
        case .initiateCall(let sessionId, let message):
            return try? JSONSerialization.data(withJSONObject: [
                "sessionId": sessionId,
                "message": message
            ])
        }
    }
}

enum APIError: Error {
    case invalidURL
    case invalidResponse
    case serverError(code: Int)
    case decodingFailed
}

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
}
