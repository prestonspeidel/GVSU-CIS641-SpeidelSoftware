//
//  ReminderRow.swift
//  MaintenanceTracker
//
//  One reminder: title, when it's due, and a status pill like "286 mi left".
//  On the Upcoming tab it also shows which vehicle it's for.
//

import SwiftUI

struct ReminderRow: View {
    let reminder: MaintenanceReminder
    /// Shown on the Upcoming tab, where reminders from every vehicle are mixed together.
    var vehicle: Vehicle?

    @Environment(GarageStore.self) private var garage

    private var unit: UsageUnit {
        garage.vehicle(withID: reminder.vehicleID)?.usageUnit ?? .none
    }

    var body: some View {
        HStack(spacing: 12) {
            if let vehicle {
                VehicleThumbnail(vehicle: vehicle, size: 40, cornerRadius: 11)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(reminder.title)
                    .fontWeight(.semibold)
                if let vehicle {
                    Text(vehicle.name)
                        .font(.subheadline)
                        .foregroundStyle(Theme.secondaryText)
                }
                Text(ReminderText.shortDescription(for: reminder, unit: unit))
                    .font(.subheadline)
                    .foregroundStyle(Theme.secondaryText)
            }

            Spacer(minLength: 8)

            StatusPill(text: garage.dueText(for: reminder), status: garage.status(of: reminder))
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    let garage = GarageStore.preview
    return List {
        ForEach(garage.allOpenReminders) { reminder in
            ReminderRow(reminder: reminder, vehicle: garage.vehicle(withID: reminder.vehicleID))
        }
    }
    .environment(garage)
}
