//
//  SoundscapeService.swift
//  DF866w
//
//  Bundled ambient loops: Rain, Ocean, Brown noise, Night wind. Handles interruptions.
//

import AVFoundation
import Foundation

enum SoundscapeKind: String, CaseIterable {
    case none
    case rain
    case ocean
    case brownNoise
    case nightWind

    var displayName: String {
        switch self {
        case .none: return "None"
        case .rain: return "Rain"
        case .ocean: return "Ocean"
        case .brownNoise: return "Brown Noise"
        case .nightWind: return "Night Wind"
        }
    }

    var bundleFileName: String? {
        switch self {
        case .none: return nil
        case .rain: return "rain"
        case .ocean: return "ocean"
        case .brownNoise: return "brownnoise"
        case .nightWind: return "nightwind"
        }
    }

    var fileExtension: String { "m4a" }
}

@Observable
final class SoundscapeService: NSObject {
    private var player: AVAudioPlayer?
    private var currentKind: SoundscapeKind = .none

    var isPlaying: Bool { player?.isPlaying ?? false }
    var activeKind: SoundscapeKind { currentKind }

    override init() {
        super.init()
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleInterruptionNotification(_:)),
            name: AVAudioSession.interruptionNotification,
            object: nil
        )
    }

    @objc private func handleInterruptionNotification(_ notification: Notification) {
        handleInterruption(notification)
    }

    func play(_ kind: SoundscapeKind) {
        stop()
        currentKind = kind
        guard kind != .none, let name = kind.bundleFileName else { return }
        guard let url = Bundle.main.url(forResource: name, withExtension: kind.fileExtension) else { return }
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.numberOfLoops = -1
            player?.prepareToPlay()
            player?.play()
        } catch {
            currentKind = .none
        }
    }

    func stop() {
        player?.stop()
        player = nil
        currentKind = .none
    }

    func handleInterruption(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else { return }
        switch type {
        case .began:
            player?.pause()
        case .ended:
            if let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt,
               AVAudioSession.InterruptionOptions(rawValue: optionsValue).contains(.shouldResume) {
                player?.play()
            }
        @unknown default:
            break
        }
    }
}
