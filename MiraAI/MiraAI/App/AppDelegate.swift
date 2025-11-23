/*
//
//  AppDelegate.swift
//  MiraAI
//
//  Created by Gautam on 19/09/25.
//

import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    // MARK: - App Launch
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        
        // Load storyboard
        //        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        
        // Instantiate LoginViewController
        //        let loginVC = storyboard.instantiateViewController(withIdentifier: "LoginViewController") as! LoginViewController
        /*
         let loginVC = AppStoryboard.main.viewController(LoginViewController.self)
         
         // Embed in UINavigationController
         let navController = UINavigationController(rootViewController: loginVC)
         
         // Create window
         window = UIWindow(frame: UIScreen.main.bounds)
         window?.rootViewController = navController
         window?.makeKeyAndVisible()
         
         return true
         */
        
        if AuthTokenStorage.token == nil {
            // Show Login screen
            let loginVC = AppStoryboard.main.viewController(LoginViewController.self)
            
            // Embed in UINavigationController
            let navController = UINavigationController(rootViewController: loginVC)
            
            // Create window
            window = UIWindow(frame: UIScreen.main.bounds)
            window?.rootViewController = navController
            window?.makeKeyAndVisible()
        } else {
            // Show Main screen
            let chatVC = ChatViewController() // or HomeViewController
            let navController = UINavigationController(rootViewController: chatVC) // ✅ Wrap in navigation controller
            window?.rootViewController = navController
        }
        
        window?.makeKeyAndVisible()
        return true
    }

}

*/

//
//  AppDelegate.swift
//  MiraAI
//
//  Created by Gautam on 19/09/25.
//
 
import UIKit
 
@main
class AppDelegate: UIResponder, UIApplicationDelegate {
 
    var window: UIWindow?
 
    // MARK: - App Launch
    func application(
           _ application: UIApplication,
           didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
       ) -> Bool {
 
           // Create window and show splash as initial root
           window = UIWindow(frame: UIScreen.main.bounds)
           let splashVC = SplashViewController()
           window?.rootViewController = splashVC
           window?.makeKeyAndVisible()
 
           return true
       }
 
}
 
