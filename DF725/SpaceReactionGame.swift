//
//  SpaceReactionGame.swift
//  DF725
//
//  Created by IGOR on 29/10/2025.
//

import SwiftUI

struct Target: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var color: Color
    var lifetime: Double = 2.0
    var scale: CGFloat = 0.1
}

struct SpaceReactionGame: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var userData: UserData
    
    let difficulty: DifficultyLevel
    
    @State private var targets: [Target] = []
    @State private var score: Int = 0
    @State private var combo: Int = 0
    @State private var maxCombo: Int = 0
    @State private var gameTimer: Timer?
    @State private var targetTimer: Timer?
    @State private var timeRemaining: Int = 30
    @State private var gameOver = false
    @State private var showingResults = false
    @State private var reactionTime: Double = 0
    @State private var avgReactionTime: Double = 0
    @State private var totalHits: Int = 0
    @State private var particles: [Particle] = []
    
    let screenWidth = UIScreen.main.bounds.width
    let screenHeight = UIScreen.main.bounds.height
    let gameAreaTop: CGFloat = 180 // Top boundary for targets
    let gameAreaBottom: CGFloat = UIScreen.main.bounds.height - 250 // Much higher bottom padding to keep clear of buttons
    
    struct Particle: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        var offsetX: CGFloat
        var offsetY: CGFloat
        var opacity: Double = 1.0
        var scale: CGFloat = 1.0
        let color: Color
    }
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [Color(hex: "1a1a2e"), Color.black]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Stars
            ForEach(0..<40) { index in
                Circle()
                    .fill(Color.white)
                    .frame(width: CGFloat.random(in: 1...2), height: CGFloat.random(in: 1...2))
                    .opacity(Double.random(in: 0.3...0.7))
                    .position(
                        x: CGFloat.random(in: 0...screenWidth),
                        y: CGFloat.random(in: 0...screenHeight)
                    )
            }
            
            VStack {
                // Top UI
                HStack {
                    // Timer
                    VStack(spacing: 4) {
                        Image(systemName: "timer")
                            .foregroundColor(.orbitPrimary)
                            .font(.system(size: 20))
                        Text("\(timeRemaining)s")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .frame(width: 70)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.15))
                    .cornerRadius(16)
                    
                    Spacer()
                    
                    // Score & Combo
                    VStack(spacing: 4) {
                        HStack(spacing: 6) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                                .font(.system(size: 14))
                            Text("\(score)")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                        
                        if combo > 1 {
                            Text("x\(combo) COMBO!")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(.orbitPrimary)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.15))
                    .cornerRadius(16)
                    
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                
                Spacer()
                
                // Game Area with boundaries
                ZStack {
                    // Game area indicator
                    Rectangle()
                        .fill(Color.white.opacity(0.02))
                        .frame(height: gameAreaBottom - gameAreaTop)
                    
                    // Particles
                    ForEach(particles) { particle in
                        Circle()
                            .fill(particle.color)
                            .frame(width: 8, height: 8)
                            .scaleEffect(particle.scale)
                            .opacity(particle.opacity)
                            .position(
                                x: particle.x + particle.offsetX,
                                y: particle.y + particle.offsetY
                            )
                    }
                    
                    // Targets
                    ForEach(targets) { target in
                        ZStack {
                            // Outer ring
                            Circle()
                                .strokeBorder(target.color.opacity(0.3), lineWidth: 3)
                                .frame(width: target.size + 20, height: target.size + 20)
                            
                            // Middle ring
                            Circle()
                                .strokeBorder(target.color.opacity(0.6), lineWidth: 2)
                                .frame(width: target.size + 10, height: target.size + 10)
                            
                            // Inner circle
                            Circle()
                                .fill(
                                    RadialGradient(
                                        gradient: Gradient(colors: [target.color, target.color.opacity(0.6)]),
                                        center: .center,
                                        startRadius: 0,
                                        endRadius: target.size / 2
                                    )
                                )
                                .frame(width: target.size, height: target.size)
                                .shadow(color: target.color.opacity(0.6), radius: 10)
                            
                            // Center dot
                            Circle()
                                .fill(Color.white)
                                .frame(width: 8, height: 8)
                        }
                        .scaleEffect(target.scale)
                        .position(x: target.x, y: target.y)
                        .onTapGesture {
                            hitTarget(target)
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: gameAreaBottom - gameAreaTop)
                .clipped() // Clip content to game area
                
                Spacer()
                
                // Bottom Stats
                HStack(spacing: 20) {
                    VStack(spacing: 4) {
                        Text("Hits")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                        Text("\(totalHits)")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.orbitPrimary)
                    }
                    
                    Divider()
                        .frame(height: 30)
                        .background(Color.white.opacity(0.3))
                    
                    VStack(spacing: 4) {
                        Text("Best Combo")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                        Text("\(maxCombo)")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.yellow)
                    }
                    
                    Divider()
                        .frame(height: 30)
                        .background(Color.white.opacity(0.3))
                    
                    VStack(spacing: 4) {
                        Text("Avg Time")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                        Text(String(format: "%.2fs", avgReactionTime))
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.cyan)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                .background(Color.white.opacity(0.1))
                .cornerRadius(20)
                .padding(.horizontal, 24)
                
                // Exit button
                Button(action: {
                    stopGame()
                    dismiss()
                }) {
                    Text("Return to Hub")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(20)
                }
                .padding(.bottom, 40)
            }
            
            // Game Over / Results
            if showingResults {
                ReactionGameResultsView(
                    score: score,
                    totalHits: totalHits,
                    maxCombo: maxCombo,
                    avgReactionTime: avgReactionTime,
                    crystalsEarned: score / 3,
                    onDismiss: {
                        userData.completeMission(crystalsEarned: score / 3)
                        dismiss()
                    }
                )
            }
        }
        .onAppear {
            startGame()
        }
        .onDisappear {
            stopGame()
        }
    }
    
    private func hitTarget(_ target: Target) {
        if let index = targets.firstIndex(where: { $0.id == target.id }) {
            targets.remove(at: index)
            
            // Create particles
            createParticles(at: target.x, y: target.y, color: target.color)
            
            // Calculate reaction time
            let rt = difficulty.targetLifetime - target.lifetime
            reactionTime = rt
            totalHits += 1
            avgReactionTime = ((avgReactionTime * Double(totalHits - 1)) + rt) / Double(totalHits)
            
            // Update combo
            combo += 1
            if combo > maxCombo {
                maxCombo = combo
            }
            
            // Update score (more points for faster reaction)
            let points = rt < 0.5 ? 20 : rt < 1.0 ? 15 : 10
            score += points * max(1, combo / 3)
        }
    }
    
    private func createParticles(at x: CGFloat, y: CGFloat, color: Color) {
        for _ in 0..<12 {
            let angle = Double.random(in: 0...(2 * .pi))
            let distance = CGFloat.random(in: 30...60)
            let particle = Particle(
                x: x,
                y: y,
                offsetX: cos(angle) * distance,
                offsetY: sin(angle) * distance,
                color: color
            )
            particles.append(particle)
            
            // Animate particle
            withAnimation(.easeOut(duration: 0.6)) {
                if let index = particles.firstIndex(where: { $0.id == particle.id }) {
                    particles[index].opacity = 0
                    particles[index].scale = 0.1
                }
            }
            
            // Remove after animation
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                particles.removeAll(where: { $0.id == particle.id })
            }
        }
    }
    
    private func startGame() {
        // Game countdown timer
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                endGame()
            }
        }
        
        // Target spawner - faster as game progresses
        targetTimer = Timer.scheduledTimer(withTimeInterval: difficulty.targetSpawnInterval, repeats: true) { _ in
            spawnTarget()
        }
        
        // Update targets
        Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { timer in
            if gameOver {
                timer.invalidate()
                return
            }
            updateTargets()
        }
    }
    
    private func spawnTarget() {
        let colors: [Color] = [.orbitPrimary, .cyan, .green, .yellow, .pink, .purple]
        let padding: CGFloat = 60
        
        let target = Target(
            x: CGFloat.random(in: padding...(screenWidth - padding)),
            y: CGFloat.random(in: (gameAreaTop + 40)...(gameAreaBottom - 40)), // Keep targets well within safe area
            size: CGFloat.random(in: 50...70),
            color: colors.randomElement() ?? .orbitPrimary,
            lifetime: difficulty.targetLifetime
        )
        
        targets.append(target)
        
        // Animate target appearance
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            if let index = targets.firstIndex(where: { $0.id == target.id }) {
                targets[index].scale = 1.0
            }
        }
    }
    
    private func updateTargets() {
        for index in targets.indices.reversed() {
            targets[index].lifetime -= 0.05
            
            // Remove expired targets
            if targets[index].lifetime <= 0 {
                targets.remove(at: index)
                combo = 0 // Reset combo on miss
            }
        }
    }
    
    private func endGame() {
        gameOver = true
        stopGame()
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            showingResults = true
        }
    }
    
    private func stopGame() {
        gameTimer?.invalidate()
        targetTimer?.invalidate()
    }
}

