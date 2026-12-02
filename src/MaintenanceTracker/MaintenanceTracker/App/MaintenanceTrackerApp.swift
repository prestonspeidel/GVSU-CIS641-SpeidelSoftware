//
//  MaintenanceTrackerApp.swift
//  MaintenanceTracker
//
//  Created by Preston Speidel on 10/23/26.
//

import SwiftUI
import UserNotifications

@main
struct MaintenanceTrackerApp: App {
    @State private var session = SessionStore()
    private let notificationRouter: NotificationRouter

    init() {
        // Set up before launch finishes, so tapping a notification that opened the app is handled.
        notificationRouter = NotificationRouter()
        UNUserNotificationCenter.current().delegate = notificationRouter
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(session)
                .environment(notificationRouter)
                .task {
                    await session.listenForChanges()
                }
        }
    }
}
