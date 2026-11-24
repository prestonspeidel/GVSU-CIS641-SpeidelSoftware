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
    @State private var garage: GarageStore

    init(garage: GarageStore = GarageStore()) {
        _garage = State(initialValue: garage)
    }

    var body: some View {
        TabView {
            Tab("Garage", systemImage: "car.2.fill") {
                GarageView()
            }

            Tab("Upcoming", systemImage: "calendar") {
                ContentUnavailableView(
                    "Upcoming",
                    systemImage: "calendar",
                    description: Text("Scheduled maintenance will show up here.")
                )
            }

            Tab("Settings", systemImage: "gearshape") {
                SettingsView()
            }
        }
        .environment(garage)
        .task {
            if garage.loadState == .notLoaded {
                await garage.load()
            }
        }
    }
}

#Preview {
    MainTabView(garage: .preview)
        .environment(SessionStore(state: .signedIn(userID: UUID(), email: "preston@example.com")))
}
