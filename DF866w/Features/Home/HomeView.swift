//
//  HomeView.swift
//  DF866w
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedMood: AppMood = .calm
    @State private var showSessionPlayer: Bool = false
    @State private var sessionToPlay: SessionTemplate?
    @State private var quickDuration: Int = 60
    @Namespace private var moodNamespace

    private var preferences: PreferencesService {
        PreferencesService(container: PersistenceController.shared)
    }
    private var isDark: Bool { colorScheme == .dark }
    private var reduceMotion: Bool {
        UIAccessibility.isReduceMotionEnabled
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                headerSection
                moodSelector
                emergencyCalmButton
                quickResetSection
                todayPlanSection
                streakSection
            }
            .padding(Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(backgroundGradient)
        .onAppear {
            if let mood = AppMood(rawValue: preferences.getOrCreatePreferences().selectedMood) {
                selectedMood = mood
            }
        }
        .onChange(of: selectedMood) { _, newValue in
            preferences.updateMood(newValue.rawValue)
        }
        .fullScreenCover(isPresented: $showSessionPlayer) {
            if let template = sessionToPlay {
                SessionPlayerView(
                    template: template,
                    onDismiss: {
                        showSessionPlayer = false
                        sessionToPlay = nil
                    }
                )
            }
        }
    }

    private var backgroundGradient: some View {
        LinearGradient(
            colors: selectedMood.gradient(isDark: isDark),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .opacity(0.4)
        .overlay(Theme.Colors.primaryBackground.opacity(0.85))
        .ignoresSafeArea()
    }

    private var headerSection: some View {
        Text("How do you feel right now?")
            .font(Theme.Typography.title)
            .foregroundColor(Theme.Colors.primaryText)
            .accessibilityAddTraits(.isHeader)
    }

    private var moodSelector: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(AppMood.allCases) { mood in
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        selectedMood = mood
                    }
                } label: {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Image(systemName: mood.iconName)
                            .font(.title2)
                        Text(mood.displayName)
                            .font(Theme.Typography.caption)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundColor(selectedMood == mood ? Theme.Colors.accent : Theme.Colors.secondaryText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(
                        RoundedRectangle(cornerRadius: Theme.Radius.small)
                            .fill(selectedMood == mood ? Theme.Colors.accentMuted.opacity(0.4) : Theme.Colors.cardSurface.opacity(0.6))
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(mood.displayName). \(selectedMood == mood ? "Selected" : "Not selected")")
            }
        }
    }

    private var emergencyCalmButton: some View {
        Button {
            startQuickSession(20)
        } label: {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundStyle(Theme.Colors.accent)
                Text("Emergency Calm")
                    .font(Theme.Typography.headline)
                    .foregroundColor(Theme.Colors.primaryText)
                Spacer()
                Text("20 sec")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.secondaryText)
            }
            .padding(Theme.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.medium)
                    .fill(Theme.Colors.cardSurface)
                    .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 2)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Emergency Calm. 20 second session. Double tap to start.")
    }

    private var quickResetSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Quick Reset")
                .font(Theme.Typography.title3)
                .foregroundColor(Theme.Colors.primaryText)
            Text(bestSuggestionText())
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.secondaryText)
            HStack(spacing: Theme.Spacing.xs) {
                ForEach([20, 60, 180, 300], id: \.self) { sec in
                    Button(durationLabel(sec)) {
                        startQuickSession(sec)
                    }
                    .font(Theme.Typography.callout)
                    .foregroundColor(Theme.Colors.primaryText)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(
                        RoundedRectangle(cornerRadius: Theme.Radius.small)
                            .fill(Theme.Colors.cardSurface)
                    )
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(Theme.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.medium)
                .fill(Theme.Colors.cardSurface.opacity(0.8))
        )
    }

    private var todayPlanSection: some View {
        TodayPlanSection(
            mood: selectedMood,
            onSelectSession: { template in
                sessionToPlay = template
                showSessionPlayer = true
            }
        )
    }

    private var streakSection: some View {
        StreakCardView()
    }

    private func bestSuggestionText() -> String {
        "Best for \(selectedMood.displayName) right now"
    }

    private func durationLabel(_ sec: Int) -> String {
        if sec < 60 { return "\(sec) sec" }
        if sec < 3600 { return "\(sec / 60) min" }
        return "\(sec / 3600) hr"
    }

    private func startQuickSession(_ durationSeconds: Int) {
        let template = bestQuickSession(durationSeconds: durationSeconds)
        sessionToPlay = template
        showSessionPlayer = true
    }

    private func bestQuickSession(durationSeconds: Int) -> SessionTemplate {
        let descriptor = FetchDescriptor<SessionTemplate>(
            predicate: #Predicate { $0.moodCategory == selectedMood.rawValue && $0.durationSeconds <= durationSeconds + 30 }
        )
        let list = (try? modelContext.fetch(descriptor)) ?? []
        let sorted = list.sorted { abs($0.durationSeconds - durationSeconds) < abs($1.durationSeconds - durationSeconds) }
        if let match = sorted.first {
            return match
        }
        let anyDescriptor = FetchDescriptor<SessionTemplate>(
            predicate: #Predicate { $0.moodCategory == selectedMood.rawValue }
        )
        let anyList = (try? modelContext.fetch(anyDescriptor)) ?? []
        let withDuration = anyList.filter { $0.durationSeconds >= durationSeconds - 30 && $0.durationSeconds <= durationSeconds + 60 }
        if let t = withDuration.first ?? anyList.first {
            return t
        }
        return BuiltInSessions.calm.first!
    }
}

