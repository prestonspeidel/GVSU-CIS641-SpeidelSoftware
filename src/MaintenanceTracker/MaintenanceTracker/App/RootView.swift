//
//  RootView.swift
//  MaintenanceTracker
//
//  First screen of the app. Later this chooses between the sign-in screens
//  and the main tabs based on whether the user is signed in.
//

import SwiftUI

struct RootView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "car.side.fill")
                .font(.system(size: 48))
                .foregroundStyle(.tint)
            Text("Logbook")
                .font(.largeTitle.bold())
            Text("Every service, for everything you own.")
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
    }
}

#Preview {
    RootView()
}
