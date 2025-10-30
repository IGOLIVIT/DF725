//
//  AnimatedBackground.swift
//  DF725
//
//  Created by IGOR on 29/10/2025.
//

import SwiftUI

struct Star: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var opacity: Double
    var speed: Double
}

struct AnimatedStarfield: View {
    @State private var stars: [Star] = []
    @State private var timer: Timer?
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [Color.orbitBackground, Color.orbitBackgroundLight]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ForEach(stars) { star in
                    Circle()
                        .fill(Color.white)
                        .frame(width: star.size, height: star.size)
                        .opacity(star.opacity)
                        .position(x: star.x, y: star.y)
                }
            }
            .onAppear {
                generateStars(in: geometry.size)
                startAnimation()
            }
            .onDisappear {
                timer?.invalidate()
            }
        }
    }
    
    private func generateStars(in size: CGSize) {
        stars = (0..<50).map { _ in
            Star(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height),
                size: CGFloat.random(in: 1...3),
                opacity: Double.random(in: 0.3...0.8),
                speed: Double.random(in: 0.5...2.0)
            )
        }
    }
    
    private func startAnimation() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            withAnimation(.linear(duration: 0.05)) {
                for index in stars.indices {
                    stars[index].y += stars[index].speed
                    
                    // Reset star when it goes off screen
                    if stars[index].y > UIScreen.main.bounds.height + 10 {
                        stars[index].y = -10
                        stars[index].x = CGFloat.random(in: 0...UIScreen.main.bounds.width)
                    }
                    
                    // Twinkle effect
                    if Double.random(in: 0...1) > 0.98 {
                        stars[index].opacity = Double.random(in: 0.3...0.8)
                    }
                }
            }
        }
    }
}

struct SpaceshipView: View {
    @State private var animateGlow = false
    
    var body: some View {
        ZStack {
            // Glow effect
            Circle()
                .fill(Color.orbitPrimary.opacity(0.3))
                .frame(width: animateGlow ? 80 : 60, height: animateGlow ? 80 : 60)
                .blur(radius: 10)
            
            // Spaceship body
            VStack(spacing: 0) {
                // Nose cone
                Triangle()
                    .fill(Color.orbitPrimary)
                    .frame(width: 30, height: 20)
                
                // Main body
                Rectangle()
                    .fill(Color.orbitPrimary)
                    .frame(width: 30, height: 40)
                
                // Wings
                HStack(spacing: 30) {
                    Triangle()
                        .fill(Color.orbitDark)
                        .frame(width: 15, height: 20)
                        .rotationEffect(.degrees(-90))
                    
                    Triangle()
                        .fill(Color.orbitDark)
                        .frame(width: 15, height: 20)
                        .rotationEffect(.degrees(90))
                }
                .offset(y: -15)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                animateGlow = true
            }
        }
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct OrbitAnimation: View {
    @State private var rotation: Double = 0
    
    var body: some View {
        ZStack {
            // Center planet/star
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [Color.orbitPrimary, Color.orbitPrimary.opacity(0.6)]),
                        center: .center,
                        startRadius: 10,
                        endRadius: 30
                    )
                )
                .frame(width: 60, height: 60)
                .shadow(color: Color.orbitPrimary.opacity(0.5), radius: 20, x: 0, y: 0)
            
            // Orbiting elements
            ForEach(0..<3) { index in
                Circle()
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    .frame(width: CGFloat(100 + index * 40), height: CGFloat(100 + index * 40))
                
                Circle()
                    .fill(Color.white)
                    .frame(width: 6, height: 6)
                    .offset(x: CGFloat(50 + index * 20))
                    .rotationEffect(.degrees(rotation + Double(index * 120)))
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
    }
}

struct CometAnimation: View {
    @State private var offset: CGFloat = -100
    @State private var opacity: Double = 0
    
    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(Color.white)
                .frame(width: 8, height: 8)
            
            ForEach(0..<3) { index in
                Circle()
                    .fill(Color.white.opacity(0.6 - Double(index) * 0.2))
                    .frame(width: CGFloat(6 - index * 2), height: CGFloat(6 - index * 2))
            }
        }
        .opacity(opacity)
        .offset(x: offset, y: offset)
        .onAppear {
            startAnimation()
        }
    }
    
    private func startAnimation() {
        withAnimation(.linear(duration: 2)) {
            offset = UIScreen.main.bounds.width + 100
            opacity = 1
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            offset = -100
            opacity = 0
            DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 2...5)) {
                startAnimation()
            }
        }
    }
}


