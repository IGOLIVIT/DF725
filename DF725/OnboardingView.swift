//
//  OnboardingView.swift
//  DF725
//
//  Created by IGOR on 29/10/2025.
//

import SwiftUI

struct OnboardingView: View {
    @Binding var isComplete: Bool
    @State private var currentPage = 0
    
    var body: some View {
        ZStack {
            AnimatedStarfield()
            
            TabView(selection: $currentPage) {
                OnboardingPage1()
                    .tag(0)
                
                OnboardingPage2()
                    .tag(1)
                
                OnboardingPage3(isComplete: $isComplete)
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
        }
        .ignoresSafeArea()
    }
}

struct OnboardingPage1: View {
    @State private var spaceshipOffset: CGFloat = 300
    @State private var opacity: Double = 0
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            ZStack {
                // Stars in background
                ForEach(0..<8) { index in
                    Image(systemName: "star.fill")
                        .foregroundColor(.white)
                        .font(.system(size: CGFloat.random(in: 10...20)))
                        .opacity(0.6)
                        .offset(
                            x: CGFloat.random(in: -100...100),
                            y: CGFloat.random(in: -150...150)
                        )
                }
                
                SpaceshipView()
                    .scaleEffect(1.5)
                    .offset(y: spaceshipOffset)
                    .opacity(opacity)
            }
            .frame(height: 250)
            
            VStack(spacing: 16) {
                Text("Welcome to")
                    .font(.system(size: 28, weight: .medium, design: .rounded))
                    .foregroundColor(.orbitDark)
                    .opacity(opacity)
                
                Text("ZenithZone")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.orbitPrimary)
                    .opacity(opacity)
                
                Text("Your journey to the peak begins")
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundColor(.orbitDark.opacity(0.8))
                    .opacity(opacity)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 40)
            
            Spacer()
            Spacer()
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.5)) {
                spaceshipOffset = 0
                opacity = 1
            }
        }
    }
}

struct OnboardingPage2: View {
    @State private var opacity: Double = 0
    @State private var cometPositions: [CGFloat] = [0, 0, 0]
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            ZStack {
                // Animated comets
                ForEach(0..<3) { index in
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color.orbitPrimary)
                            .frame(width: 10, height: 10)
                        
                        ForEach(0..<3) { tailIndex in
                            Circle()
                                .fill(Color.orbitPrimary.opacity(0.6 - Double(tailIndex) * 0.2))
                                .frame(width: CGFloat(8 - tailIndex * 2), height: CGFloat(8 - tailIndex * 2))
                        }
                    }
                    .offset(x: cometPositions[index], y: CGFloat(index * 80 - 80))
                }
                
                // Focus circle
                ZStack {
                    Circle()
                        .stroke(Color.orbitPrimary.opacity(0.3), lineWidth: 2)
                        .frame(width: 120, height: 120)
                    
                    Circle()
                        .stroke(Color.orbitPrimary.opacity(0.5), lineWidth: 2)
                        .frame(width: 80, height: 80)
                    
                    Circle()
                        .fill(Color.orbitPrimary)
                        .frame(width: 40, height: 40)
                        .shadow(color: Color.orbitPrimary.opacity(0.5), radius: 10)
                }
                .opacity(opacity)
            }
            .frame(height: 250)
            
            VStack(spacing: 16) {
                Text("Sharpen your mind")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.orbitPrimary)
                    .opacity(opacity)
                
                Text("with challenging missions")
                    .font(.system(size: 28, weight: .medium, design: .rounded))
                    .foregroundColor(.orbitDark)
                    .opacity(opacity)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 40)
            
            Spacer()
            Spacer()
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1)) {
                opacity = 1
            }
            
            animateComets()
        }
    }
    
    private func animateComets() {
        for index in 0..<3 {
            let delay = Double(index) * 0.4
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                    cometPositions[index] = UIScreen.main.bounds.width + 100
                }
            }
        }
    }
}

struct OnboardingPage3: View {
    @Binding var isComplete: Bool
    @State private var opacity: Double = 0
    @State private var scale: CGFloat = 0.8
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            OrbitAnimation()
                .frame(height: 250)
                .scaleEffect(scale)
                .opacity(opacity)
            
            VStack(spacing: 16) {
                Text("Reach your zenith")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.orbitPrimary)
                    .opacity(opacity)
                
                Text("one achievement at a time")
                    .font(.system(size: 28, weight: .medium, design: .rounded))
                    .foregroundColor(.orbitDark)
                    .opacity(opacity)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 40)
            
            Spacer()
            
            Button(action: {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                    isComplete = true
                }
            }) {
                Text("Launch Mission")
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, 40)
            .opacity(opacity)
            
            Spacer()
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1)) {
                opacity = 1
                scale = 1.0
            }
        }
    }
}

