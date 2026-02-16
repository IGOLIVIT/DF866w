//
//  BuiltInSessions.swift
//  DF866w
//
//  All 32+ built-in session templates (8 per mood).
//

import Foundation
import SwiftData

enum BuiltInSessions {
    static var all: [SessionTemplate] {
        calm + focus + sleep + recharge
    }

    static let calm: [SessionTemplate] = [
        SessionTemplate(id: "calm-1", title: "Calm Box", moodCategory: "calm", inhaleSeconds: 4, holdSeconds: 4, exhaleSeconds: 4, restSeconds: 4, durationSeconds: 120, intensity: "Gentle", isBuiltIn: true, benefitLine: "Steady rhythm for anxiety relief"),
        SessionTemplate(id: "calm-2", title: "Calm Breath", moodCategory: "calm", inhaleSeconds: 4, holdSeconds: 0, exhaleSeconds: 6, restSeconds: 0, durationSeconds: 120, intensity: "Gentle", isBuiltIn: true, benefitLine: "Extended exhale to activate calm"),
        SessionTemplate(id: "calm-3", title: "Soft Reset", moodCategory: "calm", inhaleSeconds: 3, holdSeconds: 2, exhaleSeconds: 5, restSeconds: 0, durationSeconds: 60, intensity: "Gentle", isBuiltIn: true, benefitLine: "Quick 1-min reset"),
        SessionTemplate(id: "calm-4", title: "Even Keel", moodCategory: "calm", inhaleSeconds: 4, holdSeconds: 4, exhaleSeconds: 6, restSeconds: 2, durationSeconds: 180, intensity: "Balanced", isBuiltIn: true, benefitLine: "Balanced calm for 3 minutes"),
        SessionTemplate(id: "calm-5", title: "Deep Calm", moodCategory: "calm", inhaleSeconds: 5, holdSeconds: 4, exhaleSeconds: 7, restSeconds: 2, durationSeconds: 300, intensity: "Balanced", isBuiltIn: true, benefitLine: "5-minute deep relaxation"),
        SessionTemplate(id: "calm-6", title: "Emergency Calm", moodCategory: "calm", inhaleSeconds: 4, holdSeconds: 0, exhaleSeconds: 6, restSeconds: 0, durationSeconds: 20, intensity: "Gentle", isBuiltIn: true, benefitLine: "20 seconds when you need it most"),
        SessionTemplate(id: "calm-7", title: "Calm Flow", moodCategory: "calm", inhaleSeconds: 4, holdSeconds: 2, exhaleSeconds: 6, restSeconds: 1, durationSeconds: 180, intensity: "Gentle", isBuiltIn: true, benefitLine: "Smooth flow for stress relief"),
        SessionTemplate(id: "calm-8", title: "Anxiety Ease", moodCategory: "calm", inhaleSeconds: 4, holdSeconds: 4, exhaleSeconds: 8, restSeconds: 0, durationSeconds: 240, intensity: "Strong", isBuiltIn: true, benefitLine: "Long exhale to ease anxiety"),
    ]

    static let focus: [SessionTemplate] = [
        SessionTemplate(id: "focus-1", title: "Focus Box", moodCategory: "focus", inhaleSeconds: 6, holdSeconds: 2, exhaleSeconds: 6, restSeconds: 0, durationSeconds: 120, intensity: "Balanced", isBuiltIn: true, benefitLine: "Clarity and concentration"),
        SessionTemplate(id: "focus-2", title: "Quick Clarity", moodCategory: "focus", inhaleSeconds: 4, holdSeconds: 2, exhaleSeconds: 4, restSeconds: 0, durationSeconds: 60, intensity: "Gentle", isBuiltIn: true, benefitLine: "1-minute mental reset"),
        SessionTemplate(id: "focus-3", title: "Deep Focus", moodCategory: "focus", inhaleSeconds: 6, holdSeconds: 4, exhaleSeconds: 6, restSeconds: 0, durationSeconds: 180, intensity: "Balanced", isBuiltIn: true, benefitLine: "Sustained focus for 3 min"),
        SessionTemplate(id: "focus-4", title: "Pre-Meeting", moodCategory: "focus", inhaleSeconds: 5, holdSeconds: 2, exhaleSeconds: 5, restSeconds: 0, durationSeconds: 60, intensity: "Gentle", isBuiltIn: true, benefitLine: "Before a meeting or call"),
        SessionTemplate(id: "focus-5", title: "Peak Focus", moodCategory: "focus", inhaleSeconds: 6, holdSeconds: 3, exhaleSeconds: 6, restSeconds: 1, durationSeconds: 300, intensity: "Strong", isBuiltIn: true, benefitLine: "5 minutes for deep work"),
        SessionTemplate(id: "focus-6", title: "Energy Clarity", moodCategory: "focus", inhaleSeconds: 4, holdSeconds: 2, exhaleSeconds: 4, restSeconds: 0, durationSeconds: 20, intensity: "Gentle", isBuiltIn: true, benefitLine: "20-second clarity boost"),
        SessionTemplate(id: "focus-7", title: "Steady Mind", moodCategory: "focus", inhaleSeconds: 5, holdSeconds: 2, exhaleSeconds: 5, restSeconds: 0, durationSeconds: 120, intensity: "Balanced", isBuiltIn: true, benefitLine: "Steady rhythm for thinking"),
        SessionTemplate(id: "focus-8", title: "Flow State", moodCategory: "focus", inhaleSeconds: 6, holdSeconds: 2, exhaleSeconds: 6, restSeconds: 0, durationSeconds: 240, intensity: "Strong", isBuiltIn: true, benefitLine: "Enter flow with breath"),
    ]

