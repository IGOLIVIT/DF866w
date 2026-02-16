//
//  SessionEngine.swift
//  DF866w
//
//  Deterministic session timeline: phases (inhale/hold/exhale/rest), pause/resume, no drift.
//

import Foundation

struct BreathingPhase: Equatable {
    enum Kind: String, CaseIterable {
        case inhale
        case hold
        case exhale
        case rest
    }
    let kind: Kind
    let durationSeconds: Double
    let startTimeInSession: TimeInterval
    let endTimeInSession: TimeInterval
}

struct SessionTimeline {
    let totalDurationSeconds: TimeInterval
    let cycleDurationSeconds: TimeInterval
    let phases: [BreathingPhase]
    let templateTitle: String

    /// Elapsed session time (excluding paused time) at which each phase starts.
    func phase(at elapsed: TimeInterval) -> (BreathingPhase, phaseProgress: Double)? {
        guard elapsed >= 0, elapsed < totalDurationSeconds else { return nil }
        guard let p = phases.first(where: { elapsed >= $0.startTimeInSession && elapsed < $0.endTimeInSession }) else {
            return nil
        }
        let phaseProgress = (elapsed - p.startTimeInSession) / p.durationSeconds
        return (p, min(1, max(0, phaseProgress)))
    }
}

enum SessionEngine {
    /// Builds a deterministic timeline from template parameters.
    static func buildTimeline(
        inhaleSeconds: Int,
        holdSeconds: Int,
        exhaleSeconds: Int,
        restSeconds: Int,
        totalDurationSeconds: Int,
        templateTitle: String = "Custom"
    ) -> SessionTimeline {
        let inhale = Double(inhaleSeconds)
        let hold = Double(holdSeconds)
        let exhale = Double(exhaleSeconds)
        let rest = Double(restSeconds)
        let cycle = inhale + hold + exhale + rest
        let total = Double(totalDurationSeconds)
        var phases: [BreathingPhase] = []
        var t: TimeInterval = 0
        while t < total {
            if inhale > 0 {
                let end = min(t + inhale, total)
                phases.append(BreathingPhase(kind: .inhale, durationSeconds: inhale, startTimeInSession: t, endTimeInSession: end))
                t += inhale
            }
            if hold > 0, t < total {
                let end = min(t + hold, total)
                phases.append(BreathingPhase(kind: .hold, durationSeconds: hold, startTimeInSession: t, endTimeInSession: end))
                t += hold
            }
            if exhale > 0, t < total {
                let end = min(t + exhale, total)
                phases.append(BreathingPhase(kind: .exhale, durationSeconds: exhale, startTimeInSession: t, endTimeInSession: end))
                t += exhale
            }
            if rest > 0, t < total {
                let end = min(t + rest, total)
                phases.append(BreathingPhase(kind: .rest, durationSeconds: rest, startTimeInSession: t, endTimeInSession: end))
                t += rest
            }
        }
        return SessionTimeline(
            totalDurationSeconds: total,
            cycleDurationSeconds: cycle,
            phases: phases,
            templateTitle: templateTitle
        )
    }

    static func buildTimeline(from template: SessionTemplate) -> SessionTimeline {
        buildTimeline(
            inhaleSeconds: template.inhaleSeconds,
            holdSeconds: template.holdSeconds,
            exhaleSeconds: template.exhaleSeconds,
            restSeconds: template.restSeconds,
            totalDurationSeconds: template.durationSeconds,
            templateTitle: template.title
        )
    }
}
