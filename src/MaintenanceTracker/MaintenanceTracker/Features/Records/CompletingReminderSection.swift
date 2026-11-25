//
//  CompletingReminderSection.swift
//  MaintenanceTracker
//
//  The card at the top of "Complete: Oil Change" (mockup 8b) showing when the reminder
//  was due and how it repeats.
//

import SwiftUI

struct CompletingReminderSection: View {
    let reminder: MaintenanceReminder
    let unit: UsageUnit
    /// True when cost and notes were copied from the last service with the same title.
    let wasFilledIn: Bool

    var body: some View {
        Section {
            HStack(spacing: 12) {
                Image(systemName: "checkmark.circle")
                    .font(.title2)
                    .foregroundStyle(.tint)
                VStack(alignment: .leading, spacing: 2) {
                    Text(reminder.title)
                        .fontWeight(.semibold)
                    Text("Was due \(ReminderText.description(for: reminder, unit: unit))")
                        .font(.subheadline)
                        .foregroundStyle(Theme.secondaryText)
                }
            }
            .accessibilityElement(children: .combine)
        } footer: {
            if wasFilledIn {
                Text("Filled in from your last \(reminder.title.lowercased()). Edit anything that changed.")
                    .foregroundStyle(Theme.secondaryText)
            }
        }
    }
}
