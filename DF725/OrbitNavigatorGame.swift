//
//  OrbitNavigatorGame.swift
//  DF725
//
//  Created by IGOR on 29/10/2025.
//

import SwiftUI

struct Obstacle: Identifiable {
    let id = UUID()
    var y: CGFloat
    let gapX: CGFloat
    let gapSize: CGFloat
    let speed: CGFloat
}

struct OrbitNavigatorGame: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var userData: UserData
    
    let difficulty: DifficultyLevel
    
    @State private var spaceshipY: CGFloat = UIScreen.main.bounds.height / 2
    @State private var spaceshipX: CGFloat = 80 // Now dynamic instead of constant
    @State private var spaceshipVelocity: CGFloat = 0
    @State private var obstacles: [Obstacle] = []
    @State private var score: Int = 0
    @State private var distance: Int = 0
    @State private var gameTimer: Timer?
    @State private var obstacleTimer: Timer?
    @State private var gameOver = false
    @State private var showingResults = false
    @State private var stars: [FallingStar] = []
    @State private var isTouching = false // Track if screen is being touched
    @State private var touchLocation: CGPoint = .zero // Track where user is touching
    
    let spaceshipStartX: CGFloat = 80
    let spaceshipSize: CGFloat = 40
    let gravity: CGFloat = 0.4 // Reduced gravity for more control
    let thrust: CGFloat = -1.2 // Increased thrust for better lift
    let screenWidth = UIScreen.main.bounds.width
    let screenHeight = UIScreen.main.bounds.height
    
    struct FallingStar: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        let size: CGFloat
        let speed: CGFloat
    }
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [Color(hex: "0f0c29"), Color(hex: "302b63"), Color(hex: "24243e")]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Moving stars
            ForEach(stars) { star in
                Circle()
                    .fill(Color.white)
                    .frame(width: star.size, height: star.size)
                    .opacity(0.7)
                    .position(x: star.x, y: star.y)
            }
            
            VStack {
                // Top UI
                HStack {
                    // Distance
                    VStack(spacing: 4) {
                        Image(systemName: "arrow.forward.circle.fill")
                            .foregroundColor(.cyan)
                            .font(.system(size: 20))
                        Text("\(distance)m")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .frame(width: 80)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.15))
                    .cornerRadius(16)
                    
                    Spacer()
                    
                    // Score
                    HStack(spacing: 8) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                        Text("\(score)")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.15))
                    .cornerRadius(16)
                    
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                
                Spacer()
            }
            
            // Game Area
            ZStack {
                // Obstacles
                ForEach(obstacles) { obstacle in
                    // Left wall
                    Rectangle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.orbitPrimary, Color.orbitPrimary.opacity(0.6)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: obstacle.gapX, height: 80)
                        .position(x: obstacle.gapX / 2, y: obstacle.y)
                        .shadow(color: Color.orbitPrimary.opacity(0.5), radius: 8)
                    
                    // Right wall
                    Rectangle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.orbitPrimary.opacity(0.6), Color.orbitPrimary]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: screenWidth - obstacle.gapX - obstacle.gapSize, height: 80)
                        .position(
                            x: obstacle.gapX + obstacle.gapSize + (screenWidth - obstacle.gapX - obstacle.gapSize) / 2,
                            y: obstacle.y
                        )
                        .shadow(color: Color.orbitPrimary.opacity(0.5), radius: 8)
                }
                
                // Spaceship
                ZStack {
                    // Glow effect
                    Circle()
                        .fill(Color.cyan.opacity(0.3))
                        .frame(width: 60, height: 60)
                        .blur(radius: 10)
                    
                    // Ship body
                    VStack(spacing: 0) {
                        Triangle()
                            .fill(Color.cyan)
                            .frame(width: spaceshipSize * 0.7, height: spaceshipSize * 0.5)
                        
                        Rectangle()
                            .fill(Color.cyan)
                            .frame(width: spaceshipSize * 0.7, height: spaceshipSize * 0.7)
                        
                        // Wings
                        HStack(spacing: spaceshipSize * 0.7) {
                            Triangle()
                                .fill(Color.white)
                                .frame(width: spaceshipSize * 0.3, height: spaceshipSize * 0.4)
                                .rotationEffect(.degrees(-90))
                            
                            Triangle()
                                .fill(Color.white)
                                .frame(width: spaceshipSize * 0.3, height: spaceshipSize * 0.4)
                                .rotationEffect(.degrees(90))
                        }
                        .offset(y: -spaceshipSize * 0.3)
                    }
                    .rotationEffect(.degrees(90))
                    .shadow(color: Color.cyan.opacity(0.6), radius: 8)
                }
                .position(x: spaceshipX, y: spaceshipY)
            }
            .contentShape(Rectangle()) // Make entire area tappable
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        if !gameOver {
                            if !isTouching {
                                isTouching = true
                                // Apply immediate upward impulse on first touch
                                spaceshipVelocity = -8
                            }
                            // Update touch location for horizontal movement
                            touchLocation = value.location
                        }
                    }
                    .onEnded { _ in
                        isTouching = false
                    }
            )
            
            // Instructions
            if !gameOver && score == 0 {
                VStack {
                    Spacer()
                    
                    VStack(spacing: 8) {
                        Text("Touch and hold to fly up")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                        Text("Drag left/right to move")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 16)
                    .background(Color.black.opacity(0.6))
                    .cornerRadius(20)
                    .padding(.bottom, 100)
                }
            }
            
            // Exit button
            VStack {
                Spacer()
                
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
                OrbitGameResultsView(
                    score: score,
                    distance: distance,
                    crystalsEarned: score / 4,
                    onDismiss: {
                        userData.completeMission(crystalsEarned: score / 4)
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
    
    private func startGame() {
        // Reset spaceship position
        spaceshipX = spaceshipStartX
        spaceshipY = screenHeight / 2
        spaceshipVelocity = 0
        
        // Initialize stars
        for _ in 0..<20 {
            stars.append(FallingStar(
                x: CGFloat.random(in: 0...screenWidth),
                y: CGFloat.random(in: 0...screenHeight),
                size: CGFloat.random(in: 1...3),
                speed: CGFloat.random(in: 2...5)
            ))
        }
        
        // Game timer
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { _ in
            if !gameOver {
                updateGame()
            }
        }
        
        // Obstacle spawner
        obstacleTimer = Timer.scheduledTimer(withTimeInterval: difficulty.obstacleSpawnInterval, repeats: true) { _ in
            spawnObstacle()
        }
    }
    
    private func spawnObstacle() {
        let gapSizeRange = difficulty.gapSize
        let gapSize = CGFloat.random(in: gapSizeRange)
        let gapX = CGFloat.random(in: 60...(screenWidth - gapSize - 60))
        
        let obstacle = Obstacle(
            y: -40,
            gapX: gapX,
            gapSize: gapSize,
            speed: difficulty.obstacleSpeed + CGFloat(score) * 0.05
        )
        obstacles.append(obstacle)
    }
    
    private func updateGame() {
        // Apply thrust when touching, gravity when not
        if isTouching {
            spaceshipVelocity += thrust * 1.5 // Extra boost while touching
            
            // Update horizontal position based on touch location
            let targetX = touchLocation.x
            let horizontalSpeed: CGFloat = 8 // Speed of horizontal movement
            
            if targetX > spaceshipX + 5 {
                spaceshipX = min(spaceshipX + horizontalSpeed, screenWidth - spaceshipSize)
            } else if targetX < spaceshipX - 5 {
                spaceshipX = max(spaceshipX - horizontalSpeed, spaceshipSize)
            }
        } else {
            spaceshipVelocity += gravity
        }
        
        // Cap velocity to prevent too fast movement
        spaceshipVelocity = max(min(spaceshipVelocity, 12), -12)
        
        // Update spaceship position
        spaceshipY += spaceshipVelocity
        
        // Check boundaries (allow spaceship to stay higher)
        let topBoundary = spaceshipSize / 2 + 80 // Allow more room at top
        let bottomBoundary = screenHeight - spaceshipSize / 2 - 120 // Keep away from bottom button
        
        if spaceshipY < topBoundary {
            spaceshipY = topBoundary
            spaceshipVelocity = 0 // Stop at boundary
        }
        
        if spaceshipY > bottomBoundary {
            endGame()
            return
        }
        
        // Update obstacles
        for index in obstacles.indices.reversed() {
            obstacles[index].y += obstacles[index].speed
            
            // Check collision
            let obstacle = obstacles[index]
            if abs(obstacle.y - spaceshipY) < 40 {
                let shipLeft = spaceshipX - spaceshipSize / 2
                let shipRight = spaceshipX + spaceshipSize / 2
                
                if shipLeft < obstacle.gapX || shipRight > obstacle.gapX + obstacle.gapSize {
                    endGame()
                    return
                }
            }
            
            // Remove passed obstacles and add score
            if obstacles[index].y > screenHeight + 50 {
                obstacles.remove(at: index)
                score += 10
            }
        }
        
        // Update distance
        distance += 1
        
        // Update stars
        for index in stars.indices {
            stars[index].x -= stars[index].speed
            if stars[index].x < 0 {
                stars[index].x = screenWidth
                stars[index].y = CGFloat.random(in: 0...screenHeight)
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
        obstacleTimer?.invalidate()
    }
}

struct OrbitGameResultsView: View {
    let score: Int
    let distance: Int
    let crystalsEarned: Int
    let onDismiss: () -> Void
    
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.85)
                .ignoresSafeArea()
                .opacity(opacity)
            
            VStack(spacing: 28) {
                // Success icon
                ZStack {
                    Circle()
                        .fill(Color.purple.opacity(0.2))
                        .frame(width: 110, height: 110)
                    
                    Image(systemName: "arrow.up.forward.circle.fill")
                        .font(.system(size: 75))
                        .foregroundColor(.purple)
                }
                
                VStack(spacing: 8) {
                    Text("Navigation Complete!")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("You've mastered the orbit")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                }
                
                // Stats
                VStack(spacing: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Score")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))
                            HStack(spacing: 6) {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                                Text("\(score)")
                                    .font(.system(size: 24, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                            }
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("Distance")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))
                            HStack(spacing: 6) {
                                Text("\(distance)m")
                                    .font(.system(size: 24, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                Image(systemName: "arrow.forward.circle.fill")
                                    .foregroundColor(.cyan)
                            }
                        }
                    }
                    
                    Divider()
                        .background(Color.white.opacity(0.3))
                    
                    HStack {
                        Image(systemName: "bolt.fill")
                            .foregroundColor(.orbitPrimary)
                        Text("Energy Crystals Earned")
                            .font(.system(size: 17, weight: .medium, design: .rounded))
                            .foregroundColor(.white)
                        Spacer()
                        Text("+\(crystalsEarned)")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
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
            .padding(36)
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

