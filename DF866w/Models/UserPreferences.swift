//
//  UserPreferences.swift
//  DF866w
//

import Foundation
import SwiftData

@Model
final class UserPreferences {
    @Attribute(.unique) var id: String
    var selectedMood: String
    var intensityPreference: String
    var zenModeEnabled: Bool
    var remindersEnabled: Bool
    var defaultSoundscape: String
    var hapticsEnabled: Bool
    var hasCompletedOnboarding: Bool
    var themeMode: String // system, light, dark
    var reduceMotionOverride: Bool

    init(
        id: String = "default",
        selectedMood: String = "calm",
        intensityPreference: String = "Balanced",
        zenModeEnabled: Bool = false,
        remindersEnabled: Bool = false,
        defaultSoundscape: String = "none",
        hapticsEnabled: Bool = true,
        hasCompletedOnboarding: Bool = false,
        themeMode: String = "system",
        reduceMotionOverride: Bool = false
    ) {
        self.id = id
        self.selectedMood = selectedMood
        self.intensityPreference = intensityPreference
        self.zenModeEnabled = zenModeEnabled
        self.remindersEnabled = remindersEnabled
        self.defaultSoundscape = defaultSoundscape
        self.hapticsEnabled = hapticsEnabled
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.themeMode = themeMode
        self.reduceMotionOverride = reduceMotionOverride
    }
}
