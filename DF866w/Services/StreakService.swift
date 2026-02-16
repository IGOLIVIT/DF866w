//
//  StreakService.swift
//  DF866w
//
//  Counts days with at least one completed session (no shaming).
//

import Foundation
import SwiftData

struct StreakService {
    /// Returns number of consecutive days (including today) with at least one completed session.
    /// Uses calendar start-of-day for "day" boundaries.
    static func currentStreak(logs: [SessionLog], calendar: Calendar = .current) -> Int {
        let completed = logs.filter { $0.completedAt != nil }
        guard !completed.isEmpty else { return 0 }
        let daysWithSessions = Set(completed.compactMap { $0.completedAt.map { calendar.startOfDay(for: $0) } })
        guard let lastDay = daysWithSessions.max() else { return 0 }
        let today = calendar.startOfDay(for: Date())
        guard lastDay == today || lastDay == calendar.date(byAdding: .day, value: -1, to: today) else {
            return 0
        }
        var streak = 0
        var d = today
        while daysWithSessions.contains(d) {
            streak += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: d) else { break }
            d = prev
        }
        return streak
    }

    /// Total distinct days that had at least one completed session (all time).
    static func totalDaysWithSessions(logs: [SessionLog], calendar: Calendar = .current) -> Int {
        let completed = logs.filter { $0.completedAt != nil }
        let days = Set(completed.compactMap { $0.completedAt.map { calendar.startOfDay(for: $0) } })
        return days.count
    }

    /// For testing: compute streak from completed dates only.
    static func currentStreakFromDates(completedDates: [Date], calendar: Calendar = .current) -> Int {
        let daysWithSessions = Set(completedDates.map { calendar.startOfDay(for: $0) })
        guard let lastDay = daysWithSessions.max() else { return 0 }
        let today = calendar.startOfDay(for: Date())
        guard lastDay == today || lastDay == calendar.date(byAdding: .day, value: -1, to: today) else {
            return 0
        }
        var streak = 0
        var d = today
        while daysWithSessions.contains(d) {
            streak += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: d) else { break }
            d = prev
        }
        return streak
    }
}
