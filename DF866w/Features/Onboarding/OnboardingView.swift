//
//  OnboardingView.swift
//  DF866w
//

import SwiftUI
import SwiftData
import UserNotifications

struct OnboardingView: View {
    @State private var step: Int = 0
    @State private var selectedGoal: AppMood = .calm
    @State private var selectedIntensity: String = "Balanced"
    @State private var remindersEnabled: Bool = false
    @State private var requestedNotificationPermission: Bool = false
    var onComplete: () -> Void
    private let preferences: PreferencesService

    init(container: ModelContainer, onComplete: @escaping () -> Void) {
        self.onComplete = onComplete
        self.preferences = PreferencesService(container: container)
    }

    var body: some View {
        ZStack {
            Theme.Colors.primaryBackground.ignoresSafeArea()
            TabView(selection: $step) {
                welcomePage.tag(0)
                goalPage.tag(1)
                intensityPage.tag(2)
                remindersPage.tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.3), value: step)
        }
        .accessibilityElement(children: .contain)
    }

    private var welcomePage: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            Image(systemName: "wind")
                .font(.system(size: 64))
                .foregroundStyle(Theme.Colors.accent)
            Text("CalmPulse")
                .font(Theme.Typography.largeTitle)
                .foregroundColor(Theme.Colors.primaryText)
            Text("Switch your state in minutes.")
                .font(Theme.Typography.title3)
                .foregroundColor(Theme.Colors.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.lg)
            Spacer()
            PrimaryButton(title: "Get Started", action: { step = 1 })
                .padding(.horizontal, Theme.Spacing.lg)
                .padding(.bottom, Theme.Spacing.xl)
        }
        .accessibilityLabel("Welcome to CalmPulse. Switch your state in minutes.")
    }

    private var goalPage: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Text("What's your main goal?")
                .font(Theme.Typography.title)
                .foregroundColor(Theme.Colors.primaryText)
                .padding(.top, Theme.Spacing.xl)
            ForEach(AppMood.allCases) { mood in
                Button {
                    selectedGoal = mood
                } label: {
                    HStack(spacing: Theme.Spacing.md) {
                        Image(systemName: mood.iconName)
                            .font(.title2)
                            .foregroundStyle(Theme.Colors.accent)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(mood.displayName).font(Theme.Typography.headline).foregroundColor(Theme.Colors.primaryText)
                            Text(mood.shortDescription).font(Theme.Typography.caption).foregroundColor(Theme.Colors.secondaryText)
                        }
                        Spacer()
                        if selectedGoal == mood {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.Colors.accent)
                        }
                    }
                    .padding(Theme.Spacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: Theme.Radius.small)
                            .fill(selectedGoal == mood ? Theme.Colors.accentMuted.opacity(0.3) : Theme.Colors.cardSurface)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(mood.displayName). \(mood.shortDescription). \(selectedGoal == mood ? "Selected" : "")")
            }
            Spacer()
            PrimaryButton(title: "Continue", action: {
                preferences.updateMood(selectedGoal.rawValue)
                step = 2
            })
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .padding(.horizontal, Theme.Spacing.md)
    }

    private var intensityPage: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Text("Choose your intensity")
                .font(Theme.Typography.title)
                .foregroundColor(Theme.Colors.primaryText)
                .padding(.top, Theme.Spacing.xl)
            Text("We'll suggest sessions that match.")
                .font(Theme.Typography.subheadline)
                .foregroundColor(Theme.Colors.secondaryText)
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(["Gentle", "Balanced", "Strong"], id: \.self) { level in
                    Button {
                        selectedIntensity = level
                    } label: {
                        HStack {
                            Text(level).font(Theme.Typography.headline).foregroundColor(Theme.Colors.primaryText)
                            Spacer()
                            if selectedIntensity == level {
                                Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.Colors.accent)
                            }
                        }
                        .padding(Theme.Spacing.md)
                        .background(
                            RoundedRectangle(cornerRadius: Theme.Radius.small)
                                .fill(selectedIntensity == level ? Theme.Colors.accentMuted.opacity(0.3) : Theme.Colors.cardSurface)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
            Spacer()
            PrimaryButton(title: "Continue", action: {
                preferences.updateIntensity(selectedIntensity)
                step = 3
            })
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.xl)
        }
    }

    private var remindersPage: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Text("Reminders (optional)")
                .font(Theme.Typography.title)
                .foregroundColor(Theme.Colors.primaryText)
                .padding(.top, Theme.Spacing.xl)
            Text("We can remind you to take a short breath break. You can change this anytime in Settings.")
                .font(Theme.Typography.subheadline)
                .foregroundColor(Theme.Colors.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Toggle(isOn: $remindersEnabled) {
                Text("Enable reminders").font(Theme.Typography.body).foregroundColor(Theme.Colors.primaryText)
            }
            .tint(Theme.Colors.accent)
            .padding()
            .onChange(of: remindersEnabled) { _, newValue in
                if newValue, !requestedNotificationPermission {
                    UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in
                        DispatchQueue.main.async { requestedNotificationPermission = true }
                    }
                }
                preferences.updateRemindersEnabled(newValue)
            }
            Spacer()
            PrimaryButton(title: "Start CalmPulse", action: finishOnboarding)
                .padding(.horizontal, Theme.Spacing.lg)
                .padding(.bottom, Theme.Spacing.xl)
        }
        .padding(.horizontal, Theme.Spacing.md)
    }

    private func finishOnboarding() {
        preferences.updateOnboardingCompleted(true)
        onComplete()
    }
}
