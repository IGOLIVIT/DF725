//
//  SettingsView.swift
//  DF725
//
//  Created by IGOR on 29/10/2025.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var userData: UserData
    @State private var showResetAlert = false
    @State private var opacity: Double = 0
    
    var body: some View {
        NavigationView {
            ZStack {
                AnimatedStarfield()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Statistics Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Statistics")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(.orbitDark)
                            
                            VStack(spacing: 16) {
                                StatRow(
                                    icon: "bolt.fill",
                                    title: "Total Energy Crystals",
                                    value: "\(userData.totalEnergyCrystals)",
                                    color: .orbitPrimary
                                )
                                
                                Divider()
                                
                                StatRow(
                                    icon: "flame.fill",
                                    title: "Current Streak",
                                    value: "\(userData.currentStreak) days",
                                    color: .orange
                                )
                                
                                Divider()
                                
                                StatRow(
                                    icon: "checkmark.circle.fill",
                                    title: "Total Missions Completed",
                                    value: "\(userData.totalMissionsCompleted)",
                                    color: .green
                                )
                                
                                Divider()
                                
                                StatRow(
                                    icon: "calendar.badge.clock",
                                    title: "Missions Completed Today",
                                    value: "\(userData.missionsCompletedToday)",
                                    color: .blue
                                )
                            }
                            .cardStyle()
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 24)
                        
                        // About Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("About")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(.orbitDark)
                            
                            VStack(spacing: 16) {
                                HStack(spacing: 16) {
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 40))
                                        .foregroundColor(.orbitPrimary)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("ZenithZone")
                                            .font(.system(size: 20, weight: .bold, design: .rounded))
                                            .foregroundColor(.orbitDark)
                                        
                                        Text("Reach your peak potential")
                                            .font(.system(size: 14, weight: .medium, design: .rounded))
                                            .foregroundColor(.orbitDark.opacity(0.7))
                                    }
                                    
                                    Spacer()
                                }
                                
                                Divider()
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Train your focus and discipline through engaging challenges. Each mission helps you reach your zenith - the highest point of achievement.")
                                        .font(.system(size: 14, weight: .regular, design: .rounded))
                                        .foregroundColor(.orbitDark)
                                        .lineSpacing(4)
                                }
                            }
                            .cardStyle()
                        }
                        .padding(.horizontal, 24)
                        
                        // Actions Section
                        VStack(spacing: 16) {
                            Button(action: {
                                showResetAlert = true
                            }) {
                                HStack {
                                    Image(systemName: "arrow.counterclockwise.circle.fill")
                                        .font(.system(size: 20))
                                    Text("Reset Progress")
                                }
                            }
                            .buttonStyle(SecondaryButtonStyle())
                            .padding(.horizontal, 24)
                        }
                        .padding(.top, 8)
                        
                        Spacer(minLength: 40)
                    }
                }
                .opacity(opacity)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
        .alert("Reset Progress", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                userData.resetProgress()
            }
        } message: {
            Text("Are you sure you want to reset all your progress? This action cannot be undone.")
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                opacity = 1
            }
        }
    }
}

struct StatRow: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 48, height: 48)
                
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.orbitDark)
                
                Text(value)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.orbitDark)
            }
            
            Spacer()
        }
    }
}

