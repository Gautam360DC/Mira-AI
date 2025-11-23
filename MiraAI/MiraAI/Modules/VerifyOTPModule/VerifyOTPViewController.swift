//
//  VerifyOTPViewController.swift
//  MiraAI
//
//  Created by Gautam on 22/09/25.
//

import UIKit
import Combine

class VerifyOTPViewController: UIViewController {

    // MARK: - IBOUTLETS
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var loginSuperView: UIView!
    @IBOutlet weak var loginInnerView: UIView!
    @IBOutlet weak var loginTextView: UIView!
    @IBOutlet weak var loginTextViewBottomView: UIView!
    @IBOutlet weak var verifyOTPTitleLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var emailTextfieldSuperView: UIView!
    @IBOutlet weak var verifyButton: UIButton!
    @IBOutlet weak var otpTextField: UITextField!
    @IBOutlet weak var backToLoginButton: UIButton!
    
    
    // MARK: - VARIABLES
    private var viewModel = VerifyOTPViewModel()
    private var cancellables = Set<AnyCancellable>()
    var email: String = ""
    var otp: String = ""
    
    // MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        self.observe()
        self.setupUI()
        self.otpTextField.delegate = self
        self.emailLabel.text = email
        self.navigationController?.isNavigationBarHidden = true
        
    }
    
    // MARK: - IBACTIONS
//    @IBAction func verifyTapped(_ sender: UIButton) {
////        guard let otp = otpTextField.text, !otp.isEmpty else {
//        guard !self.otp.isEmpty else {
//            return
//        }
//        Task {
//            await viewModel.verifyOTP(email: email, otp: otp)
//            let chatVC = ChatViewController()
//            self.navigationController?.pushViewController(chatVC, animated: true)
//            self.navigationController?.setNavigationBarHidden(false, animated: true)
//            return
//        }
//    }
    
    @IBAction func verifyTapped(_ sender: UIButton) {
//        guard !self.otp.isEmpty else { return }
        guard let otp = self.otpTextField.text else { return }
        
        Task {
            await viewModel.verifyOTP(email: email, otp: otp)
            
            // Create ChatViewController
//            let chatVC = ChatViewController()
//            let navController = UINavigationController(rootViewController: chatVC)
//            navController.modalPresentationStyle = .fullScreen
//            
//            // Replace the entire root view controller
//            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
//               let window = windowScene.windows.first {
//                window.rootViewController = navController
//                UIView.transition(with: window,
//                                  duration: 0.3,
//                                  options: .transitionFlipFromRight,
//                                  animations: nil)
//            }
        }
    }
    
    @IBAction func backToLoginAction(_ sender: UIButton) {
        self.pop()
    }
    
    // MARK: - FUNCTIONS
    private func setupUI() {
        self.setupShadow()
        self.setupBorders()
        self.setupCornerRadius()
        self.applyGradient()
        self.setupBGColors()
    }
    
    private func setupCornerRadius() {
        self.loginTextView.layer.cornerRadius = 12
        self.loginTextView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        self.loginTextView.clipsToBounds = true
        self.verifyButton.layer.cornerRadius = 12
        self.verifyButton.clipsToBounds = true
        self.otpTextField.layer.cornerRadius = 6
        self.otpTextField.clipsToBounds = true
    }
    
    private func setupShadow() {
        // Apply shadow with increased spread
        self.loginSuperView.applyShadowWithCornerRadius(
            cornerRadius: 20,
            shadowColor: UIColor.loginTextViewBottomViewBGColor,
            shadowOpacity: 0.6, // Slightly increased for visibility
            shadowOffset: CGSize(width: 0, height: 2),
            shadowRadius: 10, // Increased for wider spread
            borderColor: UIColor.neonCyan,
            borderWidth: 0.5
        )
    }
    
    private func applyGradient() {
        self.loginTextView.applyGradient(
            colors: [
                UIColor(red: 0/255.0, green: 229/255.0, blue: 255/255.0, alpha: 0.2),
                UIColor(red: 0/255.0, green: 229/255.0, blue: 255/255.0, alpha: 0.05)
            ],
            startPoint: CGPoint(x: 0, y: 1),   // Top-left
            endPoint: CGPoint(x: 1, y: 1),     // Bottom-right
            cornerRadius: 0
        )
    }
    
    private func setupBGColors() {
        self.loginTextViewBottomView.backgroundColor = .loginTextViewBottomViewBGColor
    }
    
    private func setupBorders() {
        self.otpTextField.layer.borderWidth = 1.0
        self.otpTextField.layer.borderColor = UIColor.white.cgColor
    }
    
    private func observe() {
            viewModel.$errorMessage
                .sink { [weak self] msg in
                    if let msg {
                        DispatchQueue.main.async {
                            self?.showAlert(title: "Alert", message: msg, okTitle: "Ok")
                        }
                    }
                }
                .store(in: &cancellables)
            
            viewModel.$successMessage
                .sink { [weak self] msg in
                    if let msg {
                        
                    }
                }
                .store(in: &cancellables)
            
            viewModel.$isVerified
                .sink { [weak self] verified in
                    if verified {
                        self?.goToChatViewVC()
                    }
                }
                .store(in: &cancellables)
        }
    
    private func goToChatViewVC() {
        let chatVC = ChatViewController()
        let navController = UINavigationController(rootViewController: chatVC)
        navController.modalPresentationStyle = .fullScreen
        
        // Replace the entire root view controller
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController = navController
            UIView.transition(with: window,
                              duration: 0.3,
                              options: .transitionFlipFromRight,
                              animations: nil)
        }
    }
}

// MARK: - UITextFieldDelegate
extension VerifyOTPViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        // Assign the text field's value or perform an action here
        let enteredText = textField.text
        print("User entered: \(enteredText ?? "")") // Example: print the text
        
        // Dismiss the keyboard
        textField.resignFirstResponder()
        
        // Return true to allow the text field to process the return key press
        return true
    }
}
