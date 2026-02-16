//
//  AppState.swift
//  DF866w
//

import SwiftUI
import SwiftData

@Observable
final class AppState {
    var showOnboarding: Bool = false
    var container: ModelContainer?

    func checkOnboarding(container: ModelContainer) {
        self.container = container
        let prefs = PreferencesService(container: container).getOrCreatePreferences()
        showOnboarding = !prefs.hasCompletedOnboarding
    }

    func finishOnboarding() {
        showOnboarding = false
    }
}
