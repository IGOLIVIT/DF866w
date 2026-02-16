//
//  ReminderService.swift
//  DF866w
//
//  Local notifications: Morning reset, Midday focus, Evening wind-down. Permission only when enabled.
//

import UserNotifications
import Foundation

enum ReminderType: String, CaseIterable {
    case morning = "Morning reset"
    case midday = "Midday focus"
    case evening = "Evening wind-down"

    var identifier: String { "calmpulse.\(rawValue.replacingOccurrences(of: " ", with: ""))" }
}

@Observable
final class ReminderService {
    var morningTime: Date = Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: Date()) ?? Date()
    var middayTime: Date = Calendar.current.date(bySettingHour: 12, minute: 30, second: 0, of: Date()) ?? Date()
    var eveningTime: Date = Calendar.current.date(bySettingHour: 21, minute: 0, second: 0, of: Date()) ?? Date()

    var morningEnabled: Bool = false
    var middayEnabled: Bool = false
    var eveningEnabled: Bool = false

    func requestPermissionIfNeeded(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
            DispatchQueue.main.async { completion(granted) }
        }
    }

    func schedule(type: ReminderType, time: Date, enabled: Bool) {
        let id = type.identifier
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
        guard enabled else { return }
        let content = UNMutableNotificationContent()
        content.title = "CalmPulse"
        content.body = "\(type.rawValue) — take a moment to breathe."
        content.sound = .default
        let comps = Calendar.current.dateComponents([.hour, .minute], from: time)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    func applyAll() {
        schedule(type: .morning, time: morningTime, enabled: morningEnabled)
        schedule(type: .midday, time: middayTime, enabled: middayEnabled)
        schedule(type: .evening, time: eveningTime, enabled: eveningEnabled)
    }

    func loadFromPreferences(morning: Date, midday: Date, evening: Date, mEnabled: Bool, midEnabled: Bool, eEnabled: Bool) {
        morningTime = morning
        middayTime = midday
        eveningTime = evening
        morningEnabled = mEnabled
        middayEnabled = midEnabled
        eveningEnabled = eEnabled
    }
}
