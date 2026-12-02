//
//  NotificationPlanner.swift
//  MaintenanceTracker
//
//  Decides which reminder notifications this device should have. It only does the
//  planning; NotificationScheduler hands the plan to iOS.
//
//  Three kinds:
//  - Date alerts: "N days before" and "due today", at 9:00 AM.
//  - Reading alerts: right away, when a new reading makes a reminder Due Soon or Overdue.
//  - Reading nudges: when a vehicle has a mileage/hours reminder but its reading is
//    more than 30 days old, ask the user to update it (at most once every 30 days).
//

import Foundation

struct PlannedNotification: Equatable {
    let id: String
    let title: String
    let body: String
    /// nil means show it right away.
    let fireDate: Date?
    /// Tapping the notification opens this vehicle.
    let vehicleID: UUID
}

enum NotificationPlanner {
    /// iOS keeps at most 64 pending notifications per app; leave a little room.
    static let limit = 60
    static let hourOfDay = 9
    static let staleReadingDays = 30
    /// A boat with no new reading or service in this long is treated as put away for the season.
    static let offSeasonDays = 60

    /// The choices for "Remind me" in Settings.
    static let daysBeforeChoices = [1, 3, 7, 14]

    /// Every scheduled notification for the user's data, soonest first, up to the limit.
    static func plan(
        vehicles: [Vehicle],
        records: [MaintenanceRecord],
        reminders: [MaintenanceReminder],
        daysBefore: Int,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> [PlannedNotification] {
        let activeVehicles = vehicles.filter { !$0.isArchived }
        var planned: [PlannedNotification] = []

        for reminder in reminders where !reminder.isCompleted {
            guard let vehicle = activeVehicles.first(where: { $0.id == reminder.vehicleID }) else {
                continue
            }
            planned += dateAlerts(for: reminder, on: vehicle, daysBefore: daysBefore, calendar: calendar)
        }

        for vehicle in activeVehicles {
            if let nudge = readingNudge(for: vehicle, records: records, reminders: reminders, now: now, calendar: calendar) {
                planned.append(nudge)
            }
        }

        let upcoming = planned.filter { ($0.fireDate ?? now) > now }
        return Array(upcoming.sorted { ($0.fireDate ?? now) < ($1.fireDate ?? now) }.prefix(limit))
    }

    /// "Oil Change due in 7 days" and "Oil Change is due today", both at 9:00 AM.
    static func dateAlerts(
        for reminder: MaintenanceReminder,
        on vehicle: Vehicle,
        daysBefore: Int,
        calendar: Calendar = .current
    ) -> [PlannedNotification] {
        guard let dueString = reminder.dueDate,
              let dueDay = ServiceDate.date(from: dueString, calendar: calendar),
              let dueAlert = calendar.date(bySettingHour: hourOfDay, minute: 0, second: 0, of: dueDay),
              let beforeAlert = calendar.date(byAdding: .day, value: -daysBefore, to: dueAlert)
        else {
            return []
        }

        let daysText = daysBefore == 1 ? "1 day" : "\(daysBefore) days"
        return [
            PlannedNotification(
                id: "reminder-\(reminder.id.uuidString)-before",
                title: "\(reminder.title) due in \(daysText)",
                body: vehicle.name,
                fireDate: beforeAlert,
                vehicleID: vehicle.id
            ),
            PlannedNotification(
                id: "reminder-\(reminder.id.uuidString)-due",
                title: "\(reminder.title) is due today",
                body: vehicle.name,
                fireDate: dueAlert,
                vehicleID: vehicle.id
            ),
        ]
    }

    /// Asks for a new reading when the vehicle has an open mileage/hours reminder
    /// but the reading is more than 30 days old. Returns nil when no nudge is needed.
    static func readingNudge(
        for vehicle: Vehicle,
        records: [MaintenanceRecord],
        reminders: [MaintenanceReminder],
        now: Date = .now,
        calendar: Calendar = .current
    ) -> PlannedNotification? {
        guard !vehicle.isArchived, vehicle.usageUnit != .none else {
            return nil
        }
        let hasReadingReminder = reminders.contains { $0.vehicleID == vehicle.id && !$0.isCompleted && $0.dueReading != nil }
        guard hasReadingReminder else {
            return nil
        }

        let readingDate = vehicle.readingUpdatedAt ?? vehicle.createdAt

        // Don't nag about a winterized boat.
        if vehicle.type == .boat {
            let lastService = records
                .filter { $0.vehicleID == vehicle.id }
                .compactMap { ServiceDate.date(from: $0.serviceDate, calendar: calendar) }
                .max() ?? .distantPast
            let lastActivity = max(readingDate, lastService)
            let daysSinceActivity = calendar.dateComponents([.day], from: lastActivity, to: now).day ?? 0
            if daysSinceActivity > offSeasonDays {
                return nil
            }
        }

        // The first nudge is 30 days after the last reading, then every 30 days after that.
        // Picking the next one after now means a nudge never repeats sooner than 30 days.
        guard var fireDate = calendar.date(bySettingHour: hourOfDay, minute: 0, second: 0, of: readingDate) else {
            return nil
        }
        repeat {
            guard let next = calendar.date(byAdding: .day, value: staleReadingDays, to: fireDate) else {
                return nil
            }
            fireDate = next
        } while fireDate <= now

        let what = vehicle.usageUnit == .hours ? "engine hours" : vehicle.usageUnit.name.lowercased()
        return PlannedNotification(
            id: "nudge-\(vehicle.id.uuidString)",
            title: "How many \(what) on \(vehicle.name)?",
            body: "Update it to keep reminders accurate.",
            fireDate: fireDate,
            vehicleID: vehicle.id
        )
    }

    /// Alerts to show right away after the vehicle's reading changed: one for each
    /// reminder that the new reading made Due Soon or Overdue.
    static func readingAlerts(
        for vehicle: Vehicle,
        previousReading: Double?,
        reminders: [MaintenanceReminder]
    ) -> [PlannedNotification] {
        var alerts: [PlannedNotification] = []

        for reminder in reminders where reminder.vehicleID == vehicle.id && !reminder.isCompleted {
            let before = ReminderStatusCalculator.readingStatus(of: reminder, currentReading: previousReading, unit: vehicle.usageUnit) ?? .later
            guard let after = ReminderStatusCalculator.readingStatus(of: reminder, currentReading: vehicle.currentReading, unit: vehicle.usageUnit),
                  after >= .dueSoon,
                  after > before,
                  let left = ReminderStatusCalculator.readingLeft(reminder, currentReading: vehicle.currentReading)
            else {
                continue
            }

            let amount = ReadingFormatter.text(for: abs(left), unit: vehicle.usageUnit)
            alerts.append(PlannedNotification(
                id: "reading-\(reminder.id.uuidString)",
                title: after == .overdue ? "\(reminder.title) is overdue" : "\(reminder.title) due in \(amount)",
                body: after == .overdue ? "\(vehicle.name) · \(amount) over" : vehicle.name,
                fireDate: nil,
                vehicleID: vehicle.id
            ))
        }
        return alerts
    }
}
