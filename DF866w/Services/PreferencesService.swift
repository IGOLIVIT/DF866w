//
//  PreferencesService.swift
//  DF866w
//

import Foundation
import SwiftData

@Observable
final class PreferencesService {
    private var container: ModelContainer
    private var context: ModelContext { container.mainContext }

    init(container: ModelContainer) {
        self.container = container
    }

    func fetchPreferences() -> UserPreferences? {
        var descriptor = FetchDescriptor<UserPreferences>()
        descriptor.fetchLimit = 1
        return try? context.fetch(descriptor).first
    }

    func getOrCreatePreferences() -> UserPreferences {
        if let p = fetchPreferences() { return p }
        let p = UserPreferences()
        context.insert(p)
        try? context.save()
        return p
    }

    func updateOnboardingCompleted(_ value: Bool) {
        let p = getOrCreatePreferences()
        p.hasCompletedOnboarding = value
        try? context.save()
    }

    func updateMood(_ mood: String) {
        let p = getOrCreatePreferences()
        p.selectedMood = mood
        try? context.save()
    }

    func updateIntensity(_ intensity: String) {
        let p = getOrCreatePreferences()
        p.intensityPreference = intensity
        try? context.save()
    }

    func updateRemindersEnabled(_ value: Bool) {
        let p = getOrCreatePreferences()
        p.remindersEnabled = value
        try? context.save()
    }

    func updateZenMode(_ value: Bool) {
        let p = getOrCreatePreferences()
        p.zenModeEnabled = value
        try? context.save()
    }

    func updateDefaultSoundscape(_ value: String) {
        let p = getOrCreatePreferences()
        p.defaultSoundscape = value
        try? context.save()
    }

    func updateHapticsEnabled(_ value: Bool) {
        let p = getOrCreatePreferences()
        p.hapticsEnabled = value
        try? context.save()
    }

    func updateThemeMode(_ value: String) {
        let p = getOrCreatePreferences()
        p.themeMode = value
        try? context.save()
    }

    func updateReduceMotionOverride(_ value: Bool) {
        let p = getOrCreatePreferences()
        p.reduceMotionOverride = value
        try? context.save()
    }
}
