//
//  MaintenanceTrackerApp.swift
//  MaintenanceTracker
//
//  Created by Preston Speidel on 10/23/26.
//

import SwiftUI

@main
struct MaintenanceTrackerApp: App {
    @State private var session = SessionStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(session)
                .task {
                    await session.listenForChanges()
                }
        }
    }
}
