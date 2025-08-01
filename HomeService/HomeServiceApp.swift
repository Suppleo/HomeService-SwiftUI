//
//  HomeServiceApp.swift
//  HomeService
//
//  Created by umtlab03im03 on 18/3/25.
//

import SwiftUI

@main

struct HomeServiceApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    var body: some Scene {
        WindowGroup {
            Login()
        }
    }
}
