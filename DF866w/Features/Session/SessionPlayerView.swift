//
//  SessionPlayerView.swift
//  DF866w
//

import SwiftUI
import SwiftData

struct SessionPlayerView: View {
    let template: SessionTemplate
    let onDismiss: () -> Void
    @Environment(\.modelContext) private var modelContext
    @State private var runner: SessionRunner?
    @State private var soundscape: SoundscapeKind = .none
    @State private var lastAnnouncedPhase: BreathingPhase.Kind?
    @State private var logId: String?
    @State private var sessionStartTime: Date?
    @State private var soundscapeService = SoundscapeService()
    @State private var haptics = HapticsService()
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    private var prefs: UserPreferences? {
        let s = PreferencesService(container: PersistenceController.shared)
        return s.getOrCreatePreferences()
    }

    private var showPhaseLabel: Bool { !(prefs?.zenModeEnabled ?? false) }
    private var useHaptics: Bool { prefs?.hapticsEnabled ?? true }

    var body: some View {
        ZStack {
            sessionBackground
            VStack(spacing: Theme.Spacing.lg) {
                if showPhaseLabel {
                    topBar
                }
                Spacer()
                orbAndPhase
                Spacer()
                if showPhaseLabel {
                    controlsBar
                }
            }
            .padding(Theme.Spacing.md)
        }
        .onAppear {
            startSession()
            soundscape = SoundscapeKind(rawValue: prefs?.defaultSoundscape ?? "none") ?? .none
            soundscapeService.play(soundscape)
        }
        .onDisappear {
            runner?.end()
            soundscapeService.stop()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            runner?.didEnterBackground()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            runner?.didEnterForeground()
        }
    }

    private var sessionBackground: some View {
        Theme.Colors.primaryBackground.ignoresSafeArea()
    }

