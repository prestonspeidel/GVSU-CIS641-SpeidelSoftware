//
//  PasswordRules.swift
//  MaintenanceTracker
//
//  Decides whether a new password meets the requirements shown on
//  Create Account and Change Password.
//

import Foundation

struct PasswordRules {
    /// Matches the minimum length set in Supabase Auth.
    static let minimumLength = 8

    let password: String
    let confirmation: String

    var hasMinimumLength: Bool {
        password.count >= Self.minimumLength
    }

    var hasNumber: Bool {
        password.contains(where: \.isNumber)
    }

    var passwordsMatch: Bool {
        !password.isEmpty && password == confirmation
    }

    /// True once the user has typed a confirmation that doesn't match.
    /// Used to show the "Passwords don't match" message only after they start typing it.
    var showsMismatch: Bool {
        !confirmation.isEmpty && !passwordsMatch
    }

    var allMet: Bool {
        hasMinimumLength && hasNumber && passwordsMatch
    }
}
