//
//  SessionLog.swift
//  DF866w
//

import Foundation
import SwiftData

@Model
final class SessionLog {
    @Attribute(.unique) var id: String
    var templateId: String?
    var startedAt: Date
    var completedAt: Date?
    var durationSeconds: Int
    var moodAtStart: String
    var soundscapeUsed: String
    var wasGuided: Bool

    init(
        id: String,
        templateId: String?,
        startedAt: Date,
        completedAt: Date?,
        durationSeconds: Int,
        moodAtStart: String,
        soundscapeUsed: String,
        wasGuided: Bool
    ) {
        self.id = id
        self.templateId = templateId
        self.startedAt = startedAt
        self.completedAt = completedAt
        self.durationSeconds = durationSeconds
        self.moodAtStart = moodAtStart
        self.soundscapeUsed = soundscapeUsed
        self.wasGuided = wasGuided
    }
}
