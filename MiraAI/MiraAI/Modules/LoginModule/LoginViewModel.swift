//
//  LoginViewModel.swift
//  MiraAI
//
//  Created by Gautam on 20/09/25.
//

import Foundation

@MainActor
final class LoginViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var token = ""
    @Published var errorMessage: String?
    @Published var email: String?
//    @Published var emailExists: Bool = false
    @Published var loginMessage: String?
    @Published var saveOTPMessage: String?
    @Published var isLoggedIn: Bool = false
    
    // Step 1: Check Email
    func checkEmail(email: String) async {
        isLoading = true
        errorMessage = nil
        loginMessage = nil

        do {
            let response = try await APIClient.shared.request(
                AuthEndpoint.checkEmail(email: email),
                responseType: CheckEmailResponse.self
            )
            
            // Save response
            self.loginMessage = response.message
            self.email = response.email
            
            // ✅ If checkEmail succeeded, generate random 6-digit OTP
//            let otp = String(format: "%03d", Int.random(in: 0...999))
//            
//            // Call saveOTP with generated OTP
//            await saveOTP(email: email, otp: otp)
            
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    // Step 2: Save OTP (optional)
    func saveOTP(email: String, otp: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await APIClient.shared.request(
                AuthEndpoint.saveOTP(email: email, otp: otp),
                responseType: SaveOTPResponse.self
            )
            self.saveOTPMessage = response.message
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func sendOTP(email: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let response = try await APIClient.shared.request(
                AuthEndpoint.sendOTP(email: email),
                responseType: SendOTPResponse.self
            )
            token = response.token ?? ""
            isLoggedIn = true
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
