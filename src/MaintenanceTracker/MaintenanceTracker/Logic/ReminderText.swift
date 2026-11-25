//
//  ReminderText.swift
//  MaintenanceTracker
//
//  The words shown for a reminder:
//  - due text:   "286 mi left", "In 9 days", "In 7 mo", "820 mi over", "22 days over"
//  - description: "Dec 12 or 85,500 mi, whichever first · repeats every 6 mo or 5,000 mi"
//  - short description for list rows: "Dec 12 or 85,500 mi"
//

import Foundation

enum ReminderText {
    /// A short phrase for the status pill. Uses whichever condition is more urgent.
    static func dueText(
        for reminder: MaintenanceReminder,
        currentReading: Double?,
        unit: UsageUnit,
        today: Date = .now,
        calendar: Calendar = .current
    ) -> String {
        let dateStatus = ReminderStatusCalculator.dateStatus(of: reminder, today: today, calendar: calendar)
        let readingStatus = ReminderStatusCalculator.readingStatus(of: reminder, currentReading: currentReading, unit: unit)

        let useReading: Bool
        switch (dateStatus, readingStatus) {
        case (.none, .some): useReading = true
        case (.some(let date), .some(let reading)): useReading = reading > date
        default: useReading = false
        }

        if useReading, let left = ReminderStatusCalculator.readingLeft(reminder, currentReading: currentReading) {
            let amount = ReadingFormatter.text(for: abs(left), unit: unit)
            return left < 0 ? "\(amount) over" : "\(amount) left"
        }

        if let days = ReminderStatusCalculator.daysUntilDue(reminder, today: today, calendar: calendar) {
            switch days {
            case ..<(-1): return "\(-days) days over"
            case -1: return "1 day over"
            case 0: return "Due today"
            case 1: return "Tomorrow"
            case 2...ReminderStatusCalculator.Thresholds.upcomingDays: return "In \(days) days"
            default:
                // Far away: months are easier to read than a long date in a small pill.
                let months = Int((Double(days) / 30.44).rounded())
                return "In \(months) mo"
            }
        }

        return ""
    }

    /// When it's due and how it repeats, e.g. "Dec 12 or 85,500 mi, whichever first".
    static func description(for reminder: MaintenanceReminder, unit: UsageUnit) -> String {
        var parts: [String] = []

        let dueReading = reminder.dueReading.map { ReadingFormatter.text(for: $0, unit: unit) }
        switch (reminder.dueDate, dueReading) {
        case (.some(let date), .some(let reading)):
            parts.append("\(shortDate(date)) or \(reading), whichever first")
        case (.some(let date), .none):
            parts.append(ServiceDate.displayText(for: date))
        case (.none, .some(let reading)):
            parts.append("At \(reading)")
        case (.none, .none):
            break
        }

        if let repeatText = repeatText(for: reminder, unit: unit) {
            parts.append(repeatText)
        }
        return parts.joined(separator: " · ")
    }

    /// When it's due, without the extra words, for list rows: "Dec 12 or 85,500 mi".
    static func shortDescription(for reminder: MaintenanceReminder, unit: UsageUnit) -> String {
        let dueReading = reminder.dueReading.map { ReadingFormatter.text(for: $0, unit: unit) }
        switch (reminder.dueDate, dueReading) {
        case (.some(let date), .some(let reading)): return "\(shortDate(date)) or \(reading)"
        case (.some(let date), .none): return ServiceDate.displayText(for: date)
        case (.none, .some(let reading)): return "At \(reading)"
        case (.none, .none): return ""
        }
    }

    /// "repeats yearly", "repeats every 6 mo or 5,000 mi", or nil if it doesn't repeat.
    static func repeatText(for reminder: MaintenanceReminder, unit: UsageUnit) -> String? {
        let readingText = reminder.repeatReading.map { ReadingFormatter.text(for: $0, unit: unit) }

        switch (reminder.repeatMonths, readingText) {
        case (.some(12), .some(let reading)): return "repeats yearly or every \(reading)"
        case (.some(let months), .some(let reading)): return "repeats every \(months) mo or \(reading)"
        case (.some(12), .none): return "repeats yearly"
        case (.some(let months), .none): return "repeats every \(months) mo"
        case (.none, .some(let reading)): return "repeats every \(reading)"
        case (.none, .none): return nil
        }
    }

    /// "Dec 12" for dates this year, "May 31, 2027" otherwise.
    static func shortDate(_ dateString: String, today: Date = .now) -> String {
        guard let date = ServiceDate.date(from: dateString) else {
            return dateString
        }
        let calendar = Calendar.current
        if calendar.component(.year, from: date) == calendar.component(.year, from: today) {
            return date.formatted(.dateTime.month(.abbreviated).day())
        }
        return date.formatted(date: .abbreviated, time: .omitted)
    }
}
