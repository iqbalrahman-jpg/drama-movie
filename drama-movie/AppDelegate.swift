//
//  AppDelegate.swift
//  drama-movie
//
//  Created by Iqbal Rahman on 2026-01-14.
//

import UIKit
import netfox

class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        NFX.sharedInstance().start()
        return true
    }
}
