//
//  DifficultySelectionSheet.swift
//  DF725
//
//  Created by IGOR on 29/10/2025.
//

import SwiftUI

struct DifficultySelectionSheet: View {
    let game: GameType
    let userData: UserData
    
    @Environment(\.dismiss) var dismiss
    @State private var showGame = false
    @State private var selectedDifficulty: DifficultyLevel = .normal
    @State private var cardsOffset: CGFloat = 50
    @State private var opacity: Double = 0
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    gradient: Gradient(colors: [Color.orbitBackground, Color.orbitBackgroundLight]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                // Animated stars
                ForEach(0..<20) { index in
                    Circle()
                        .fill(Color.white)
                        .frame(width: CGFloat.random(in: 1...2), height: CGFloat.random(in: 1...2))
                        .opacity(Double.random(in: 0.3...0.6))
                        .position(
                            x: CGFloat.random(in: 0...UIScreen.main.bounds.width),
                            y: CGFloat.random(in: 0...UIScreen.main.bounds.height)
                        )
                }
                
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(game.color.opacity(0.2))
                                .frame(width: 100, height: 100)
                            
                            Image(systemName: game.icon)
                                .font(.system(size: 50))
                                .foregroundColor(game.color)
                        }
                        
                        Text(game.title)
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.orbitDark)
                        
                        Text("Select Difficulty")
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundColor(.orbitDark.opacity(0.7))
                    }
                    .opacity(opacity)
                    
                    // Difficulty cards
                    VStack(spacing: 16) {
                        ForEach(DifficultyLevel.allCases) { difficulty in
                            SimpleDifficultyCard(
                                difficulty: difficulty,
                                onTap: {
                                    selectedDifficulty = difficulty
                                    showGame = true
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 24)
                    .offset(y: cardsOffset)
                    .opacity(opacity)
                    
                    Spacer()
                }
                .padding(.top, 60)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.orbitDark)
                }
            }
        }
        .fullScreenCover(isPresented: $showGame) {
            GameLauncher(game: game, difficulty: selectedDifficulty, userData: userData)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                opacity = 1
                cardsOffset = 0
            }
        }
    }
}

struct SimpleDifficultyCard: View {
    let difficulty: DifficultyLevel
    let onTap: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isPressed = false
                onTap()
            }
        }) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(difficulty.color.opacity(0.2))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: difficulty.icon)
                        .font(.system(size: 28))
                        .foregroundColor(difficulty.color)
                }
                
                // Text
                VStack(alignment: .leading, spacing: 6) {
                    Text(difficulty.rawValue)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.orbitDark)
                    
                    Text(difficulty.description)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.orbitDark.opacity(0.7))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(difficulty.color)
            }
            .padding(20)
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: difficulty.color.opacity(0.2), radius: 10, x: 0, y: 4)
            .scaleEffect(isPressed ? 0.97 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct GameLauncher: View {
    let game: GameType
    let difficulty: DifficultyLevel
    let userData: UserData
    
    var body: some View {
        switch game {
        case .spaceDefender:
            SpaceDefenderGame(difficulty: difficulty)
                .environmentObject(userData)
        case .spaceReaction:
            SpaceReactionGame(difficulty: difficulty)
                .environmentObject(userData)
        case .orbitNavigator:
            OrbitNavigatorGame(difficulty: difficulty)
                .environmentObject(userData)
        }
    }
}


