//
//  SceneDelegate.swift
//  PokemonApp
//
//  Created by Rifqi Alfaizi on 05/11/25.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        let window = UIWindow(windowScene: windowScene)
        
        do {
            // Create AuthStore instance
            let authStore = try AuthStore()
            
            // Check if user is already logged in using Couchbase
            let isLoggedIn = try authStore.isLoggedIn()
            
            if isLoggedIn {
                // Show main app
                let rootVC = MainPagerViewController()
                window.rootViewController = rootVC
            } else {
                // Show login screen
                let loginVC = LoginViewController(store: authStore)
                let navController = UINavigationController(rootViewController: loginVC)
                window.rootViewController = navController
            }
            
            window.makeKeyAndVisible()
            self.window = window
        } catch {
            print("Error setting up root view controller: \(error)")
        }
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
    }
}

