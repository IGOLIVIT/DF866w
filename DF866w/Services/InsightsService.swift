//
//  InsightsService.swift
//  DF866w
//
//  Local-only insights: sessions this week, minutes, most used mood, streak.
//

import Foundation
import SwiftData

struct InsightsData {
    var sessionsThisWeek: Int
    var minutesTotal: Int
    var mostUsedMood: String
    var averageSessionDurationSeconds: Double
    var bestStreak: Int
}

enum InsightsService {
    static func compute(modelContext: ModelContext, calendar: Calendar = .current) -> InsightsData {
        let descriptor = FetchDescriptor<SessionLog>()
        let all = (try? modelContext.fetch(descriptor)) ?? []
        let completed = all.filter { $0.completedAt != nil }
        let now = Date()
        guard let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now)) else {
            return InsightsData(sessionsThisWeek: 0, minutesTotal: 0, mostUsedMood: "—", averageSessionDurationSeconds: 0, bestStreak: 0)
        }
        let sessionsThisWeek = completed.filter { ($0.completedAt ?? .distantPast) >= weekStart }.count
        let minutesTotal = completed.reduce(0) { $0 + $1.durationSeconds } / 60
        var moodCounts: [String: Int] = [:]
        for log in completed {
            moodCounts[log.moodAtStart, default: 0] += 1
        }
        let mostUsedMood = moodCounts.max(by: { $0.value < $1.value })?.key ?? "—"
        let totalDuration = completed.reduce(0) { $0 + $1.durationSeconds }
        let averageSessionDurationSeconds = completed.isEmpty ? 0 : Double(totalDuration) / Double(completed.count)
        let bestStreak = bestStreakFromLogs(completed, calendar: calendar)
        return InsightsData(
            sessionsThisWeek: sessionsThisWeek,
            minutesTotal: minutesTotal,
            mostUsedMood: mostUsedMood,
            averageSessionDurationSeconds: averageSessionDurationSeconds,
            bestStreak: bestStreak
        )
    }

    private static func bestStreakFromLogs(_ completed: [SessionLog], calendar: Calendar) -> Int {
        let days = Set(completed.compactMap { $0.completedAt.map { calendar.startOfDay(for: $0) } }).sorted()
        guard !days.isEmpty else { return 0 }
        var best = 1
        var current = 1
        for i in 1..<days.count {
            if let prevDay = calendar.date(byAdding: .day, value: -1, to: days[i]), prevDay == days[i - 1] {
                current += 1
            } else {
                current = 1
            }
            best = max(best, current)
        }
        return best
    }
}
