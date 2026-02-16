//
//  SessionsTabView.swift
//  DF866w
//

import SwiftUI
import SwiftData

struct SessionsTabView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var showPlayer = false
    @State private var selectedTemplate: SessionTemplate?
    @State private var showCustomBuilder = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    quickAccessSection
                    sessionTypesSection
                }
                .padding(Theme.Spacing.md)
            }
            .navigationTitle("Sessions")
            .background(Theme.Colors.primaryBackground)
            .fullScreenCover(isPresented: $showPlayer) {
                if let t = selectedTemplate {
                    SessionPlayerView(template: t, onDismiss: {
                        showPlayer = false
                        selectedTemplate = nil
                    })
                }
            }
            .sheet(isPresented: $showCustomBuilder) {
                CustomSessionBuilderView { template in
                    modelContext.insert(template)
                    try? modelContext.save()
                    selectedTemplate = template
                    showCustomBuilder = false
                    showPlayer = true
                }
            }
        }
    }

    private var quickAccessSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Quick start")
                .font(Theme.Typography.title3)
                .foregroundColor(Theme.Colors.primaryText)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Theme.Spacing.sm) {
                quickCard("Box Breathing", "4-4-4-4", mood: "calm", pattern: (4, 4, 4, 4), duration: 120)
                quickCard("Calm Breath", "4-0-6-0", mood: "calm", pattern: (4, 0, 6, 0), duration: 120)
                quickCard("Focus", "6-2-6-0", mood: "focus", pattern: (6, 2, 6, 0), duration: 120)
                quickCard("4-7-8 Sleep", "Wind down", mood: "sleep", pattern: (4, 7, 8, 0), duration: 120)
                quickCard("Recharge", "Short pulses", mood: "recharge", pattern: (2, 0, 2, 0), duration: 60)
            }
        }
    }

    private func quickCard(_ title: String, _ subtitle: String, mood: String, pattern: (Int, Int, Int, Int), duration: Int) -> some View {
        Button {
            let t = SessionTemplate(
                id: UUID().uuidString,
                title: title,
                moodCategory: mood,
                inhaleSeconds: pattern.0,
                holdSeconds: pattern.1,
                exhaleSeconds: pattern.2,
                restSeconds: pattern.3,
                durationSeconds: duration,
                intensity: "Balanced",
                isBuiltIn: false,
                benefitLine: subtitle
            )
            selectedTemplate = t
            showPlayer = true
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(Theme.Typography.headline)
                    .foregroundColor(Theme.Colors.primaryText)
                    .lineLimit(1)
                Text(subtitle)
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.secondaryText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Theme.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.small)
                    .fill(Theme.Colors.cardSurface)
            )
        }
        .buttonStyle(.plain)
    }

    private var sessionTypesSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Custom session")
                .font(Theme.Typography.title3)
                .foregroundColor(Theme.Colors.primaryText)
            Button {
                showCustomBuilder = true
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(Theme.Colors.accent)
                    Text("Build your own")
                        .font(Theme.Typography.headline)
                        .foregroundColor(Theme.Colors.primaryText)
                    Spacer()
                }
                .padding(Theme.Spacing.md)
                .background(
                    RoundedRectangle(cornerRadius: Theme.Radius.small)
                        .fill(Theme.Colors.cardSurface)
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Build your own session")
        }
    }
}

struct CustomSessionBuilderView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var inhale: Int = 4
    @State private var hold: Int = 0
    @State private var exhale: Int = 6
    @State private var rest: Int = 0
    @State private var totalMinutes: Int = 2
    @State private var vibrationCues: Bool = true
    let onBuild: (SessionTemplate) -> Void

    private var totalSeconds: Int { totalMinutes * 60 }
    private var isValid: Bool {
        (inhale + hold + exhale + rest) > 0 && totalMinutes >= 1
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Breath pattern (seconds)") {
                    Stepper("Inhale: \(inhale)s", value: $inhale, in: 1...20)
                    Stepper("Hold: \(hold)s", value: $hold, in: 0...20)
                    Stepper("Exhale: \(exhale)s", value: $exhale, in: 1...20)
                    Stepper("Rest: \(rest)s", value: $rest, in: 0...20)
                }
                Section("Duration") {
                    Picker("Total", selection: $totalMinutes) {
                        ForEach([1, 2, 3, 5], id: \.self) { m in
                            Text("\(m) min").tag(m)
                        }
                    }
                }
                Section("Options") {
                    Toggle("Vibration cues", isOn: $vibrationCues)
                }
            }
            .navigationTitle("Custom Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Start") {
                        let t = SessionTemplate(
                            id: UUID().uuidString,
                            title: "Custom",
                            moodCategory: "custom",
                            inhaleSeconds: inhale,
                            holdSeconds: hold,
                            exhaleSeconds: exhale,
                            restSeconds: rest,
                            durationSeconds: totalSeconds,
                            intensity: "Balanced",
                            isBuiltIn: false,
                            benefitLine: "Your custom pattern"
                        )
                        onBuild(t)
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}

#Preview {
    SessionsTabView()
        .modelContainer(for: [SessionTemplate.self], inMemory: true)
}
