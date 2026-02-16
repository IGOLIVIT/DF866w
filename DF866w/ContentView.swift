//
//  ContentView.swift
//  DF866w
//
//  CalmPulse – root: onboarding or main tab flow.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var appState = AppState()
    private let container = PersistenceController.shared

    var body: some View {
        Group {
            if appState.showOnboarding {
                OnboardingView(container: container) {
                    appState.finishOnboarding()
                }
            } else {
                MainTabView()
                    .preferredColorScheme(preferredColorScheme)
            }
        }
        .onAppear {
            appState.checkOnboarding(container: container)
        }
    }

    private var preferredColorScheme: ColorScheme? {
        let p = PreferencesService(container: container).getOrCreatePreferences()
        switch p.themeMode {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            SessionsTabView()
                .tabItem {
                    Label("Sessions", systemImage: "wind")
                }
            LibraryView()
                .tabItem {
                    Label("Library", systemImage: "book.fill")
                }
            NavigationStack {
                InsightsView()
            }
            .tabItem {
                Label("Insights", systemImage: "chart.bar.fill")
            }
            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Label("Settings", systemImage: "gearshape.fill")
            }
        }
        .tint(Theme.Colors.accent)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [SessionTemplate.self, SessionLog.self, UserPreferences.self], inMemory: true)
}
