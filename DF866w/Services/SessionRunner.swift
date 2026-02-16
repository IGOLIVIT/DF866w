//
//  SessionRunner.swift
//  DF866w
//
//  Runs session timeline with pause/resume and backgrounding (pause on background, resume on return).
//

import Foundation
import Combine

@Observable
final class SessionRunner {
    let timeline: SessionTimeline
    private var timer: Timer?
    private var sessionStartReference: Date?
    private var totalPausedDuration: TimeInterval = 0
    private var pauseStartTime: Date?

    var isPaused: Bool = false
    var isCompleted: Bool = false
    var elapsedSessionTime: TimeInterval = 0

    var currentPhase: (BreathingPhase, phaseProgress: Double)? {
        timeline.phase(at: elapsedSessionTime)
    }

    init(timeline: SessionTimeline) {
        self.timeline = timeline
    }

    func start() {
        guard timer == nil else { return }
        sessionStartReference = Date()
        totalPausedDuration = 0
        isPaused = false
        isCompleted = false
        elapsedSessionTime = 0
        scheduleTick()
    }

    func pause() {
        guard !isPaused, !isCompleted else { return }
        isPaused = true
        pauseStartTime = Date()
        timer?.invalidate()
        timer = nil
    }

    func resume() {
        guard isPaused, !isCompleted, let start = pauseStartTime else { return }
        totalPausedDuration += Date().timeIntervalSince(start)
        pauseStartTime = nil
        isPaused = false
        scheduleTick()
    }

    func end() {
        timer?.invalidate()
        timer = nil
        isPaused = false
        isCompleted = true
    }

    private func scheduleTick() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(timer!, forMode: .common)
    }

    private func tick() {
        guard let ref = sessionStartReference, !isPaused, !isCompleted else { return }
        elapsedSessionTime = Date().timeIntervalSince(ref) - totalPausedDuration
        if elapsedSessionTime >= timeline.totalDurationSeconds {
            elapsedSessionTime = timeline.totalDurationSeconds
            end()
        }
    }

    /// Call when app enters background: pause the session.
    func didEnterBackground() {
        if !isPaused, !isCompleted {
            pause()
        }
    }

    /// Call when app enters foreground: resume if we were running.
    func didEnterForeground() {
        if isPaused, !isCompleted {
            resume()
        }
    }
}
