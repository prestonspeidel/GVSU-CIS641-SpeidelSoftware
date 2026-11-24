//
//  EmailRules.swift
//  MaintenanceTracker
//
//  Cleans up a typed email and catches obvious typos before it's sent to Supabase.
//  Supabase does the real validation.
//

import Foundation

enum EmailRules {
    /// Removes extra spaces and lowercases the email, so "  Preston@Example.com " signs in correctly.
    static func cleaned(_ email: String) -> String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    /// True for something shaped like name@domain.com.
    static func looksValid(_ email: String) -> Bool {
        let email = cleaned(email)
        guard !email.contains(" ") else {
            return false
        }

        let parts = email.split(separator: "@", omittingEmptySubsequences: false)
        guard parts.count == 2, !parts[0].isEmpty else {
            return false
        }

        let domain = parts[1]
        return domain.contains(".") && !domain.hasPrefix(".") && !domain.hasSuffix(".")
    }
}
