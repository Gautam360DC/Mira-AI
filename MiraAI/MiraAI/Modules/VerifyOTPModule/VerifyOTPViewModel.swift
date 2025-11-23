//
//  VerifyOTPViewModel.swift
//  MiraAI
//
//  Created by Gautam on 22/09/25.
//

import Foundation
@MainActor

final class VerifyOTPViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isVerified = false
    @Published var successMessage: String?
    @Published var token: String?
    
    func verifyOTP(email: String, otp: String) async {
        isLoading = true
        errorMessage = nil
        successMessage = nil
        isVerified = false
        
        do {
            let response = try await APIClient.shared.request(
                AuthEndpoint.verifyOTP(email: email, otp: otp),
                responseType: VerifyOTPResponse.self
            )
            
            if response.success ?? true {
                // ✅ Verification success
                isVerified = true
                successMessage = response.message
                token = response.token  // assuming API sends token after OTP verify
                
                // Persist token if needed
                if let token = token {
                    UserDefaults.standard.set(token, forKey: "authToken")
                }
                
                try await APIClient.shared.ensureAuthToken()
                        
            } else {
                // ❌ Verification failed
                isVerified = false
                errorMessage = response.message
            }
            
        } catch {
            isVerified = false
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}