private struct TodayPlanSection: View {
    let mood: AppMood
    let onSelectSession: (SessionTemplate) -> Void
    @Environment(\.modelContext) private var modelContext
    @Query private var templates: [SessionTemplate]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Text("Today plan")
                    .font(Theme.Typography.title3)
                    .foregroundColor(Theme.Colors.primaryText)
                Spacer()
                todayProgressView
            }
            let recommended = recommendedSessions
            if recommended.isEmpty {
                Text("Complete a session to see your plan progress.")
                    .font(Theme.Typography.subheadline)
                    .foregroundColor(Theme.Colors.secondaryText)
                    .padding(.vertical, Theme.Spacing.sm)
            } else {
                ForEach(recommended.prefix(3), id: \.id) { t in
                    Button {
                        onSelectSession(t)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(t.title).font(Theme.Typography.headline).foregroundColor(Theme.Colors.primaryText)
                                Text(t.benefitLine).font(Theme.Typography.caption).foregroundColor(Theme.Colors.secondaryText)
                            }
                            Spacer()
                            Text(formatDuration(t.durationSeconds))
                                .font(Theme.Typography.caption)
                                .foregroundColor(Theme.Colors.secondaryText)
                        }
                        .padding(Theme.Spacing.sm)
                        .background(
                            RoundedRectangle(cornerRadius: Theme.Radius.small)
                                .fill(Theme.Colors.secondaryBackground)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(Theme.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.medium)
                .fill(Theme.Colors.cardSurface.opacity(0.8))
        )
    }

    private var todayProgressView: some View {
        let completed = todayCompletedCount
        let total = 3
        return HStack(spacing: 4) {
            Text("\(completed)/\(total)")
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.secondaryText)
            Circle()
                .stroke(Theme.Colors.divider, lineWidth: 2)
                .frame(width: 24, height: 24)
                .overlay(
                    Circle()
                        .trim(from: 0, to: CGFloat(completed) / CGFloat(max(1, total)))
                        .stroke(Theme.Colors.accent, lineWidth: 2)
                        .rotationEffect(.degrees(-90))
                )
        }
    }

    private var recommendedSessions: [SessionTemplate] {
        templates.filter { $0.moodCategory == mood.rawValue }
            .sorted { $0.durationSeconds < $1.durationSeconds }
    }

    private var todayCompletedCount: Int {
        let descriptor = FetchDescriptor<SessionLog>()
        let logs = (try? modelContext.fetch(descriptor)) ?? []
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: Date())
        return logs.filter { ($0.completedAt ?? .distantPast) >= startOfToday }.count
    }

    private func formatDuration(_ sec: Int) -> String {
        if sec < 60 { return "\(sec)s" }
        return "\(sec / 60) min"
    }
}

private struct StreakCardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var logs: [SessionLog]

    var body: some View {
        let streak = StreakService.currentStreak(logs: logs)
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: "flame.fill")
                .foregroundStyle(Theme.Colors.accent)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(streak) day streak")
                    .font(Theme.Typography.headline)
                    .foregroundColor(Theme.Colors.primaryText)
                Text("Days with at least one session. No pressure — every breath counts.")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.secondaryText)
            }
            Spacer()
        }
        .padding(Theme.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.medium)
                .fill(Theme.Colors.cardSurface.opacity(0.8))
        )
        .accessibilityLabel("\(streak) day streak. Days with at least one session.")
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [SessionTemplate.self, SessionLog.self, UserPreferences.self], inMemory: true)
}