struct ReactionGameResultsView: View {
    let score: Int
    let totalHits: Int
    let maxCombo: Int
    let avgReactionTime: Double
    let crystalsEarned: Int
    let onDismiss: () -> Void
    
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
                .opacity(opacity)
            
            VStack(spacing: 24) {
                // Success icon
                ZStack {
                    Circle()
                        .fill(Color.cyan.opacity(0.2))
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: "bolt.circle.fill")
                        .font(.system(size: 70))
                        .foregroundColor(.cyan)
                }
                
                Text("Reaction Training Complete!")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                // Stats Grid
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        StatBox(icon: "star.fill", label: "Score", value: "\(score)", color: .yellow)
                        StatBox(icon: "hand.tap.fill", label: "Hits", value: "\(totalHits)", color: .orbitPrimary)
                    }
                    
                    HStack(spacing: 12) {
                        StatBox(icon: "flame.fill", label: "Max Combo", value: "\(maxCombo)", color: .orange)
                        StatBox(icon: "timer", label: "Avg Time", value: String(format: "%.2fs", avgReactionTime), color: .cyan)
                    }
                }
                
                Divider()
                    .background(Color.white.opacity(0.3))
                
                HStack {
                    Image(systemName: "bolt.fill")
                        .foregroundColor(.orbitPrimary)
                    Text("Energy Crystals Earned")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                    Text("+\(crystalsEarned)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.orbitPrimary)
                }
                .padding(16)
                .background(Color.white.opacity(0.1))
                .cornerRadius(16)
                
                Button(action: onDismiss) {
                    Text("Continue")
                }
                .buttonStyle(PrimaryButtonStyle())
            }
            .padding(32)
            .background(Color.orbitDark)
            .cornerRadius(30)
            .shadow(color: .black.opacity(0.3), radius: 20)
            .scaleEffect(scale)
            .opacity(opacity)
            .padding(.horizontal, 32)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                scale = 1.0
                opacity = 1
            }
        }
    }
}

struct StatBox: View {
    let icon: String
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(label)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.7))
            
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.white.opacity(0.1))
        .cornerRadius(16)
    }
}

