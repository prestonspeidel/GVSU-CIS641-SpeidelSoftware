//
//  MaintenanceReminder.swift
//  MaintenanceTracker
//
//  A row from the maintenance_reminders table: maintenance that is planned.
//  It's due by a date, a reading, or both, whichever comes first.
//

import Foundation

struct MaintenanceReminder: Identifiable, Codable, Hashable {
    let id: UUID
    let vehicleID: UUID
    var title: String
    /// The due day as "2026-12-12". See ServiceDate.
    var dueDate: String?
    var dueReading: Double?
    /// The user's own repeat interval, e.g. every 6 months and/or every 5,000 miles.
    var repeatMonths: Int?
    var repeatReading: Double?
    var notes: String?
    var completedAt: Date?
    var completedRecordID: UUID?
    let createdAt: Date
    var updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case vehicleID = "vehicle_id"
        case title
        case dueDate = "due_date"
        case dueReading = "due_reading"
        case repeatMonths = "repeat_months"
        case repeatReading = "repeat_reading"
        case notes
        case completedAt = "completed_at"
        case completedRecordID = "completed_record_id"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }

    var isCompleted: Bool {
        completedAt != nil
    }

    var repeats: Bool {
        repeatMonths != nil || repeatReading != nil
    }
}

extension MaintenanceReminder {
    /// A sample reminder for previews and tests.
    static func sample(
        vehicleID: UUID = UUID(),
        title: String = "Oil Change",
        dueDate: String? = "2026-12-12",
        dueReading: Double? = 85_500,
        repeatMonths: Int? = 6,
        repeatReading: Double? = 5_000,
        completed: Bool = false
    ) -> MaintenanceReminder {
        MaintenanceReminder(
            id: UUID(),
            vehicleID: vehicleID,
            title: title,
            dueDate: dueDate,
            dueReading: dueReading,
            repeatMonths: repeatMonths,
            repeatReading: repeatReading,
            notes: nil,
            completedAt: completed ? .now : nil,
            completedRecordID: nil,
            createdAt: .now,
            updatedAt: .now
        )
    }
}
