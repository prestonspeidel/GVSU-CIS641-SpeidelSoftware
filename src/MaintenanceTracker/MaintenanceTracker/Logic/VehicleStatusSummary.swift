//
//  VehicleStatusSummary.swift
//  MaintenanceTracker
//
//  The status pill on a Garage card, summarizing all of a vehicle's open reminders:
//  "2 overdue", "Oil Change: 286 mi left", or "All caught up".
//

import Foundation

struct VehicleStatusSummary: Equatable {
    let text: String
    let status: ReminderStatus

    /// One open reminder with its status and due text already worked out.
    struct Item {
        let title: String
        let status: ReminderStatus
        let dueText: String
    }

    /// Returns nil when the vehicle has no open reminders, so no pill is shown.
    static func summary(for items: [Item]) -> VehicleStatusSummary? {
        guard !items.isEmpty else {
            return nil
        }

        let overdue = items.filter { $0.status == .overdue }
        if overdue.count > 1 {
            return VehicleStatusSummary(text: "\(overdue.count) overdue", status: .overdue)
        }
        if let only = overdue.first {
            return VehicleStatusSummary(text: "\(only.title) overdue", status: .overdue)
        }

        // Items are given most urgent first, so the first one is what matters most.
        if let mostUrgent = items.first, mostUrgent.status == .dueSoon || mostUrgent.status == .upcoming {
            return VehicleStatusSummary(text: "\(mostUrgent.title): \(mostUrgent.dueText)", status: mostUrgent.status)
        }

        return VehicleStatusSummary(text: "All caught up", status: .later)
    }
}
