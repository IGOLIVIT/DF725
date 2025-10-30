//
//  ContentView.swift
//  DF725
//
//  Created by IGOR on 29/10/2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var userData = UserData()
    
    var body: some View {
        Group {
            if !userData.hasSeenOnboarding {
                OnboardingView(isComplete: $userData.hasSeenOnboarding)
            } else {
                MainTabView()
            }
        }
        .environmentObject(userData)
    }
}

#Preview {
    ContentView()
}
