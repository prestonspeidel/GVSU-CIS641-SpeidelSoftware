//
//  ReminderStatusCalculator.swift
//  MaintenanceTracker
//
//  Decides a reminder's status from today's date and the vehicle's current reading.
//  The status is never saved; it's worked out fresh every time, so it's always up to date.
//
//  A reminder can be due by a date, a reading, or both. Each one is checked on its own,
//  and the more urgent result wins ("whichever comes first").
//

import Foundation

enum ReminderStatusCalculator {
    /// How close something has to be before it counts as Due Soon or Upcoming.
    enum Thresholds {
        static let dueSoonDays = 14
        static let upcomingDays = 60

        static func dueSoonReading(for unit: UsageUnit) -> Double {
            switch unit {
            case .miles: 500
            case .kilometers: 800
            case .hours: 10
            case .none: 0
            }
        }

        static func upcomingReading(for unit: UsageUnit) -> Double {
            switch unit {
            case .miles: 2_000
            case .kilometers: 3_200
            case .hours: 50
            case .none: 0
            }
        }
    }

    static func status(
        of reminder: MaintenanceReminder,
        currentReading: Double?,
        unit: UsageUnit,
        today: Date = .now,
        calendar: Calendar = .current
    ) -> ReminderStatus {
        if reminder.isCompleted {
            return .completed
        }

        var statuses: [ReminderStatus] = []
        if let dateStatus = dateStatus(of: reminder, today: today, calendar: calendar) {
            statuses.append(dateStatus)
        }
        if let readingStatus = readingStatus(of: reminder, currentReading: currentReading, unit: unit) {
            statuses.append(readingStatus)
        }
        return statuses.max() ?? .later
    }

    /// The status from the due date alone, or nil if the reminder has no due date.
    static func dateStatus(of reminder: MaintenanceReminder, today: Date, calendar: Calendar = .current) -> ReminderStatus? {
        guard let daysLeft = daysUntilDue(reminder, today: today, calendar: calendar) else {
            return nil
        }
        if daysLeft < 0 {
            return .overdue
        }
        if daysLeft <= Thresholds.dueSoonDays {
            return .dueSoon
        }
        if daysLeft <= Thresholds.upcomingDays {
            return .upcoming
        }
        return .later
    }

    /// The status from the due reading alone, or nil if the reminder isn't due by a reading.
    static func readingStatus(of reminder: MaintenanceReminder, currentReading: Double?, unit: UsageUnit) -> ReminderStatus? {
        guard let left = readingLeft(reminder, currentReading: currentReading), unit != .none else {
            return nil
        }
        if left < 0 {
            return .overdue
        }
        if left <= Thresholds.dueSoonReading(for: unit) {
            return .dueSoon
        }
        if left <= Thresholds.upcomingReading(for: unit) {
            return .upcoming
        }
        return .later
    }

    /// Whole days from today until the due date. Negative means it's past due.
    static func daysUntilDue(_ reminder: MaintenanceReminder, today: Date, calendar: Calendar = .current) -> Int? {
        guard let dueString = reminder.dueDate,
              let dueDate = ServiceDate.date(from: dueString, calendar: calendar)
        else {
            return nil
        }
        let startOfToday = calendar.startOfDay(for: today)
        return calendar.dateComponents([.day], from: startOfToday, to: dueDate).day
    }

    /// Miles, kilometers or hours left until the due reading. Negative means it's past due.
    static func readingLeft(_ reminder: MaintenanceReminder, currentReading: Double?) -> Double? {
        guard let dueReading = reminder.dueReading, let currentReading else {
            return nil
        }
        return dueReading - currentReading
    }
}
