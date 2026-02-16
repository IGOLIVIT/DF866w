//
//  InsightsView.swift
//  DF866w
//

import SwiftUI
import SwiftData

struct InsightsView: View {
    @Environment(\.modelContext) private var modelContext
    private var data: InsightsData {
        InsightsService.compute(modelContext: modelContext)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Insights")
                    .font(Theme.Typography.title)
                    .foregroundColor(Theme.Colors.primaryText)
                Text("Private to you. No analytics, no tracking.")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.secondaryText)
                insightsCards
            }
            .padding(Theme.Spacing.md)
        }
        .background(Theme.Colors.primaryBackground)
    }

    private var insightsCards: some View {
        VStack(spacing: Theme.Spacing.md) {
            InsightCard(
                title: "This week",
                value: "\(data.sessionsThisWeek) sessions",
                subtitle: "Sessions completed"
            )
            InsightCard(
                title: "Total time",
                value: "\(data.minutesTotal) min",
                subtitle: "All time"
            )
            InsightCard(
                title: "Most used mood",
                value: data.mostUsedMood.capitalized,
                subtitle: "Your go-to state"
            )
            InsightCard(
                title: "Average session",
                value: formatDuration(Int(data.averageSessionDurationSeconds)),
                subtitle: "Per session"
            )
            InsightCard(
                title: "Best streak",
                value: "\(data.bestStreak) days",
                subtitle: "Consecutive days with a session"
            )
        }
    }

    private func formatDuration(_ sec: Int) -> String {
        if sec < 60 { return "\(sec)s" }
        return "\(sec / 60) min"
    }
}

struct InsightCard: View {
    let title: String
    let value: String
    let subtitle: String

    var body: some View {
        CardSurface {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.secondaryText)
                Text(value)
                    .font(Theme.Typography.title2)
                    .foregroundColor(Theme.Colors.primaryText)
                Text(subtitle)
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.secondaryText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(title): \(value). \(subtitle)")
        }
    }
}

#Preview {
    InsightsView()
        .modelContainer(for: [SessionLog.self], inMemory: true)
}
