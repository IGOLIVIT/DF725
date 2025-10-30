//
//  MainTabView.swift
//  DF725
//
//  Created by IGOR on 29/10/2025.
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var userData: UserData
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Dashboard
            DashboardView()
                .environmentObject(userData)
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.fill")
                }
                .tag(0)
            
            // Space Defender
            GameTabView(
                gameType: .spaceDefender,
                icon: "shield.fill",
                title: "Defender",
                color: .orbitPrimary
            )
            .environmentObject(userData)
            .tabItem {
                Label("Defender", systemImage: "shield.fill")
            }
            .tag(1)
            
            // Space Reaction
            GameTabView(
                gameType: .spaceReaction,
                icon: "bolt.fill",
                title: "Reaction",
                color: .cyan
            )
            .environmentObject(userData)
            .tabItem {
                Label("Reaction", systemImage: "bolt.fill")
            }
            .tag(2)
            
            // Orbit Navigator
            GameTabView(
                gameType: .orbitNavigator,
                icon: "arrow.up.forward.circle.fill",
                title: "Navigator",
                color: .purple
            )
            .environmentObject(userData)
            .tabItem {
                Label("Navigator", systemImage: "arrow.up.forward.circle.fill")
            }
            .tag(3)
            
            // Settings
            SettingsView()
                .environmentObject(userData)
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(4)
        }
        .accentColor(.orbitPrimary)
    }
}


