//
//  DeleteCounts.swift
//  MaintenanceTracker
//
//  How much would be removed by deleting a vehicle, from the vehicle_delete_counts function.
//  Used for the delete confirmation (mockup 12b).
//

import Foundation

struct DeleteCounts: Decodable, Equatable {
    let recordCount: Int
    let reminderCount: Int
    let hasTrailer: Bool

    enum CodingKeys: String, CodingKey {
        case recordCount = "record_count"
        case reminderCount = "reminder_count"
        case hasTrailer = "has_trailer"
    }

    /// "This permanently deletes 14 service records, 3 reminders, and its trailer."
    var summary: String {
        var parts: [String] = []
        if recordCount > 0 {
            parts.append(recordCount == 1 ? "1 service record" : "\(recordCount) service records")
        }
        if reminderCount > 0 {
            parts.append(reminderCount == 1 ? "1 reminder" : "\(reminderCount) reminders")
        }
        if hasTrailer {
            parts.append("its trailer")
        }

        guard !parts.isEmpty else {
            return "This permanently deletes it."
        }
        return "This permanently deletes \(parts.formatted(.list(type: .and)))."
    }
}
