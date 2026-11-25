//
//  UpcomingSection.swift
//  MaintenanceTracker
//
//  The Upcoming tab of the vehicle detail screen (mockup 5a): this vehicle's open
//  reminders, most urgent first. Tap one to edit it; long-press to complete, edit or delete.
//

import SwiftUI

struct UpcomingSection: View {
    let vehicle: Vehicle
    let onComplete: (MaintenanceReminder) -> Void
    let onEdit: (MaintenanceReminder) -> Void
    let onToast: (Toast) -> Void

    @Environment(GarageStore.self) private var garage
    @State private var deletingReminder: MaintenanceReminder?

    private var reminders: [MaintenanceReminder] {
        garage.openReminders(for: vehicle)
    }

    var body: some View {
        if reminders.isEmpty {
            EmptyTabMessage(
                systemImage: "calendar.badge.clock",
                title: "No reminders yet",
                message: "Add one to see what's due next for \(vehicle.name)."
            )
        } else {
            FieldGroup {
                ForEach(Array(reminders.enumerated()), id: \.element.id) { index, reminder in
                    if index > 0 {
                        RowDivider()
                    }
                    Button {
                        onEdit(reminder)
                    } label: {
                        ReminderRow(reminder: reminder)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button("Complete", systemImage: "checkmark.circle") {
                            onComplete(reminder)
                        }
                        Button("Edit", systemImage: "pencil") {
                            onEdit(reminder)
                        }
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            deletingReminder = reminder
                        }
                    }
                    .accessibilityAction(named: "Complete") {
                        onComplete(reminder)
                    }
                }
            }
            .confirmationDialog("Delete this reminder?", isPresented: isConfirmingDelete, titleVisibility: .visible, presenting: deletingReminder) { reminder in
                Button("Delete \(reminder.title)", role: .destructive) {
                    Task { await delete(reminder) }
                }
            }
        }
    }

    /// True while the delete confirmation is showing; closing it clears the reminder.
    private var isConfirmingDelete: Binding<Bool> {
        Binding(
            get: { deletingReminder != nil },
            set: { isShowing in
                if !isShowing {
                    deletingReminder = nil
                }
            }
        )
    }

    private func delete(_ reminder: MaintenanceReminder) async {
        do {
            try await garage.deleteReminder(reminder)
            onToast(Toast(title: "Reminder deleted", subtitle: reminder.title))
        } catch {
            onToast(Toast(title: "Couldn't delete the reminder", subtitle: ErrorMessages.message(for: error)))
        }
    }
}

#Preview {
    let garage = GarageStore.preview
    return ScrollView {
        UpcomingSection(vehicle: garage.vehicles[1], onComplete: { _ in }, onEdit: { _ in }, onToast: { _ in })
            .padding()
    }
    .background(Theme.background)
    .environment(garage)
}
