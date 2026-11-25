//
//  ReminderStatus.swift
//  MaintenanceTracker
//
//  The states from the MaintenanceReminder state machine diagram:
//  Created (shown as "Later") → Upcoming → Due Soon → Overdue, and Completed.
//

import Foundation

enum ReminderStatus: Int, Comparable, CaseIterable {
    case completed = 0
    case later = 1
    case upcoming = 2
    case dueSoon = 3
    case overdue = 4

    /// Section titles on the Upcoming tab.
    var title: String {
        switch self {
        case .completed: "Completed"
        case .later: "Later"
        case .upcoming: "Upcoming"
        case .dueSoon: "Due Soon"
        case .overdue: "Overdue"
        }
    }

    /// Higher is more urgent, so sorting by this puts overdue work first.
    static func < (first: ReminderStatus, second: ReminderStatus) -> Bool {
        first.rawValue < second.rawValue
    }
}