    static let sleep: [SessionTemplate] = [
        SessionTemplate(id: "sleep-1", title: "4-7-8 Downshift", moodCategory: "sleep", inhaleSeconds: 4, holdSeconds: 7, exhaleSeconds: 8, restSeconds: 0, durationSeconds: 120, intensity: "Gentle", isBuiltIn: true, benefitLine: "Classic wind-down pattern"),
        SessionTemplate(id: "sleep-2", title: "Sleep Prep", moodCategory: "sleep", inhaleSeconds: 4, holdSeconds: 4, exhaleSeconds: 8, restSeconds: 0, durationSeconds: 180, intensity: "Gentle", isBuiltIn: true, benefitLine: "Prepare body for sleep"),
        SessionTemplate(id: "sleep-3", title: "Night Calm", moodCategory: "sleep", inhaleSeconds: 4, holdSeconds: 6, exhaleSeconds: 8, restSeconds: 0, durationSeconds: 60, intensity: "Gentle", isBuiltIn: true, benefitLine: "Quick 1-min wind-down"),
        SessionTemplate(id: "sleep-4", title: "Deep Sleep Prep", moodCategory: "sleep", inhaleSeconds: 4, holdSeconds: 7, exhaleSeconds: 8, restSeconds: 0, durationSeconds: 300, intensity: "Balanced", isBuiltIn: true, benefitLine: "5 minutes to drift off"),
        SessionTemplate(id: "sleep-5", title: "Twilight", moodCategory: "sleep", inhaleSeconds: 3, holdSeconds: 5, exhaleSeconds: 7, restSeconds: 0, durationSeconds: 120, intensity: "Gentle", isBuiltIn: true, benefitLine: "Soft transition to sleep"),
        SessionTemplate(id: "sleep-6", title: "20-Second Wind", moodCategory: "sleep", inhaleSeconds: 4, holdSeconds: 2, exhaleSeconds: 6, restSeconds: 0, durationSeconds: 20, intensity: "Gentle", isBuiltIn: true, benefitLine: "Instant wind-down"),
        SessionTemplate(id: "sleep-7", title: "Slumber Rhythm", moodCategory: "sleep", inhaleSeconds: 4, holdSeconds: 7, exhaleSeconds: 8, restSeconds: 0, durationSeconds: 240, intensity: "Balanced", isBuiltIn: true, benefitLine: "Extended 4-7-8 practice"),
        SessionTemplate(id: "sleep-8", title: "Restful Night", moodCategory: "sleep", inhaleSeconds: 4, holdSeconds: 6, exhaleSeconds: 8, restSeconds: 1, durationSeconds: 300, intensity: "Strong", isBuiltIn: true, benefitLine: "Full 5-min sleep prep"),
    ]

    static let recharge: [SessionTemplate] = [
        SessionTemplate(id: "recharge-1", title: "Recharge Pulses", moodCategory: "recharge", inhaleSeconds: 2, holdSeconds: 0, exhaleSeconds: 2, restSeconds: 0, durationSeconds: 60, intensity: "Strong", isBuiltIn: true, benefitLine: "Short intense cycles"),
        SessionTemplate(id: "recharge-2", title: "Energy Boost", moodCategory: "recharge", inhaleSeconds: 3, holdSeconds: 1, exhaleSeconds: 3, restSeconds: 0, durationSeconds: 60, intensity: "Balanced", isBuiltIn: true, benefitLine: "1-minute energy reset"),
        SessionTemplate(id: "recharge-3", title: "Quick Revive", moodCategory: "recharge", inhaleSeconds: 2, holdSeconds: 0, exhaleSeconds: 2, restSeconds: 0, durationSeconds: 20, intensity: "Strong", isBuiltIn: true, benefitLine: "20-second pulse"),
        SessionTemplate(id: "recharge-4", title: "Power Breath", moodCategory: "recharge", inhaleSeconds: 4, holdSeconds: 2, exhaleSeconds: 4, restSeconds: 0, durationSeconds: 120, intensity: "Balanced", isBuiltIn: true, benefitLine: "2 minutes to reset fatigue"),
        SessionTemplate(id: "recharge-5", title: "Full Recharge", moodCategory: "recharge", inhaleSeconds: 3, holdSeconds: 1, exhaleSeconds: 3, restSeconds: 0, durationSeconds: 300, intensity: "Strong", isBuiltIn: true, benefitLine: "5-minute full reset"),
        SessionTemplate(id: "recharge-6", title: "Micro Boost", moodCategory: "recharge", inhaleSeconds: 2, holdSeconds: 0, exhaleSeconds: 2, restSeconds: 0, durationSeconds: 30, intensity: "Gentle", isBuiltIn: true, benefitLine: "30-second micro reset"),
        SessionTemplate(id: "recharge-7", title: "Afternoon Reset", moodCategory: "recharge", inhaleSeconds: 3, holdSeconds: 2, exhaleSeconds: 3, restSeconds: 0, durationSeconds: 180, intensity: "Balanced", isBuiltIn: true, benefitLine: "Midday energy restore"),
        SessionTemplate(id: "recharge-8", title: "Peak Energy", moodCategory: "recharge", inhaleSeconds: 2, holdSeconds: 1, exhaleSeconds: 2, restSeconds: 0, durationSeconds: 120, intensity: "Strong", isBuiltIn: true, benefitLine: "Fast pulses for alertness"),
    ]
}
