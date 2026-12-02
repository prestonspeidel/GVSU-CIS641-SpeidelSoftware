//
//  AuthService.swift
//  MaintenanceTracker
//
//  Signs users up, in, and out through Supabase Auth, and turns its errors
//  into short messages people can understand.
//

import Foundation
import Supabase

struct AuthService {
    enum Failure: Error {
        /// Supabase created the account but is waiting for an email confirmation,
        /// which this app doesn't use. Happens if "Confirm email" is still on in the dashboard.
        case emailConfirmationRequired
    }

    private var auth: AuthClient {
        SupabaseService.client.auth
    }

    func signIn(email: String, password: String) async throws {
        try await auth.signIn(email: EmailRules.cleaned(email), password: password)
    }

    func signUp(email: String, password: String) async throws {
        let response = try await auth.signUp(email: EmailRules.cleaned(email), password: password)
        if response.session == nil {
            throw Failure.emailConfirmationRequired
        }
    }

    func updatePassword(to newPassword: String) async throws {
        try await auth.update(user: UserAttributes(password: newPassword))
    }

    /// Permanently deletes the account. Photos go first, because the database can't delete
    /// storage files; then delete_account removes the user, and with them every vehicle,
    /// record and reminder.
    func deleteAccount(userID: UUID) async throws {
        try await PhotoStorage().deleteAll(forUserID: userID)
        try await SupabaseService.client.rpc("delete_account").execute()
    }

    /// Signs out on this device only. The saved session is removed right away,
    /// so this works even without a connection.
    func signOut() async {
        try? await auth.signOut(scope: .local)
    }

    // MARK: - Error messages

    static func message(for error: Error) -> String {
        if case Failure.emailConfirmationRequired = error {
            return "Your account was created, but Supabase is set to require email confirmation. Turn off \"Confirm email\" in the Supabase dashboard."
        }

        if let authError = error as? AuthError {
            switch authError.errorCode {
            case .invalidCredentials:
                return "Email or password is incorrect."
            case .userAlreadyExists, .emailExists:
                return "An account with this email already exists."
            case .overRequestRateLimit:
                return "Too many attempts. Wait a minute and try again."
            case .weakPassword:
                return "Choose a stronger password."
            case .samePassword:
                return "Your new password must be different from your current one."
            default:
                break
            }
        }

        if error is URLError {
            return "Can't connect. Check your connection and try again."
        }

        return "Something went wrong. Try again."
    }

    static func isAccountAlreadyExists(_ error: Error) -> Bool {
        guard let authError = error as? AuthError else {
            return false
        }
        return authError.errorCode == .userAlreadyExists || authError.errorCode == .emailExists
    }
}
