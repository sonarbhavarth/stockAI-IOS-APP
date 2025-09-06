//
//  ContentView.swift
//  stock
//
//  Created by bhavarth on 02/09/25.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @StateObject private var coreDataService = CoreDataService()
    @StateObject private var authManager = AuthenticationManager()
    
    var body: some View {
        Group {
            if authManager.needsPasswordReset {
                PasswordResetView(authManager: authManager)
            } else if authManager.isAuthenticated {
                TabView(selection: $selectedTab) {
                    USStocksView()
                        .tabItem {
                            Image(systemName: selectedTab == 0 ? "dollarsign.circle.fill" : "dollarsign.circle")
                            Text("US Markets")
                        }
                        .tag(0)
                    
                    IndianStocksView()
                        .tabItem {
                            Image(systemName: selectedTab == 1 ? "indianrupeesign.circle.fill" : "indianrupeesign.circle")
                            Text("Indian Markets")
                        }
                        .tag(1)
                    
                    WatchlistView()
                        .tabItem {
                            Image(systemName: selectedTab == 2 ? "heart.fill" : "heart")
                            Text("Watchlist")
                        }
                        .tag(2)
                    
                    PortfolioView()
                        .tabItem {
                            Image(systemName: selectedTab == 3 ? "briefcase.fill" : "briefcase")
                            Text("Portfolio")
                        }
                        .tag(3)
                    
                    ProfileView()
                        .tabItem {
                            Image(systemName: selectedTab == 4 ? "person.fill" : "person")
                            Text("Profile")
                        }
                        .tag(4)
                    
                    if authManager.isAdmin {
                        AdminView()
                            .tabItem {
                                Image(systemName: selectedTab == 5 ? "gear.circle.fill" : "gear.circle")
                                Text("Admin")
                            }
                            .tag(5)
                    }
                }
                .accentColor(.blue)
                .environmentObject(coreDataService)
                .environmentObject(authManager)
            } else {
                AuthenticationView(authManager: authManager)
            }
        }
    }
}

#Preview {
    ContentView()
}
