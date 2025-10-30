//
//  MissionHubView.swift
//  DF725
//
//  Created by IGOR on 29/10/2025.
//

import SwiftUI

enum GameType {
    case spaceDefender
    case spaceReaction
    case orbitNavigator
}

struct MissionHubView: View {
    @EnvironmentObject var userData: UserData
    @State private var showDifficultySelection = false
    @State private var pendingGame: GameType? = nil
    @State private var showSettings = false
    @State private var quoteOpacity: Double = 0
    @State private var cardsOffset: CGFloat = 50
    
    var body: some View {
        ZStack {
            AnimatedStarfield()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header with settings button
                    HStack {
                        Spacer()
                        Button(action: {
                            showSettings = true
                        }) {
                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.orbitDark)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                    
                    // Motivational Quote
                    VStack(spacing: 12) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 32))
                            .foregroundColor(.orbitPrimary)
                        
                        Text(MotivationalQuote.daily())
                            .font(.system(size: 20, weight: .medium, design: .rounded))
                            .foregroundColor(.orbitDark)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                            .padding(.horizontal, 32)
                    }
                    .cardStyle()
                    .padding(.horizontal, 24)
                    .opacity(quoteOpacity)
                    
                    // Progress Tracker
                    VStack(spacing: 16) {
                        HStack {
                            Text("Daily Progress")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(.orbitDark)
                            Spacer()
                            Text("\(userData.missionsCompletedToday) / 5")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundColor(.orbitPrimary)
                        }
                        
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.orbitBackground)
                                    .frame(height: 16)
                                
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(
                                        LinearGradient(
                                            gradient: Gradient(colors: [Color.orbitPrimary, Color.orbitPrimary.opacity(0.7)]),
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: min(geometry.size.width * CGFloat(userData.missionsCompletedToday) / 5.0, geometry.size.width), height: 16)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.7), value: userData.missionsCompletedToday)
                            }
                        }
                        .frame(height: 16)
                    }
                    .cardStyle()
                    .padding(.horizontal, 24)
                    .offset(y: cardsOffset)
                    .opacity(quoteOpacity)
                    
                    // Statistics Cards
                    HStack(spacing: 16) {
                        StatCard(
                            icon: "bolt.fill",
                            title: "Energy Crystals",
                            value: "\(userData.totalEnergyCrystals)"
                        )
                        
                        StatCard(
                            icon: "flame.fill",
                            title: "Streak",
                            value: "\(userData.currentStreak)"
                        )
                    }
                    .padding(.horizontal, 24)
                    .offset(y: cardsOffset)
                    .opacity(quoteOpacity)
                    
                    // Missions Completed Card
                    VStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.orbitPrimary)
                        
                        Text("Missions Completed")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.orbitDark.opacity(0.7))
                        
                        Text("\(userData.totalMissionsCompleted)")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(.orbitPrimary)
                    }
                    .cardStyle()
                    .padding(.horizontal, 24)
                    .offset(y: cardsOffset)
                    .opacity(quoteOpacity)
                    
                    // Start Mission Button
                    VStack(spacing: 16) {
                        Text("Choose Your Mission")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(.orbitDark)
                        
                        // Mission Cards
                        MissionCard(
                            icon: "shield.fill",
                            title: "Space Defender",
                            description: "Defend by tapping asteroids",
                            color: .orbitPrimary,
                            action: {
                                pendingGame = .spaceDefender
                                showDifficultySelection = true
                            }
                        )
                        
                        MissionCard(
                            icon: "bolt.fill",
                            title: "Space Reaction",
                            description: "Test your reflexes and speed",
                            color: .cyan,
                            action: {
                                pendingGame = .spaceReaction
                                showDifficultySelection = true
                            }
                        )
                        
                        MissionCard(
                            icon: "arrow.up.forward.circle.fill",
                            title: "Orbit Navigator",
                            description: "Navigate through obstacles",
                            color: .purple,
                            action: {
                                pendingGame = .orbitNavigator
                                showDifficultySelection = true
                            }
                        )
                    }
                    .padding(.horizontal, 24)
                    .offset(y: cardsOffset)
                    .opacity(quoteOpacity)
                    
                    Spacer(minLength: 40)
                }
            }
        }
        .sheet(isPresented: $showDifficultySelection) {
            if let game = pendingGame {
                DifficultySelectionSheet(
                    game: game,
                    userData: userData
                )
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .environmentObject(userData)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                quoteOpacity = 1
                cardsOffset = 0
            }
        }
    }
}

// Make GameType identifiable
extension GameType: Identifiable {
    var id: String {
        switch self {
        case .spaceDefender: return "spaceDefender"
        case .spaceReaction: return "spaceReaction"
        case .orbitNavigator: return "orbitNavigator"
        }
    }
    
    var title: String {
        switch self {
        case .spaceDefender: return "Space Defender"
        case .spaceReaction: return "Space Reaction"
        case .orbitNavigator: return "Orbit Navigator"
        }
    }
    
    var icon: String {
        switch self {
        case .spaceDefender: return "shield.fill"
        case .spaceReaction: return "bolt.fill"
        case .orbitNavigator: return "arrow.up.forward.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .spaceDefender: return .orbitPrimary
        case .spaceReaction: return .cyan
        case .orbitNavigator: return .purple
        }
    }
    
    var description: String {
        switch self {
        case .spaceDefender: return "Tap asteroids before they reach the bottom"
        case .spaceReaction: return "Hit targets quickly to build combos"
        case .orbitNavigator: return "Navigate through obstacles without crashing"
        }
    }
}

struct MissionCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isPressed = false
                action()
            }
        }) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.2))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: icon)
                        .font(.system(size: 28))
                        .foregroundColor(color)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.orbitDark)
                    
                    Text(description)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.orbitDark.opacity(0.7))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(color)
            }
            .padding(20)
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: color.opacity(0.2), radius: 10, x: 0, y: 4)
            .scaleEffect(isPressed ? 0.97 : 1.0)
        }
    }
}

struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundColor(.orbitPrimary)
            
            Text(title)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.orbitDark.opacity(0.7))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            
            Text(value)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(.orbitDark)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .cardStyle()
    }
}

