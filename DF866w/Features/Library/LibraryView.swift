//
//  LibraryView.swift
//  DF866w
//

import SwiftUI
import SwiftData

struct LibraryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SessionTemplate.moodCategory) private var allTemplates: [SessionTemplate]
    @State private var selectedMoodFilter: AppMood?
    @State private var selectedTemplate: SessionTemplate?
    @State private var showPlayer = false

    var body: some View {
        NavigationSplitView {
            List(AppMood.allCases, id: \.self) { mood in
                Button {
                    selectedMoodFilter = mood
                } label: {
                    HStack {
                        Image(systemName: mood.iconName)
                            .foregroundStyle(Theme.Colors.accent)
                        Text(mood.displayName)
                            .foregroundColor(Theme.Colors.primaryText)
                        Spacer()
                        Text("\(templates(for: mood).count)")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.secondaryText)
                    }
                }
                .accessibilityLabel("\(mood.displayName), \(templates(for: mood).count) sessions")
            }
            .navigationTitle("Library")
        } detail: {
            if let mood = selectedMoodFilter ?? AppMood.allCases.first {
                LibraryDetailView(
                    mood: mood,
                    templates: templates(for: mood),
                    onSelect: { t in
                        selectedTemplate = t
                        showPlayer = true
                    }
                )
            } else {
                ContentUnavailableView(
                    "Choose a category",
                    systemImage: "book.closed",
                    description: Text("Select Calm, Focus, Sleep, or Recharge.")
                )
            }
        }
        .fullScreenCover(isPresented: $showPlayer) {
            if let t = selectedTemplate {
                SessionPlayerView(template: t, onDismiss: {
                    showPlayer = false
                    selectedTemplate = nil
                })
            }
        }
    }

    private func templates(for mood: AppMood) -> [SessionTemplate] {
        allTemplates.filter { $0.moodCategory == mood.rawValue }
    }
}

struct LibraryDetailView: View {
    let mood: AppMood
    let templates: [SessionTemplate]
    let onSelect: (SessionTemplate) -> Void

    var body: some View {
        List(templates, id: \.id) { t in
            Button {
                onSelect(t)
            } label: {
                LibrarySessionRow(template: t)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(t.title). \(t.benefitLine). \(t.durationSeconds) seconds. \(t.intensity).")
        }
        .navigationTitle(mood.displayName)
    }
}

struct LibrarySessionRow: View {
    let template: SessionTemplate

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            RoundedRectangle(cornerRadius: Theme.Radius.small)
                .fill(Theme.Colors.accentMuted.opacity(0.5))
                .frame(width: 56, height: 56)
                .overlay(
                    Image(systemName: "wind")
                        .foregroundStyle(Theme.Colors.accent)
                )
            VStack(alignment: .leading, spacing: 4) {
                Text(template.title)
                    .font(Theme.Typography.headline)
                    .foregroundColor(Theme.Colors.primaryText)
                Text(template.benefitLine)
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.secondaryText)
                HStack(spacing: Theme.Spacing.xs) {
                    Text(formatDuration(template.durationSeconds))
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.secondaryText)
                    Text("•")
                    Text(template.intensity)
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.secondaryText)
                }
            }
            Spacer()
            Image(systemName: "play.circle.fill")
                .foregroundStyle(Theme.Colors.accent)
        }
        .padding(.vertical, Theme.Spacing.xs)
    }

    private func formatDuration(_ sec: Int) -> String {
        if sec < 60 { return "\(sec) sec" }
        return "\(sec / 60) min"
    }
}

#Preview {
    LibraryView()
        .modelContainer(for: [SessionTemplate.self], inMemory: true)
}
