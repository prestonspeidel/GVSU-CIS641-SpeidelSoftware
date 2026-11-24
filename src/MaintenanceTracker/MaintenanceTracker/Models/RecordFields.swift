//
//  RecordFields.swift
//  MaintenanceTracker
//
//  The values sent to Supabase when logging or editing a service.
//  Empty fields are sent as null so clearing one in the form clears it in the database.
//

import Foundation

struct RecordFields: Encodable, Equatable {
    var vehicleID: UUID
    var title: String
    var serviceDate: String
    var reading: Double?
    var cost: Decimal?
    var notes: String?

    enum CodingKeys: String, CodingKey {
        case vehicleID = "vehicle_id"
        case title
        case serviceDate = "service_date"
        case reading
        case cost
        case notes
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(vehicleID, forKey: .vehicleID)
        try container.encode(title, forKey: .title)
        try container.encode(serviceDate, forKey: .serviceDate)
        // encode (not encodeIfPresent) writes null for nil, which clears the column
        try container.encode(reading, forKey: .reading)
        try container.encode(cost, forKey: .cost)
        try container.encode(notes, forKey: .notes)
    }
}
