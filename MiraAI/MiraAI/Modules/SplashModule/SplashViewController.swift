//
//  SplashViewController.swift
//  MiraAI
//
//  Created by Gautam on 21/11/25.
//


import UIKit

class SplashViewController: UIViewController {

    private var timer: Timer?
    private let splashDuration: TimeInterval = 2.0 // change to 120.0 for 2 mins (not recommended)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white // match LaunchScreen background

        // Add your launch image/logo — match LaunchScreen.storyboard appearance
        let logo = UIImageView(image: UIImage(named: "logo4"))
        logo.contentMode = .scaleAspectFit
        logo.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(logo)
        NSLayoutConstraint.activate([
            logo.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logo.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            logo.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.6)
        ])
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        // Start timer to dismiss splash
        timer = Timer.scheduledTimer(timeInterval: splashDuration, target: self, selector: #selector(dismissSplash), userInfo: nil, repeats: false)
    }

    @objc private func dismissSplash() {
        timer?.invalidate()

        // Decide which root to show based on AuthTokenStorage.token
        let rootVC: UIViewController
        if AuthTokenStorage.token == nil {
            // Show Login screen wrapped in nav controller
            let loginVC = AppStoryboard.main.viewController(LoginViewController.self)
            let nav = UINavigationController(rootViewController: loginVC)
            rootVC = nav
        } else {
            // Show Main screen (Chat or Home) wrapped in nav controller
            let chatVC = ChatViewController()
            let nav = UINavigationController(rootViewController: chatVC)
            rootVC = nav
        }

        // Transition to selected root controller
        replaceRootViewController(with: rootVC, animated: true)
    }

    deinit {
        timer?.invalidate()
    }

    // Helper: safely replace the app window root view controller with optional cross-dissolve animation
    private func replaceRootViewController(with vc: UIViewController, animated: Bool = true) {
        // Try SceneDelegate window first (iOS 13+)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let sceneDelegate = windowScene.delegate as? AppDelegate,
           let window = sceneDelegate.window {
            window.rootViewController = vc
            if animated {
                UIView.transition(with: window, duration: 0.35, options: .transitionCrossDissolve, animations: nil)
            }
            window.makeKeyAndVisible()
            return
        }

        // Fallback: use key window (for older apps)
        if let window = UIApplication.shared.windows.first {
            window.rootViewController = vc
            if animated {
                UIView.transition(with: window, duration: 0.35, options: .transitionCrossDissolve, animations: nil)
            }
            window.makeKeyAndVisible()
            return
        }

        // Last resort: present modally from top-most controller
        if let top = UIApplication.topViewController() {
            top.present(vc, animated: true, completion: nil)
        }
    }
}

// Small helper to find top view controller (optional)
extension UIApplication {
    static func topViewController(base: UIViewController? = UIApplication.shared.windows.first?.rootViewController) -> UIViewController? {
        if let nav = base as? UINavigationController {
            return topViewController(base: nav.visibleViewController)
        }
        if let tab = base as? UITabBarController {
            if let selected = tab.selectedViewController {
                return topViewController(base: selected)
            }
        }
        if let presented = base?.presentedViewController {
            return topViewController(base: presented)
        }
        return base
    }
}

