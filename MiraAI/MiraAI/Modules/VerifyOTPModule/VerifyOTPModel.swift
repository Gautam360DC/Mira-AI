//
//  VerifyOTPModel.swift
//  MiraAI
//
//  Created by Gautam on 22/09/25.
//

import Foundation

struct VerifyOTPResponse: Decodable {
    let success: Bool?
    let message: String?
    let token: String?   // optional, depends on API response
}
