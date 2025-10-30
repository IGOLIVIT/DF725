//
//  DashboardView.swift
//  DF725
//
//  Created by IGOR on 29/10/2025.
//

import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var userData: UserData
    @State private var quoteOpacity: Double = 0
    @State private var cardsOffset: CGFloat = 50
    
    var body: some View {
        ZStack {
            AnimatedStarfield()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("ZenithZone")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundColor(.orbitDark)
                            
                            Text("Reach your zenith")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundColor(.orbitDark.opacity(0.7))
                        }
                        
                        Spacer()
                        
                        // Streak badge
                        if userData.currentStreak > 0 {
                            HStack(spacing: 6) {
                                Image(systemName: "flame.fill")
                                    .foregroundColor(.orange)
                                Text("\(userData.currentStreak)")
                                    .font(.system(size: 18, weight: .bold, design: .rounded))
                                    .foregroundColor(.orbitDark)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.orange.opacity(0.2))
                            .cornerRadius(20)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 60)
                    .opacity(quoteOpacity)
                    
                    // Motivational Quote
                    VStack(spacing: 12) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 32))
                            .foregroundColor(.orbitPrimary)
                        
                        Text(MotivationalQuote.daily())
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundColor(.orbitDark)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                            .padding(.horizontal, 32)
                    }
                    .cardStyle()
                    .padding(.horizontal, 24)
                    .opacity(quoteOpacity)
                    
                    // Daily Progress
                    VStack(spacing: 16) {
                        HStack {
                            Text("Today's Progress")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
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
                    
                    // Stats Grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        QuickStatCard(
                            icon: "bolt.fill",
                            title: "Energy Crystals",
                            value: "\(userData.totalEnergyCrystals)",
                            color: .orbitPrimary
                        )
                        
                        QuickStatCard(
                            icon: "checkmark.circle.fill",
                            title: "Total Missions",
                            value: "\(userData.totalMissionsCompleted)",
                            color: .green
                        )
                    }
                    .padding(.horizontal, 24)
                    .offset(y: cardsOffset)
                    .opacity(quoteOpacity)
                    
                    // Quick Access
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Quick Tips")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.orbitDark)
                            .padding(.horizontal, 24)
                        
                        VStack(spacing: 12) {
                            TipCard(
                                icon: "target",
                                text: "Complete 5 missions daily to maximize progress",
                                color: .blue
                            )
                            
                            TipCard(
                                icon: "flame.fill",
                                text: "Keep your streak alive by playing every day",
                                color: .orange
                            )
                            
                            TipCard(
                                icon: "chart.line.uptrend.xyaxis",
                                text: "Try higher difficulty levels for more crystals",
                                color: .purple
                            )
                        }
                        .padding(.horizontal, 24)
                    }
                    .offset(y: cardsOffset)
                    .opacity(quoteOpacity)
                    
                    Spacer(minLength: 100)
                }
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                quoteOpacity = 1
                cardsOffset = 0
            }
        }
    }
}

struct QuickStatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(color)
            
            Text(title)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundColor(.orbitDark.opacity(0.7))
                .multilineTextAlignment(.center)
            
            Text(value)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(.orbitDark)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .cardStyle()
    }
}

struct TipCard: View {
    let icon: String
    let text: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(color)
            }
            
            Text(text)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.orbitDark)
                .fixedSize(horizontal: false, vertical: true)
            
            Spacer()
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

