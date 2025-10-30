//
//  UserData.swift
//  DF725
//
//  Created by IGOR on 29/10/2025.
//

import SwiftUI
import Combine

class UserData: ObservableObject {
    @Published var hasSeenOnboarding: Bool {
        didSet {
            UserDefaults.standard.set(hasSeenOnboarding, forKey: "hasSeenOnboarding")
        }
    }
    
    @Published var totalEnergyCrystals: Int {
        didSet {
            UserDefaults.standard.set(totalEnergyCrystals, forKey: "totalEnergyCrystals")
        }
    }
    
    @Published var missionsCompletedToday: Int {
        didSet {
            UserDefaults.standard.set(missionsCompletedToday, forKey: "missionsCompletedToday")
            updateLastActiveDate()
        }
    }
    
    @Published var totalMissionsCompleted: Int {
        didSet {
            UserDefaults.standard.set(totalMissionsCompleted, forKey: "totalMissionsCompleted")
        }
    }
    
    @Published var currentStreak: Int {
        didSet {
            UserDefaults.standard.set(currentStreak, forKey: "currentStreak")
        }
    }
    
    @Published var lastActiveDate: Date? {
        didSet {
            if let date = lastActiveDate {
                UserDefaults.standard.set(date, forKey: "lastActiveDate")
            }
        }
    }
    
    init() {
        self.hasSeenOnboarding = UserDefaults.standard.bool(forKey: "hasSeenOnboarding")
        self.totalEnergyCrystals = UserDefaults.standard.integer(forKey: "totalEnergyCrystals")
        self.missionsCompletedToday = UserDefaults.standard.integer(forKey: "missionsCompletedToday")
        self.totalMissionsCompleted = UserDefaults.standard.integer(forKey: "totalMissionsCompleted")
        self.currentStreak = UserDefaults.standard.integer(forKey: "currentStreak")
        self.lastActiveDate = UserDefaults.standard.object(forKey: "lastActiveDate") as? Date
        
        checkAndUpdateStreak()
    }
    
    func completeMission(crystalsEarned: Int) {
        totalEnergyCrystals += crystalsEarned
        missionsCompletedToday += 1
        totalMissionsCompleted += 1
        updateStreak()
    }
    
    private func checkAndUpdateStreak() {
        guard let lastDate = lastActiveDate else {
            return
        }
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let lastDay = calendar.startOfDay(for: lastDate)
        
        if let daysDifference = calendar.dateComponents([.day], from: lastDay, to: today).day {
            if daysDifference > 1 {
                // Streak broken
                currentStreak = 0
                missionsCompletedToday = 0
            } else if daysDifference == 1 {
                // New day, reset daily missions
                missionsCompletedToday = 0
            }
        }
    }
    
    private func updateStreak() {
        guard let lastDate = lastActiveDate else {
            currentStreak = 1
            return
        }
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let lastDay = calendar.startOfDay(for: lastDate)
        
        if let daysDifference = calendar.dateComponents([.day], from: lastDay, to: today).day {
            if daysDifference >= 1 {
                currentStreak += 1
            }
        }
    }
    
    private func updateLastActiveDate() {
        lastActiveDate = Date()
    }
    
    func resetProgress() {
        hasSeenOnboarding = true // Keep onboarding status
        totalEnergyCrystals = 0
        missionsCompletedToday = 0
        totalMissionsCompleted = 0
        currentStreak = 0
        lastActiveDate = nil
    }
}

struct MotivationalQuote {
    let text: String
    
    static let quotes = [
        "The summit is what drives us, but the climb itself is what matters.",
        "Excellence is not a destination; it is a continuous journey that never ends.",
        "It is not the mountain we conquer, but ourselves.",
        "The higher we soar, the smaller we appear to those who cannot fly.",
        "Your potential is endless. Go do what you were created to do.",
        "Climb mountains not so the world can see you, but so you can see the world.",
        "The only impossible journey is the one you never begin.",
        "Success is a journey, not a destination.",
        "What we achieve inwardly will change outer reality.",
        "The zenith of greatness is reached when you embrace your true self."
    ]
    
    static func daily() -> String {
        let calendar = Calendar.current
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return quotes[dayOfYear % quotes.count]
    }
}

