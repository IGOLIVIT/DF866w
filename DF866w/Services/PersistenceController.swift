//
//  PersistenceController.swift
//  DF866w
//

import SwiftData

enum PersistenceController {
    static let shared: ModelContainer = {
        let schema = Schema([
            SessionTemplate.self,
            SessionLog.self,
            UserPreferences.self
        ])
        let config = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            let container = try ModelContainer(for: schema, configurations: [config])
            seedIfNeeded(container: container)
            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    static func seedIfNeeded(container: ModelContainer) {
        let descriptor = FetchDescriptor<SessionTemplate>()
        let count = (try? container.mainContext.fetch(descriptor).count) ?? 0
        if count > 0 { return }

        let context = ModelContext(container)
        for template in BuiltInSessions.all {
            context.insert(template)
        }
        var prefsDescriptor = FetchDescriptor<UserPreferences>()
        prefsDescriptor.fetchLimit = 1
        if (try? context.fetch(prefsDescriptor).first) == nil {
            context.insert(UserPreferences())
        }
        try? context.save()
    }
}
