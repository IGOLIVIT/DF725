//
//  DifficultySelectionView.swift
//  DF725
//
//  Created by IGOR on 29/10/2025.
//

import SwiftUI

struct DifficultySelectionView: View {
    let gameTitle: String
    let gameIcon: String
    let gameColor: Color
    let onSelect: (DifficultyLevel) -> Void
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedDifficulty: DifficultyLevel?
    @State private var cardsOffset: CGFloat = 50
    @State private var opacity: Double = 0
    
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
                            .fill(gameColor.opacity(0.2))
                            .frame(width: 100, height: 100)
                        
                        Image(systemName: gameIcon)
                            .font(.system(size: 50))
                            .foregroundColor(gameColor)
                    }
                    
                    Text(gameTitle)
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
                        DifficultyCard(
                            difficulty: difficulty,
                            isSelected: selectedDifficulty == difficulty,
                            onTap: {
                                selectedDifficulty = difficulty
                                // Delay to show selection animation
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    onSelect(difficulty)
                                    dismiss()
                                }
                            }
                        )
                    }
                }
                .padding(.horizontal, 24)
                .offset(y: cardsOffset)
                .opacity(opacity)
                
                Spacer()
                
                // Back button
                Button(action: {
                    dismiss()
                }) {
                    Text("Back")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(.orbitDark)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
                .opacity(opacity)
            }
            .padding(.top, 60)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                opacity = 1
                cardsOffset = 0
            }
        }
    }
}

struct DifficultyCard: View {
    let difficulty: DifficultyLevel
    let isSelected: Bool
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
                
                // Selection indicator
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(difficulty.color)
                } else {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.orbitDark.opacity(0.3))
                }
            }
            .padding(20)
            .background(isSelected ? difficulty.color.opacity(0.1) : Color.white)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(isSelected ? difficulty.color : Color.clear, lineWidth: 2)
            )
            .shadow(color: difficulty.color.opacity(isSelected ? 0.3 : 0.1), radius: isSelected ? 12 : 8, x: 0, y: 4)
            .scaleEffect(isPressed ? 0.97 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
}