    private var topBar: some View {
        HStack {
            Button("End") {
                endSession(completed: false)
                onDismiss()
            }
            .foregroundColor(Theme.Colors.secondaryText)
            .accessibilityLabel("End session")
            Spacer()
            if let r = runner {
                Text(formatTime(r.elapsedSessionTime) + " / " + formatTime(r.timeline.totalDurationSeconds))
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.secondaryText)
                    .accessibilityLabel("Elapsed time")
            }
            Spacer()
            Color.clear.frame(width: 44, height: 44)
        }
    }

    private var orbAndPhase: some View {
        VStack(spacing: Theme.Spacing.lg) {
            if let r = runner, let (phase, progress) = r.currentPhase {
                if showPhaseLabel {
                    Text(phaseLabel(phase.kind))
                        .font(Theme.Typography.title)
                        .foregroundColor(Theme.Colors.primaryText)
                        .accessibilityLabel("Phase: \(phaseLabel(phase.kind))")
                }
                BreathingOrbView(
                    phase: phase.kind,
                    progress: progress,
                    reduceMotion: systemReduceMotion || (prefs?.reduceMotionOverride ?? false)
                )
            } else if runner?.isCompleted == true {
                VStack(spacing: Theme.Spacing.md) {
                    Text("Complete")
                        .font(Theme.Typography.title)
                        .foregroundColor(Theme.Colors.primaryText)
                    BreathingOrbView(phase: .exhale, progress: 1, reduceMotion: systemReduceMotion || (prefs?.reduceMotionOverride ?? false))
                    PrimaryButton(title: "Done", action: onDismiss)
                    .padding(.horizontal, Theme.Spacing.xl)
                }
            }
        }
        .onChange(of: runner?.isCompleted) { _, completed in
            if completed == true {
                endSession(completed: true)
            }
        }
        .onChange(of: runner?.currentPhase?.0.kind) { _, newKind in
            guard let k = newKind, useHaptics else { return }
            if k == .inhale { haptics.fireInhaleCue() }
            if k == .exhale { haptics.fireExhaleCue() }
        }
    }

    private var controlsBar: some View {
        HStack(spacing: Theme.Spacing.lg) {
            soundscapePicker
            if let r = runner, !r.isCompleted {
                Button {
                    if r.isPaused { r.resume() } else { r.pause() }
                } label: {
                    Image(systemName: r.isPaused ? "play.fill" : "pause.fill")
                        .font(.title2)
                        .foregroundColor(Theme.Colors.primaryText)
                }
                .accessibilityLabel(r.isPaused ? "Resume" : "Pause")
                Button {
                    r.end()
                    startSession()
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.title2)
                        .foregroundColor(Theme.Colors.primaryText)
                }
                .accessibilityLabel("Restart")
            }
        }
        .padding(Theme.Spacing.md)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: Theme.Radius.medium))
    }

    private var soundscapePicker: some View {
        Menu {
            ForEach(SoundscapeKind.allCases, id: \.rawValue) { kind in
                Button(kind.displayName) {
                    soundscape = kind
                    soundscapeService.play(kind)
                }
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "waveform")
                Text(soundscape.displayName)
                    .font(Theme.Typography.caption)
            }
            .foregroundColor(Theme.Colors.primaryText)
        }
        .accessibilityLabel("Soundscape: \(soundscape.displayName)")
    }

    private func phaseLabel(_ k: BreathingPhase.Kind) -> String {
        switch k {
        case .inhale: return "Inhale"
        case .hold: return "Hold"
        case .exhale: return "Exhale"
        case .rest: return "Rest"
        }
    }

    private func formatTime(_ t: TimeInterval) -> String {
        let m = Int(t) / 60
        let s = Int(t) % 60
        return String(format: "%d:%02d", m, s)
    }

    private func startSession() {
        let timeline = SessionEngine.buildTimeline(from: template)
        let r = SessionRunner(timeline: timeline)
        runner = r
        logId = UUID().uuidString
        sessionStartTime = Date()
        r.start()
    }

    private func endSession(completed: Bool) {
        runner?.end()
        guard let id = logId, let start = sessionStartTime else { return }
        let duration = completed ? template.durationSeconds : Int(runner?.elapsedSessionTime ?? 0)
        let log = SessionLog(
            id: id,
            templateId: template.id,
            startedAt: start,
            completedAt: completed ? Date() : nil,
            durationSeconds: duration,
            moodAtStart: template.moodCategory,
            soundscapeUsed: soundscape.rawValue,
            wasGuided: false
        )
        modelContext.insert(log)
        try? modelContext.save()
    }

    private func completeAndDismiss() {
        endSession(completed: true)
        onDismiss()
    }
}

struct BreathingOrbView: View {
    let phase: BreathingPhase.Kind
    let progress: Double
    let reduceMotion: Bool

    private var scale: CGFloat {
        if reduceMotion {
            return phase == .inhale ? 1.2 : (phase == .exhale ? 0.7 : 0.95)
        }
        switch phase {
        case .inhale: return 0.7 + 0.5 * progress
        case .hold: return 1.2
        case .exhale: return 1.2 - 0.5 * progress
        case .rest: return 0.7 + 0.25 * progress
        }
    }

    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [Theme.Colors.accentMuted, Theme.Colors.accent.opacity(0.6)],
                    center: .center,
                    startRadius: 0,
                    endRadius: 120
                )
            )
            .frame(width: 180, height: 180)
            .scaleEffect(scale)
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.4), value: scale)
    }
}

#Preview {
    SessionPlayerView(
        template: SessionTemplate(
            id: "p", title: "Preview", moodCategory: "calm",
            inhaleSeconds: 4, holdSeconds: 0, exhaleSeconds: 6, restSeconds: 0,
            durationSeconds: 60, intensity: "Gentle", isBuiltIn: true, benefitLine: "Preview"
        ),
        onDismiss: {}
    )
    .modelContainer(for: [SessionLog.self], inMemory: true)
}
