//
//  ReminderFields.swift
//  MaintenanceTracker
//
//  The values sent to Supabase when adding or editing a reminder.
//  Empty fields are sent as null so turning off a condition clears it in the database.
//

import Foundation

struct ReminderFields: Encodable, Equatable {
    var vehicleID: UUID
    var title: String
    var dueDate: String?
    var dueReading: Double?
    var repeatMonths: Int? = nil
    var repeatReading: Double? = nil
    var notes: String? = nil

    enum CodingKeys: String, CodingKey {
        case vehicleID = "vehicle_id"
        case title
        case dueDate = "due_date"
        case dueReading = "due_reading"
        case repeatMonths = "repeat_months"
        case repeatReading = "repeat_reading"
        case notes
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(vehicleID, forKey: .vehicleID)
        try container.encode(title, forKey: .title)
        // encode (not encodeIfPresent) writes null for nil, which clears the column
        try container.encode(dueDate, forKey: .dueDate)
        try container.encode(dueReading, forKey: .dueReading)
        try container.encode(repeatMonths, forKey: .repeatMonths)
        try container.encode(repeatReading, forKey: .repeatReading)
        try container.encode(notes, forKey: .notes)
    }
}
