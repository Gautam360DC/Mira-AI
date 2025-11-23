//
//  LoginResponseModel.swift
//  MiraAI
//
//  Created by Gautam on 20/09/25.
//

import Foundation

struct CheckEmailResponse: Decodable {
    let message: String?
    let email: String?
}

struct SaveOTPResponse: Decodable {
    let email: String
    let message: String
}

struct AuthKeyResponse: Decodable {
    let message: String?
    let encodedKey: String?
}

struct SendOTPResponse: Codable {
    let token: String?
    let userId: String?
}
