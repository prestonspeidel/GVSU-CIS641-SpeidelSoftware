//
//  MainTabView.swift
//  MaintenanceTracker
//
//  The three tabs shown after signing in.
//
//  The garage data lives here, so it's created fresh for each signed-in user
//  and thrown away on sign out.
//

import SwiftUI

struct MainTabView: View {
    enum TabName {
        case garage
        case upcoming
        case settings
    }

    @State private var garage: GarageStore
    @State private var selectedTab: TabName = .garage
    @Environment(NotificationRouter.self) private var notificationRouter

    init(garage: GarageStore) {
        _garage = State(initialValue: garage)
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Garage", systemImage: "car.2.fill", value: .garage) {
                GarageView()
            }

            Tab("Upcoming", systemImage: "calendar", value: .upcoming) {
                UpcomingView()
            }
            .badge(garage.attentionCount)

            Tab("Settings", systemImage: "gearshape", value: .settings) {
                SettingsView()
            }
        }
        .environment(garage)
        .task {
            if garage.loadState == .notLoaded {
                await garage.load()
            }
        }
        .onChange(of: garage.snapshot) {
            // Any change to vehicles, records or reminders: update the saved copy
            // and the scheduled notifications.
            garage.saveToCache()
            Task { await garage.syncNotifications() }
        }
        .onChange(of: notificationRouter.vehicleToOpen) {
            // A tapped notification opens its vehicle on the Garage tab.
            if notificationRouter.vehicleToOpen != nil {
                selectedTab = .garage
            }
        }
    }
}

#Preview {
    MainTabView(garage: .preview)
        .environment(SessionStore(state: .signedIn(userID: UUID(), email: "preston@example.com")))
        .environment(NotificationRouter())
}
