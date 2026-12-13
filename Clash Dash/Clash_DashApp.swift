//
//  Clash_Dash.swift
//  Clash Dash
//
//  Created by Mou Yan on 11/19/24.
//

import SwiftUI

@main
struct Clash_Dash: App {
    @StateObject private var networkMonitor = NetworkMonitor()
    @StateObject private var bindingManager = WiFiBindingManager()
    
    var body: some Scene {
        WindowGroup {
            AdaptiveContentView()
                .environmentObject(networkMonitor)
                .environmentObject(bindingManager)
        }
    }
}
