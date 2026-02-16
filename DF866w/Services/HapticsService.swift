//
//  HapticsService.swift
//  DF866w
//
//  Gentle vibration on inhale/exhale; CoreHaptics if available, else UIImpactFeedbackGenerator.
//

import CoreHaptics
import UIKit

final class HapticsService {
    private var engine: CHHapticEngine?
    private let impactLight = UIImpactFeedbackGenerator(style: .light)
    private let impactSoft = UIImpactFeedbackGenerator(style: .soft)

    init() {
        impactLight.prepare()
        impactSoft.prepare()
        if CHHapticEngine.capabilitiesForHardware().supportsHaptics {
            try? createEngine()
        }
    }

    private func createEngine() throws {
        engine = try CHHapticEngine()
        try engine?.start()
        engine?.stoppedHandler = { [weak self] _ in
            try? self?.engine?.start()
        }
    }

    func fireInhaleCue() {
        if let engine = engine {
            do {
                let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.4)
                let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.3)
                let event = CHHapticEvent(eventType: .hapticTransient, parameters: [intensity, sharpness], relativeTime: 0)
                let pattern = try CHHapticPattern(events: [event], parameters: [])
                let player = try engine.makePlayer(with: pattern)
                try player.start(atTime: 0)
            } catch {
                impactSoft.impactOccurred(intensity: 0.5)
            }
        } else {
            impactSoft.impactOccurred(intensity: 0.5)
        }
    }

    func fireExhaleCue() {
        if let engine = engine {
            do {
                let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.35)
                let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.2)
                let event = CHHapticEvent(eventType: .hapticTransient, parameters: [intensity, sharpness], relativeTime: 0)
                let pattern = try CHHapticPattern(events: [event], parameters: [])
                let player = try engine.makePlayer(with: pattern)
                try player.start(atTime: 0)
            } catch {
                impactLight.impactOccurred(intensity: 0.4)
            }
        } else {
            impactLight.impactOccurred(intensity: 0.4)
        }
    }

    func firePhaseChangeCue() {
        impactLight.impactOccurred(intensity: 0.3)
    }
}
