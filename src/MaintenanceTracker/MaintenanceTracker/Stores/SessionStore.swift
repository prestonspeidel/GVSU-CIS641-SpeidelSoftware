//
//  SessionStore.swift
//  MaintenanceTracker
//
//  Keeps track of whether someone is signed in. RootView reads this
//  to decide between the sign-in screens and the main tabs.
//

import Foundation
import Observation
import Supabase

@Observable
final class SessionStore {
    enum State: Equatable {
        case loading
        case signedOut
        case signedIn(userID: UUID, email: String)
    }

    private(set) var state: State

    /// Shown on the Sign In screen when the session ended without the user signing out,
    /// for example after the password was changed on another device.
    var signedOutMessage: String?

    /// Set while the user is signing out on purpose, so no "signed out" message is shown.
    private var isSigningOut = false

    init(state: State = .loading) {
        self.state = state
    }

    var email: String {
        if case .signedIn(_, let email) = state {
            return email
        }
        return ""
    }

    /// Listens for sign-in and sign-out events for as long as the app is running.
    func listenForChanges() async {
        for await (_, session) in SupabaseService.client.auth.authStateChanges {
            update(with: session)
        }
    }

    func signOut() async {
        isSigningOut = true
        await AuthService().signOut()
    }

    private func update(with session: Session?) {
        guard let session else {
            let wasSignedIn = state != .loading && state != .signedOut
            if wasSignedIn && !isSigningOut {
                signedOutMessage = "You've been signed out. Sign in again."
            }
            isSigningOut = false
            state = .signedOut
            return
        }

        signedOutMessage = nil
        state = .signedIn(userID: session.user.id, email: session.user.email ?? "")
    }
}
