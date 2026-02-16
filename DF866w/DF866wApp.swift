//
//  DF866wApp.swift
//  DF866w
//
//  CalmPulse – Breathing + Nervous System Reset Studio.
//

import SwiftUI
import SwiftData

@main
struct DF866wApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(PersistenceController.shared)
        }
    }
}
