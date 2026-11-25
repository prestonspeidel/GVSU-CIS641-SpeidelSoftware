//
//  NextServiceSection.swift
//  MaintenanceTracker
//
//  "Remind me next time" on Log Service. This is the "Schedule future maintenance?"
//  branch of Activity Diagram 2: while logging a service, the user can set when the
//  next one is due, and a reminder with the same title is created.
//

import SwiftUI

struct NextServiceSection: View {
    @Binding var isOn: Bool
    @Binding var dueDate: Date
    @Binding var dueReadingText: String
    let vehicle: Vehicle

    var body: some View {
        Section {
            Toggle("Remind me next time", isOn: $isOn)

            if isOn {
                DatePicker("Next due", selection: $dueDate, in: Date.now..., displayedComponents: .date)

                if vehicle.usageUnit != .none {
                    LabeledContent("Or at") {
                        HStack(spacing: 4) {
                            TextField("Optional", text: $dueReadingText)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .accessibilityLabel("Or at \(vehicle.usageUnit == .hours ? "engine hours" : "mileage")")
                            Text(vehicle.usageUnit.abbreviation)
                                .foregroundStyle(Theme.secondaryText)
                        }
                    }
                }
            }
        } footer: {
            if isOn {
                Text("Adds a reminder with the same title, due at whichever comes first.")
                    .foregroundStyle(Theme.secondaryText)
            }
        }
    }
}
