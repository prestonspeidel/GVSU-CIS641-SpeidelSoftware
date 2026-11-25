//
//  ReminderRepeatSection.swift
//  MaintenanceTracker
//
//  The Repeat part of the reminder form: "Every __ months" and/or "Every __ mi".
//  Only the numbers the user types are used; the app has no built-in schedules.
//

import SwiftUI

struct ReminderRepeatSection: View {
    @Binding var draft: ReminderDraft
    let unit: UsageUnit

    var body: some View {
        Section {
            Toggle("Repeat", isOn: $draft.repeats)

            if draft.repeats {
                LabeledContent("Every") {
                    HStack(spacing: 4) {
                        TextField("6", text: $draft.repeatMonthsText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .accessibilityLabel("Repeat every how many months")
                        Text("months")
                            .foregroundStyle(Theme.secondaryText)
                    }
                }

                if draft.tracksReading {
                    LabeledContent("Every") {
                        HStack(spacing: 4) {
                            TextField(unit == .hours ? "100" : "5,000", text: $draft.repeatReadingText)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .accessibilityLabel("Repeat every how many \(unit == .hours ? "hours" : unit.name.lowercased())")
                            Text(unit.abbreviation)
                                .foregroundStyle(Theme.secondaryText)
                        }
                    }
                }
            }
        } footer: {
            if let repeatError = draft.repeatError {
                Text(repeatError)
                    .foregroundStyle(Theme.red)
            } else if draft.repeats {
                Text("When you complete it, you'll be asked to schedule the next one.")
                    .foregroundStyle(Theme.secondaryText)
            }
        }
    }
}
