//
//  GameTabView.swift
//  DF725
//
//  Created by IGOR on 29/10/2025.
//

import SwiftUI

struct GameTabView: View {
    let gameType: GameType
    let icon: String
    let title: String
    let color: Color
    
    @EnvironmentObject var userData: UserData
    @State private var showGame = false
    @State private var selectedDifficulty: DifficultyLevel = .normal
    @State private var opacity: Double = 0
    @State private var cardsOffset: CGFloat = 50
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [Color.orbitBackground, Color.orbitBackgroundLight]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Animated stars
            ForEach(0..<25) { index in
                Circle()
                    .fill(Color.white)
                    .frame(width: CGFloat.random(in: 1...3), height: CGFloat.random(in: 1...3))
                    .opacity(Double.random(in: 0.3...0.7))
                    .position(
                        x: CGFloat.random(in: 0...UIScreen.main.bounds.width),
                        y: CGFloat.random(in: 0...UIScreen.main.bounds.height)
                    )
            }
            
            ScrollView {
                VStack(spacing: 32) {
                    // Game Icon & Title
                    VStack(spacing: 20) {
                        ZStack {
                            Circle()
                                .fill(color.opacity(0.2))
                                .frame(width: 120, height: 120)
                            
                            Image(systemName: icon)
                                .font(.system(size: 60))
                                .foregroundColor(color)
                        }
                        
                        Text(gameType.title)
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(.orbitDark)
                        
                        Text(gameType.description)
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.orbitDark.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                    .opacity(opacity)
                    .padding(.top, 40)
                    
                    // Best Score Card
                    if let bestScore = getBestScore() {
                        VStack(spacing: 12) {
                            HStack {
                                Image(systemName: "trophy.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.yellow)
                                
                                Text("Best Score")
                                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                                    .foregroundColor(.orbitDark)
                                
                                Spacer()
                                
                                Text("\(bestScore)")
                                    .font(.system(size: 32, weight: .bold, design: .rounded))
                                    .foregroundColor(color)
                            }
                        }
                        .cardStyle()
                        .padding(.horizontal, 24)
                        .offset(y: cardsOffset)
                        .opacity(opacity)
                    }
                    
                    // Difficulty Selection
                    VStack(spacing: 16) {
                        Text("Choose Difficulty")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(.orbitDark)
                        
                        ForEach(DifficultyLevel.allCases) { difficulty in
                            DifficultyButton(
                                difficulty: difficulty,
                                isSelected: selectedDifficulty == difficulty,
                                onTap: {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        selectedDifficulty = difficulty
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 24)
                    .offset(y: cardsOffset)
                    .opacity(opacity)
                    
                    // Play Button
                    Button(action: {
                        showGame = true
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 20))
                            Text("Start Game")
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                    .offset(y: cardsOffset)
                    .opacity(opacity)
                    
                    Spacer(minLength: 40)
                }
            }
        }
        .fullScreenCover(isPresented: $showGame) {
            GameLauncher(game: gameType, difficulty: selectedDifficulty, userData: userData)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                opacity = 1
                cardsOffset = 0
            }
        }
    }
    
    private func getBestScore() -> Int? {
        // В будущем можно добавить сохранение лучших результатов
        // Пока возвращаем nil
        return nil
    }
}

struct DifficultyButton: View {
    let difficulty: DifficultyLevel
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(difficulty.color.opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: difficulty.icon)
                        .font(.system(size: 24))
                        .foregroundColor(difficulty.color)
                }
                
                // Text
                VStack(alignment: .leading, spacing: 4) {
                    Text(difficulty.rawValue)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.orbitDark)
                    
                    Text(difficulty.description)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(.orbitDark.opacity(0.7))
                }
                
                Spacer()
                
                // Selection indicator
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(difficulty.color)
                } else {
                    Circle()
                        .strokeBorder(Color.orbitDark.opacity(0.2), lineWidth: 2)
                        .frame(width: 24, height: 24)
                }
            }
            .padding(16)
            .background(isSelected ? difficulty.color.opacity(0.1) : Color.white)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(isSelected ? difficulty.color : Color.clear, lineWidth: 2)
            )
            .shadow(color: difficulty.color.opacity(isSelected ? 0.3 : 0.1), radius: isSelected ? 8 : 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}


