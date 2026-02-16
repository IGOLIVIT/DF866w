//
//  MoodTheme.swift
//  DF866w
//
//  Mood-specific gradient and visual definitions for State Switch.
//

import SwiftUI

enum AppMood: String, CaseIterable, Codable, Identifiable {
    case calm
    case focus
    case sleep
    case recharge
    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .calm: return "Calm"
        case .focus: return "Focus"
        case .sleep: return "Sleep"
        case .recharge: return "Recharge"
        }
    }

    var shortDescription: String {
        switch self {
        case .calm: return "Reduce anxiety"
        case .focus: return "Increase clarity"
        case .sleep: return "Wind down"
        case .recharge: return "Reset fatigue"
        }
    }

    var iconName: String {
        switch self {
        case .calm: return "leaf.fill"
        case .focus: return "brain.head.profile"
        case .sleep: return "moon.stars.fill"
        case .recharge: return "bolt.heart.fill"
        }
    }

    /// Gradient colors for light mode
    var gradientLight: [Color] {
        switch self {
        case .calm: return [Color(red: 0.85, green: 0.95, blue: 0.90), Color(red: 0.75, green: 0.90, blue: 0.88)]
        case .focus: return [Color(red: 0.90, green: 0.93, blue: 0.98), Color(red: 0.82, green: 0.88, blue: 0.96)]
        case .sleep: return [Color(red: 0.25, green: 0.22, blue: 0.35), Color(red: 0.18, green: 0.15, blue: 0.28)]
        case .recharge: return [Color(red: 1.0, green: 0.95, blue: 0.88), Color(red: 0.98, green: 0.88, blue: 0.75)]
        }
    }

    /// Gradient colors for dark mode
    var gradientDark: [Color] {
        switch self {
        case .calm: return [Color(red: 0.12, green: 0.28, blue: 0.25), Color(red: 0.08, green: 0.18, blue: 0.20)]
        case .focus: return [Color(red: 0.12, green: 0.18, blue: 0.28), Color(red: 0.08, green: 0.12, blue: 0.22)]
        case .sleep: return [Color(red: 0.06, green: 0.05, blue: 0.12), Color(red: 0.04, green: 0.03, blue: 0.08)]
        case .recharge: return [Color(red: 0.28, green: 0.18, blue: 0.12), Color(red: 0.18, green: 0.10, blue: 0.06)]
        }
    }

    func gradient(isDark: Bool) -> [Color] {
        isDark ? gradientDark : gradientLight
    }
}
