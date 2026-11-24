//
//  LastUpdatedText.swift
//  MaintenanceTracker
//
//  The "Last updated 12 days ago" line under a vehicle's reading.
//

import Foundation

enum LastUpdatedText {
    static func text(for date: Date?, now: Date = .now, calendar: Calendar = .current) -> String {
        guard let date else {
            return "Not updated yet"
        }

        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: now)).day ?? 0

        switch days {
        case ..<1:
            return "Last updated today"
        case 1:
            return "Last updated yesterday"
        case 2..<60:
            return "Last updated \(days) days ago"
        default:
            return "Last updated \(date.formatted(date: .abbreviated, time: .omitted))"
        }
    }
}
