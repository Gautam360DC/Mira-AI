//
//  LoginViewController.swift
//  MiraAI
//
//  Created by Gautam on 19/09/25.
//

import UIKit
import Combine

class LoginViewController: UIViewController {
    // MARK: - IBOUTLETS
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var loginSuperView: UIView!
    @IBOutlet weak var loginInnerView: UIView!
    @IBOutlet weak var loginTextView: UIView!
    @IBOutlet weak var loginTextViewBottomView: UIView!
    @IBOutlet weak var loginTitleLabel: UILabel!
    @IBOutlet weak var loginButton: UIButton!
    @IBOutlet weak var emailTextfieldSuperView: UIView!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var statusView: UIView!
    @IBOutlet weak var statusLabel: UILabel!
    
    // MARK: - VARIABLES
    private var viewModel = LoginViewModel()
    private var cancellables = Set<AnyCancellable>()
    var otp: String = ""
    
    // MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        self.observe()
        self.setupUI()
        self.statusView.isHidden = true
        self.emailTextField.delegate = self
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.statusView.isHidden = true
    }
    
    // MARK: - IBACTIONS
    @IBAction func loginTapped(_ sender: UIButton) {
//        let chatVC = ChatViewController()
//        self.navigationController?.pushViewController(chatVC, animated: true)
//        return
        
        DispatchQueue.main.async {
            sender.showLoading(title: "Logging in...") // show spinner + new title
        }
        Task {
            self.emailTextField.resignFirstResponder()
            try await APIClient.shared.ensureAuthToken()
            await viewModel.checkEmail(email: self.emailTextField.text ?? "")
            
        }
        
        DispatchQueue.main.async {
            sender.hideLoading()
        }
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
        
        self.loginButton.layer.cornerRadius = 12
        self.loginButton.clipsToBounds = true
        
        self.statusView.layer.cornerRadius = 12
        self.statusView.clipsToBounds = true
        
        self.emailTextField.layer.cornerRadius = 6
        self.emailTextField.clipsToBounds = true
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
        self.statusView.layer.borderColor = UIColor.neonCyan.cgColor
        self.statusView.layer.borderWidth = 2.0
        self.statusView.layer.borderColor = UIColor.neonCyan.cgColor
        self.statusView.layer.borderWidth = 2.0
        self.emailTextField.layer.borderWidth = 1.0
        self.emailTextField.layer.borderColor = UIColor.white.cgColor
    }
    
    private func observe() {
        // Handle error messages
        self.viewModel.$errorMessage
            .sink { [weak self] msg in
                if let msg {
                    DispatchQueue.main.async {
                        self?.statusView.isHidden = false
                        self?.statusLabel.text = "❌ \(msg)"
                    }
                }
            }
            .store(in: &cancellables)
        
        // Handle login API response message
        self.viewModel.$email
            .sink { [weak self] msg in
                guard let self = self, let msg else { return }
                DispatchQueue.main.async {
                    self.statusView.isHidden = false
                    self.statusLabel.text = msg
                    Task {
                        let otp = String(format: "%03d", Int.random(in: 0...999))
                        // Call saveOTP with generated OTP
                        self.otp = otp
                        await self.viewModel.saveOTP(email: self.viewModel.email ?? "", otp: otp)
                    }
                }
            }
            .store(in: &cancellables)
        self.viewModel.$saveOTPMessage
            .sink { [weak self] msg in
                guard let self = self, let msg else { return }
                DispatchQueue.main.async {
                    if let saveOTPMessage = self.viewModel.saveOTPMessage {
                        // ✅ Email exists → go to OTP screen
                        let otpVC = AppStoryboard.main.viewController(VerifyOTPViewController.self)
                        otpVC.email = self.emailTextField.text ?? ""
                        otpVC.otp = self.otp
                        self.navigationController?.pushViewController(otpVC, animated: true)
                        //self.push(otpVC., from: .main)
                    } else {
                        // 🚫 Email not found → show signup prompt
                        self.statusLabel.text = "Email not registered. Please sign up."
                    }
                    
                }
            }
            .store(in: &cancellables)
    }
}

// MARK: - UITextFieldDelegate
extension LoginViewController: UITextFieldDelegate {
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
