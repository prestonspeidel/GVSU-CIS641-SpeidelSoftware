//
//  MainTabView.swift
//  MaintenanceTracker
//
//  The three tabs shown after signing in. Garage and Upcoming are placeholders
//  until those screens are built.
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("Garage", systemImage: "car.2.fill") {
                ContentUnavailableView(
                    "Garage",
                    systemImage: "car.2",
                    description: Text("Your vehicles will show up here.")
                )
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
    }
}

#Preview {
    MainTabView()
        .environment(SessionStore(state: .signedIn(userID: UUID(), email: "preston@example.com")))
}
