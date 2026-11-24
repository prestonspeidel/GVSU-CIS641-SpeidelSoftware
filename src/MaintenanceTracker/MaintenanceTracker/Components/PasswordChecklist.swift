//
//  PasswordChecklist.swift
//  MaintenanceTracker
//
//  The live list of password requirements that turn green as they're met.
//

import SwiftUI

struct PasswordChecklist: View {
    let rules: PasswordRules

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ChecklistItem(text: "At least \(PasswordRules.minimumLength) characters", isMet: rules.hasMinimumLength)
            ChecklistItem(text: "Includes a number", isMet: rules.hasNumber)
            ChecklistItem(text: "Passwords match", isMet: rules.passwordsMatch)
        }
        .font(.subheadline)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct ChecklistItem: View {
    let text: String
    let isMet: Bool

    var body: some View {
        Label {
            Text(text)
                .foregroundStyle(isMet ? .primary : .secondary)
        } icon: {
            Image(systemName: isMet ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(isMet ? Theme.green : .secondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(isMet ? "Done" : "Not yet")
    }
}

#Preview {
    PasswordChecklist(rules: PasswordRules(password: "logbook1", confirmation: "logbook"))
        .padding()
}
