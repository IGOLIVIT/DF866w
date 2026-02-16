//
//  SessionTemplate.swift
//  DF866w
//
//  SwiftData model for breathing session templates.
//

import Foundation
import SwiftData

@Model
final class SessionTemplate {
    @Attribute(.unique) var id: String
    var title: String
    var moodCategory: String // calm, focus, sleep, recharge, custom
    var inhaleSeconds: Int
    var holdSeconds: Int
    var exhaleSeconds: Int
    var restSeconds: Int
    var durationSeconds: Int
    var intensity: String // Gentle, Balanced, Strong
    var isBuiltIn: Bool
    var benefitLine: String

    init(
        id: String,
        title: String,
        moodCategory: String,
        inhaleSeconds: Int,
        holdSeconds: Int,
        exhaleSeconds: Int,
        restSeconds: Int,
        durationSeconds: Int,
        intensity: String,
        isBuiltIn: Bool,
        benefitLine: String
    ) {
        self.id = id
        self.title = title
        self.moodCategory = moodCategory
        self.inhaleSeconds = inhaleSeconds
        self.holdSeconds = holdSeconds
        self.exhaleSeconds = exhaleSeconds
        self.restSeconds = restSeconds
        self.durationSeconds = durationSeconds
        self.intensity = intensity
        self.isBuiltIn = isBuiltIn
        self.benefitLine = benefitLine
    }
}
