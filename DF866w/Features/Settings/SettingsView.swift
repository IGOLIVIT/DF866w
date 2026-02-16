//
//  SettingsView.swift
//  DF866w
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var appTheme: String = "system"
    @State private var reduceMotionOverride: Bool = false
    @State private var hapticsEnabled: Bool = true
    @State private var defaultSoundscape: String = "none"
    @State private var zenMode: Bool = false
    @State private var showReminders = false
    @State private var showResetConfirmation = false
    @State private var showExportSheet = false
    @State private var exportURL: URL?
    private var prefsService: PreferencesService {
        PreferencesService(container: PersistenceController.shared)
    }

    var body: some View {
        settingsContent
            .onAppear {
                let p = prefsService.getOrCreatePreferences()
                appTheme = p.themeMode
                reduceMotionOverride = p.reduceMotionOverride
                hapticsEnabled = p.hapticsEnabled
                defaultSoundscape = p.defaultSoundscape
                zenMode = p.zenModeEnabled
            }
    }

    private var settingsContent: some View {
        List {
            themeSection
            accessibilitySection
            sessionSection
            remindersSection
            dataSection
            privacySection
        }
        .navigationTitle("Settings")
        .background(Theme.Colors.primaryBackground)
        .sheet(isPresented: $showReminders) {
            RemindersSettingsView()
        }
        .confirmationDialog("Reset progress?", isPresented: $showResetConfirmation) {
            Button("Reset", role: .destructive) {
                resetProgress()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will delete all session logs and reset streaks. Your session library will remain.")
        }
        .sheet(isPresented: $showExportSheet) {
            if let url = exportURL {
                ShareSheet(items: [url])
            }
        }
    }

    private var themeSection: some View {
        Section("Appearance") {
            Picker("Theme", selection: $appTheme) {
                Text("System").tag("system")
                Text("Light").tag("light")
                Text("Dark").tag("dark")
            }
            .onChange(of: appTheme) { _, v in
                prefsService.updateThemeMode(v)
            }
        }
    }

    private var accessibilitySection: some View {
        Section("Accessibility") {
            Toggle("Reduce Motion", isOn: $reduceMotionOverride)
                .onChange(of: reduceMotionOverride) { _, v in
                    prefsService.updateReduceMotionOverride(v)
                }
        }
    }

    private var sessionSection: some View {
        Section("Session") {
            Toggle("Haptics", isOn: $hapticsEnabled)
                .onChange(of: hapticsEnabled) { _, v in
                    prefsService.updateHapticsEnabled(v)
                }
            Picker("Default soundscape", selection: $defaultSoundscape) {
                ForEach(SoundscapeKind.allCases, id: \.rawValue) { k in
                    Text(k.displayName).tag(k.rawValue)
                }
            }
            .onChange(of: defaultSoundscape) { _, v in
                prefsService.updateDefaultSoundscape(v)
            }
            Toggle("Zen Mode (hide text during session)", isOn: $zenMode)
                .onChange(of: zenMode) { _, v in
                    prefsService.updateZenMode(v)
                }
        }
    }

    private var remindersSection: some View {
        Section("Reminders") {
            Button("Manage reminders") {
                showReminders = true
            }
            .foregroundColor(Theme.Colors.primaryText)
        }
    }

    private var dataSection: some View {
        Section("Data") {
            Button("Export data") {
                exportData()
                showExportSheet = true
            }
            .foregroundColor(Theme.Colors.primaryText)
            Button("Reset progress", role: .destructive) {
                showResetConfirmation = true
            }
        }
    }

    private var privacySection: some View {
        Section("Privacy") {
            Text("CalmPulse stores all data on your device. We don't collect analytics or send any data to external servers. Insights are computed locally.")
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.secondaryText)
        }
    }

    private func resetProgress() {
        let descriptor = FetchDescriptor<SessionLog>()
        let logs = (try? modelContext.fetch(descriptor)) ?? []
        for log in logs {
            modelContext.delete(log)
        }
        try? modelContext.save()
    }

    private func exportData() {
        let descriptor = FetchDescriptor<SessionLog>()
        let logs = (try? modelContext.fetch(descriptor)) ?? []
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let dict = ["logs": logs.map { log in
            [
                "id": log.id,
                "templateId": log.templateId ?? "",
                "startedAt": ISO8601DateFormatter().string(from: log.startedAt),
                "completedAt": log.completedAt.map { ISO8601DateFormatter().string(from: $0) } ?? "",
                "durationSeconds": log.durationSeconds,
                "moodAtStart": log.moodAtStart,
                "soundscapeUsed": log.soundscapeUsed,
                "wasGuided": log.wasGuided
            ] as [String: Any]
        }]
        guard let data = try? JSONSerialization.data(withJSONObject: dict) else { return }
        let temp = FileManager.default.temporaryDirectory.appendingPathComponent("CalmPulse_export_\(Date().timeIntervalSince1970).json")
        try? data.write(to: temp)
        exportURL = temp
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct RemindersSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var reminderService = ReminderService()
    @State private var morningTime: Date = Date()
    @State private var middayTime: Date = Date()
    @State private var eveningTime: Date = Date()
    @State private var morningOn: Bool = false
    @State private var middayOn: Bool = false
    @State private var eveningOn: Bool = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Morning reset") {
                    Toggle("Enable", isOn: $morningOn)
                    if morningOn {
                        DatePicker("Time", selection: $morningTime, displayedComponents: .hourAndMinute)
                    }
                }
                Section("Midday focus") {
                    Toggle("Enable", isOn: $middayOn)
                    if middayOn {
                        DatePicker("Time", selection: $middayTime, displayedComponents: .hourAndMinute)
                    }
                }
                Section("Evening wind-down") {
                    Toggle("Enable", isOn: $eveningOn)
                    if eveningOn {
                        DatePicker("Time", selection: $eveningTime, displayedComponents: .hourAndMinute)
                    }
                }
            }
            .navigationTitle("Reminders")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        if morningOn || middayOn || eveningOn {
                            reminderService.requestPermissionIfNeeded { _ in }
                        }
                        reminderService.morningTime = morningTime
                        reminderService.middayTime = middayTime
                        reminderService.eveningTime = eveningTime
                        reminderService.morningEnabled = morningOn
                        reminderService.middayEnabled = middayOn
                        reminderService.eveningEnabled = eveningOn
                        reminderService.applyAll()
                        dismiss()
                    }
                }
            }
            .onAppear {
                morningTime = reminderService.morningTime
                middayTime = reminderService.middayTime
                eveningTime = reminderService.eveningTime
                morningOn = reminderService.morningEnabled
                middayOn = reminderService.middayEnabled
                eveningOn = reminderService.eveningEnabled
            }
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
            .modelContainer(for: [SessionLog.self, UserPreferences.self], inMemory: true)
    }
}
