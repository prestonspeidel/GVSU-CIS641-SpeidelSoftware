//
//  ServiceDate.swift
//  MaintenanceTracker
//
//  Converts between a calendar day ("2026-06-12", how Postgres stores a date column)
//  and a Date. Keeping service dates as plain days avoids time zones moving them
//  to the day before or after.
//

import Foundation

enum ServiceDate {
    /// "2026-06-12" for the given day in the user's calendar.
    static func string(from date: Date, calendar: Calendar = .current) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 1, parts.day ?? 1)
    }

    /// Midnight at the start of that day in the user's calendar.
    static func date(from string: String, calendar: Calendar = .current) -> Date? {
        let parts = string.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else {
            return nil
        }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }

    /// "Jun 12, 2026"
    static func displayText(for string: String) -> String {
        guard let date = date(from: string) else {
            return string
        }
        return date.formatted(date: .abbreviated, time: .omitted)
    }
}
