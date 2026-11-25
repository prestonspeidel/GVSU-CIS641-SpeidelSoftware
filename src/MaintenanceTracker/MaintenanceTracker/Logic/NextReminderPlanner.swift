//
//  NextReminderPlanner.swift
//  MaintenanceTracker
//
//  Works out the next due date and reading when a repeating reminder is completed,
//  using only the interval the user entered (e.g. every 6 months or 5,000 miles).
//
//  The next one is counted from when the work was actually done, not from the old
//  due date, so finishing late doesn't make the next reminder start out overdue.
//

import Foundation

enum NextReminderPlanner {
    struct Plan: Equatable {
        let dueDate: String?
        let dueReading: Double?
    }

    static func plan(
        for reminder: MaintenanceReminder,
        serviceDate: String,
        serviceReading: Double?,
        unit: UsageUnit,
        calendar: Calendar = .current
    ) -> Plan {
        var dueDate: String?
        if let months = reminder.repeatMonths,
           let serviceDay = ServiceDate.date(from: serviceDate, calendar: calendar),
           let nextDay = calendar.date(byAdding: .month, value: months, to: serviceDay) {
            dueDate = ServiceDate.string(from: nextDay, calendar: calendar)
        }

        var dueReading: Double?
        if let interval = reminder.repeatReading, let serviceReading {
            dueReading = rounded(serviceReading + interval, unit: unit)
        }

        return Plan(dueDate: dueDate, dueReading: dueReading)
    }

    /// Rounds to a tidy number: the nearest 100 miles or kilometers, or the nearest hour.
    static func rounded(_ reading: Double, unit: UsageUnit) -> Double {
        let step: Double = unit == .hours ? 1 : 100
        return (reading / step).rounded() * step
    }
}
