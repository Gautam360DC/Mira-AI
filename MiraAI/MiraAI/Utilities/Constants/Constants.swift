//
//  Constants.swift
//  MiraAI
//
//  Created by Gautam on 19/09/25.
//

import Foundation

struct AuthTokenStorage {
    private static let key = "bearerToken"
    
    static var token: String? {
        get {
            UserDefaults.standard.string(forKey: key)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: key)
        }
    }
    
    // Optional: clear token
    static func clear() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}
