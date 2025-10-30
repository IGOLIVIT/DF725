//
//  SpaceDefenderGame.swift
//  DF725
//
//  Created by IGOR on 29/10/2025.
//

import SwiftUI

struct Asteroid: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var speed: Double
}

struct Explosion: Identifiable {
    let id = UUID()
    let x: CGFloat
    let y: CGFloat
    var scale: CGFloat = 0.1
    var opacity: Double = 1.0
}

struct SpaceDefenderGame: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var userData: UserData
    
    let difficulty: DifficultyLevel
    
    @State private var spaceshipX: CGFloat = UIScreen.main.bounds.width / 2
    @State private var asteroids: [Asteroid] = []
    @State private var explosions: [Explosion] = []
    @State private var score: Int = 0
    @State private var gameTimer: Timer?
    @State private var asteroidTimer: Timer?
    @State private var timeRemaining: Int = 30
    @State private var gameOver = false
    @State private var showingResults = false
    @State private var focusEnergy: Double = 0
    
    let spaceshipSize: CGFloat = 50
    let screenWidth = UIScreen.main.bounds.width
    let screenHeight = UIScreen.main.bounds.height
    let gameAreaTop: CGFloat = 200 // Top boundary for game area
    let gameAreaBottom: CGFloat = UIScreen.main.bounds.height - 150 // Bottom boundary for game area
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [Color.black, Color.orbitDark]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Space stars
            ForEach(0..<30) { index in
                Circle()
                    .fill(Color.white)
                    .frame(width: CGFloat.random(in: 1...3), height: CGFloat.random(in: 1...3))
                    .opacity(Double.random(in: 0.3...0.8))
                    .position(
                        x: CGFloat.random(in: 0...screenWidth),
                        y: CGFloat.random(in: 0...screenHeight)
                    )
            }
            
            VStack {
                // Top UI
                HStack {
                    // Timer
                    HStack(spacing: 8) {
                        Image(systemName: "clock.fill")
                            .foregroundColor(.white)
                        Text("\(timeRemaining)s")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(20)
                    
                    Spacer()
                    
                    // Score
                    HStack(spacing: 8) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.orbitPrimary)
                        Text("\(score)")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(20)
                    
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                
                // Focus Energy Bar
                VStack(spacing: 8) {
                    HStack {
                        Text("Focus Energy")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(.white)
                        Spacer()
                        Text("\(Int(focusEnergy))%")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(.orbitPrimary)
                    }
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.white.opacity(0.2))
                                .frame(height: 12)
                            
                            RoundedRectangle(cornerRadius: 8)
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.orbitPrimary, Color.yellow]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geometry.size.width * CGFloat(focusEnergy / 100), height: 12)
                                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: focusEnergy)
                        }
                    }
                    .frame(height: 12)
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
                
                Spacer()
                
                // Game Area with visible boundaries
                ZStack {
                    // Game area background
                    Rectangle()
                        .fill(Color.white.opacity(0.02))
                        .frame(height: gameAreaBottom - gameAreaTop)
                    
                    // Explosions
                    ForEach(explosions) { explosion in
                        ZStack {
                            ForEach(0..<8) { index in
                                Circle()
                                    .fill(Color.orbitPrimary)
                                    .frame(width: 8, height: 8)
                                    .offset(
                                        x: cos(Double(index) * .pi / 4) * 30 * explosion.scale,
                                        y: sin(Double(index) * .pi / 4) * 30 * explosion.scale
                                    )
                            }
                            
                            Circle()
                                .fill(Color.yellow)
                                .frame(width: 20, height: 20)
                                .scaleEffect(explosion.scale)
                        }
                        .opacity(explosion.opacity)
                        .position(x: explosion.x, y: explosion.y)
                    }
                    
                    // Asteroids
                    ForEach(asteroids) { asteroid in
                        Circle()
                            .fill(
                                RadialGradient(
                                    gradient: Gradient(colors: [Color.gray, Color.orbitDark]),
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: asteroid.size / 2
                                )
                            )
                            .frame(width: asteroid.size, height: asteroid.size)
                            .position(x: asteroid.x, y: asteroid.y)
                            .shadow(color: .black.opacity(0.5), radius: 4)
                            .onTapGesture {
                                hitAsteroid(asteroid)
                            }
                    }
                    
                    // Spaceship
                    VStack(spacing: 0) {
                        Triangle()
                            .fill(Color.orbitPrimary)
                            .frame(width: 30, height: 20)
                        
                        Rectangle()
                            .fill(Color.orbitPrimary)
                            .frame(width: 30, height: 30)
                        
                        HStack(spacing: 30) {
                            Triangle()
                                .fill(Color.white)
                                .frame(width: 12, height: 15)
                                .rotationEffect(.degrees(-90))
                            
                            Triangle()
                                .fill(Color.white)
                                .frame(width: 12, height: 15)
                                .rotationEffect(.degrees(90))
                        }
                        .offset(y: -12)
                    }
                    .shadow(color: Color.orbitPrimary.opacity(0.6), radius: 8)
                    .position(x: spaceshipX, y: screenHeight - 150)
                }
                .frame(maxWidth: .infinity, maxHeight: gameAreaBottom - gameAreaTop)
                .clipped() // Clip content to game area
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            spaceshipX = min(max(value.location.x, spaceshipSize / 2), screenWidth - spaceshipSize / 2)
                        }
                )
                
                Spacer()
                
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
                GameResultsView(
                    score: score,
                    crystalsEarned: score / 2,
                    onDismiss: {
                        userData.completeMission(crystalsEarned: score / 2)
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
    
    private func hitAsteroid(_ asteroid: Asteroid) {
        // Remove asteroid
        if let index = asteroids.firstIndex(where: { $0.id == asteroid.id }) {
            asteroids.remove(at: index)
            
            // Add explosion
            let explosion = Explosion(x: asteroid.x, y: asteroid.y)
            explosions.append(explosion)
            
            // Animate explosion
            withAnimation(.easeOut(duration: 0.5)) {
                if let expIndex = explosions.firstIndex(where: { $0.id == explosion.id }) {
                    explosions[expIndex].scale = 2.0
                    explosions[expIndex].opacity = 0.0
                }
            }
            
            // Remove explosion after animation
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                explosions.removeAll(where: { $0.id == explosion.id })
            }
            
            // Update score and energy
            score += 10
            focusEnergy = min(focusEnergy + 5, 100)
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
        
        // Asteroid spawner
        asteroidTimer = Timer.scheduledTimer(withTimeInterval: difficulty.asteroidSpawnInterval, repeats: true) { _ in
            spawnAsteroid()
        }
        
        // Update asteroids position
        Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { timer in
            if gameOver {
                timer.invalidate()
                return
            }
            updateAsteroids()
        }
    }
    
    private func spawnAsteroid() {
        let asteroid = Asteroid(
            x: CGFloat.random(in: 50...(screenWidth - 50)),
            y: gameAreaTop - 50, // Spawn just above game area
            size: CGFloat.random(in: 40...60),
            speed: Double.random(in: difficulty.asteroidSpeed)
        )
        asteroids.append(asteroid)
    }
    
    private func updateAsteroids() {
        for index in asteroids.indices.reversed() {
            asteroids[index].y += CGFloat(asteroids[index].speed)
            
            // Remove asteroids that went below game area
            if asteroids[index].y > gameAreaBottom + 50 {
                asteroids.remove(at: index)
                focusEnergy = max(focusEnergy - 3, 0)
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
        asteroidTimer?.invalidate()
    }
}

struct GameResultsView: View {
    let score: Int
    let crystalsEarned: Int
    let onDismiss: () -> Void
    
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
                .opacity(opacity)
            
            VStack(spacing: 32) {
                // Success icon
                ZStack {
                    Circle()
                        .fill(Color.orbitPrimary.opacity(0.2))
                        .frame(width: 120, height: 120)
                    
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.orbitPrimary)
                }
                
                VStack(spacing: 12) {
                    Text("Mission Complete!")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("You've successfully completed your training")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
                
                // Stats
                VStack(spacing: 16) {
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundColor(.orbitPrimary)
                        Text("Score")
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundColor(.white)
                        Spacer()
                        Text("\(score)")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    
                    Divider()
                        .background(Color.white.opacity(0.3))
                    
                    HStack {
                        Image(systemName: "bolt.fill")
                            .foregroundColor(.orbitPrimary)
                        Text("Energy Crystals Earned")
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundColor(.white)
                        Spacer()
                        Text("+\(crystalsEarned)")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(.orbitPrimary)
                    }
                }
                .padding(24)
                .background(Color.white.opacity(0.1))
                .cornerRadius(20)
                
                Button(action: onDismiss) {
                    Text("Continue")
                }
                .buttonStyle(PrimaryButtonStyle())
            }
            .padding(40)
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

