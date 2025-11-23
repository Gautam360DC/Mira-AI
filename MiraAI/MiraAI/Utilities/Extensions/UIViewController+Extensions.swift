//
//  UIViewController+Extensions.swift
//  MiraAI
//
//  Created by Gautam on 19/09/25.
//

import Foundation
import UIKit

enum AppStoryboard: String {
    case main = "Main"
    case login = "Login"
    case otp = "OTP"
    case forgot = "ForgotPassword"
    
    var instance: UIStoryboard {
        return UIStoryboard(name: self.rawValue, bundle: .main)
    }
    
    func viewController<T: UIViewController>(_ type: T.Type) -> T {
        let identifier = String(describing: type)
        guard let vc = instance.instantiateViewController(withIdentifier: identifier) as? T else {
            fatalError("⚠️ Could not instantiate \(identifier) from \(self.rawValue).storyboard")
        }
        return vc
    }
}


extension UIViewController {
    
    /// Pushes a view controller from storyboard
    func push<T: UIViewController>(_ type: T.Type,
                                   from storyboard: AppStoryboard,
                                   configure: ((T) -> Void)? = nil) {
        let vc = storyboard.viewController(type)
        configure?(vc) // pass data if needed
        navigationController?.pushViewController(vc, animated: true)
    }
    
    /// Presents a view controller modally from storyboard
    func presentVC<T: UIViewController>(_ type: T.Type,
                                        from storyboard: AppStoryboard,
                                        configure: ((T) -> Void)? = nil) {
        let vc = storyboard.viewController(type)
        configure?(vc)
        present(vc, animated: true)
    }
}

extension UIViewController {
    
    /// Pop the current view controller
    func pop(animated: Bool = true) {
        navigationController?.popViewController(animated: animated)
    }
    
    /// Pop to root view controller
    func popToRoot(animated: Bool = true) {
        navigationController?.popToRootViewController(animated: animated)
    }
    
    /// Pop to a specific view controller type
    func popToViewController<T: UIViewController>(_ type: T.Type, animated: Bool = true) {
        guard let nav = navigationController else { return }
        for vc in nav.viewControllers {
            if vc is T {
                nav.popToViewController(vc, animated: animated)
                return
            }
        }
    }
}

extension UIViewController {
    func showAlert(title: String,
                   message: String,
                   okTitle: String = "OK") {

        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: okTitle, style: .default))
        self.present(alert, animated: true)
    }

    func showAlertWithActions(title: String,
                              message: String,
                              actions: [UIAlertAction]) {

        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        actions.forEach { alert.addAction($0) }
        self.present(alert, animated: true)
    }
}


