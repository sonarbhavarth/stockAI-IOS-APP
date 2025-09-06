//
//  stockApp.swift
//  stock
//
//  Created by bhavarth on 02/09/25.
//

import SwiftUI
import FirebaseCore

@main
struct StockSenseAIApp: App {
    init() {
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
