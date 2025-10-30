//
//  DifficultyLevel.swift
//  DF725
//
//  Created by IGOR on 29/10/2025.
//

import SwiftUI

enum DifficultyLevel: String, CaseIterable, Identifiable {
    case easy = "Easy"
    case normal = "Normal"
    case hard = "Hard"
    
    var id: String { rawValue }
    
    var color: Color {
        switch self {
        case .easy: return .green
        case .normal: return .orange
        case .hard: return .red
        }
    }
    
    var icon: String {
        switch self {
        case .easy: return "tortoise.fill"
        case .normal: return "hare.fill"
        case .hard: return "flame.fill"
        }
    }
    
    var description: String {
        switch self {
        case .easy: return "Relaxed pace"
        case .normal: return "Balanced challenge"
        case .hard: return "Expert mode"
        }
    }
    
    // Space Defender settings
    var asteroidSpeed: ClosedRange<Double> {
        switch self {
        case .easy: return 1.5...2.5
        case .normal: return 2.0...4.0
        case .hard: return 3.0...5.5
        }
    }
    
    var asteroidSpawnInterval: Double {
        switch self {
        case .easy: return 1.2
        case .normal: return 0.8
        case .hard: return 0.5
        }
    }
    
    // Space Reaction settings
    var targetLifetime: Double {
        switch self {
        case .easy: return 2.5
        case .normal: return 2.0
        case .hard: return 1.5
        }
    }
    
    var targetSpawnInterval: Double {
        switch self {
        case .easy: return 1.2
        case .normal: return 0.9
        case .hard: return 0.6
        }
    }
    
    // Orbit Navigator settings
    var obstacleSpeed: CGFloat {
        switch self {
        case .easy: return 2.5
        case .normal: return 3.5
        case .hard: return 5.0
        }
    }
    
    var obstacleSpawnInterval: Double {
        switch self {
        case .easy: return 2.2
        case .normal: return 1.8
        case .hard: return 1.3
        }
    }
    
    var gapSize: ClosedRange<CGFloat> {
        switch self {
        case .easy: return 160...200
        case .normal: return 140...180
        case .hard: return 120...150
        }
    }
}


