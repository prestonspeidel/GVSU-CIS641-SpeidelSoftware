//
//  RootView.swift
//  MaintenanceTracker
//
//  Shows the sign-in screens or the main tabs, depending on whether someone is signed in.
//  Nothing with user data can be reached without a session (NFR3).
//

import SwiftUI

struct RootView: View {
    @Environment(SessionStore.self) private var session

    var body: some View {
        switch session.state {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Theme.background)
        case .signedOut:
            NavigationStack {
                SignInView()
            }
        case .signedIn(let userID, _):
            MainTabView(garage: GarageStore(userID: userID))
        }
    }
}

#Preview("Signed out") {
    RootView()
        .environment(SessionStore(state: .signedOut))
}

#Preview("Signed in") {
    RootView()
        .environment(SessionStore(state: .signedIn(userID: UUID(), email: "preston@example.com")))
        .environment(NotificationRouter())
}
