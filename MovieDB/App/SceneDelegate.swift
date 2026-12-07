//
//  SceneDelegate.swift
//  MovieDB
//
//  Created by Daffashiddiq on 07/12/26.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        let window = UIWindow(windowScene: windowScene)
        
        let isRunningTests = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
        if isRunningTests {
            // Show a blank root while unit tests run, so the app makes no network calls.
            window.rootViewController = UIViewController()
        } else {
            let navigationController = UINavigationController(rootViewController: GenreListRouter.createModule())
            navigationController.navigationBar.prefersLargeTitles = true
            window.rootViewController = navigationController
        }
        window.makeKeyAndVisible()
        self.window = window
    }

}

