//
//  DF866wTests.swift
//  DF866wTests
//
//  Unit tests: session timeline, streak, custom builder validation.
//

import Testing
@testable import DF866w

struct SessionEngineTests {

    @Test func timelineBoxBreathing() throws {
        let t = SessionEngine.buildTimeline(
            inhaleSeconds: 4,
            holdSeconds: 4,
            exhaleSeconds: 4,
            restSeconds: 4,
            totalDurationSeconds: 120,
            templateTitle: "Box"
        )
        #expect(t.totalDurationSeconds == 120)
        #expect(t.phases.count > 0)
        let cycle = 4.0 + 4 + 4 + 4
        #expect(t.cycleDurationSeconds == cycle)
        let (phase, _) = t.phase(at: 0)!
        #expect(phase.kind == .inhale)
        let (phase4, _) = t.phase(at: 4)!
        #expect(phase4.kind == .hold)
    }

    @Test func timelineCalmBreathing() throws {
        let t = SessionEngine.buildTimeline(
            inhaleSeconds: 4,
            holdSeconds: 0,
            exhaleSeconds: 6,
            restSeconds: 0,
            totalDurationSeconds: 60,
            templateTitle: "Calm"
        )
        #expect(t.totalDurationSeconds == 60)
        #expect(t.cycleDurationSeconds == 10)
        let (p0, _) = t.phase(at: 0)!
        #expect(p0.kind == .inhale)
        let (p5, _) = t.phase(at: 5)!
        #expect(p5.kind == .exhale)
    }

    @Test func timelinePhaseAtBoundary() throws {
        let t = SessionEngine.buildTimeline(
            inhaleSeconds: 2,
            holdSeconds: 2,
            exhaleSeconds: 2,
            restSeconds: 0,
            totalDurationSeconds: 60,
            templateTitle: "Test"
        )
        #expect(t.phase(at: -1) == nil)
        #expect(t.phase(at: 60) == nil)
        let (p, prog) = t.phase(at: 1)!
        #expect(p.kind == .inhale)
        #expect(prog >= 0 && prog <= 1)
    }
}

struct StreakTests {

    @Test func streakEmpty() throws {
        let calendar = Calendar.current
        let streak = StreakService.currentStreakFromDates(completedDates: [], calendar: calendar)
        #expect(streak == 0)
    }

    @Test func streakTodayOnly() throws {
        let calendar = Calendar.current
        let today = Date()
        let streak = StreakService.currentStreakFromDates(completedDates: [today], calendar: calendar)
        #expect(streak == 1)
    }

    @Test func streakConsecutiveDays() throws {
        var calendar = Calendar.current
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let today = calendar.startOfDay(for: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        let streak = StreakService.currentStreakFromDates(
            completedDates: [today, yesterday],
            calendar: calendar
        )
        #expect(streak == 2)
    }
}

struct CustomBuilderValidationTests {

    @Test func customSessionDuration() throws {
        let t = SessionEngine.buildTimeline(
            inhaleSeconds: 3,
            holdSeconds: 2,
            exhaleSeconds: 4,
            restSeconds: 1,
            totalDurationSeconds: 180,
            templateTitle: "Custom"
        )
        #expect(t.totalDurationSeconds == 180)
        #expect(t.cycleDurationSeconds == 10)
    }
}
