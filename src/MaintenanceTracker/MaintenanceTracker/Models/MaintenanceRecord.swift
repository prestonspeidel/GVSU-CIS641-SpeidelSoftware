//
//  MaintenanceRecord.swift
//  MaintenanceTracker
//
//  A row from the maintenance_records table: maintenance that has been done.
//

import Foundation

struct MaintenanceRecord: Identifiable, Codable, Hashable {
    let id: UUID
    let vehicleID: UUID
    var title: String
    /// The day of the service as "2026-06-12". See ServiceDate.
    var serviceDate: String
    var reading: Double?
    var cost: Decimal?
    var notes: String?
    let createdAt: Date
    var updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case vehicleID = "vehicle_id"
        case title
        case serviceDate = "service_date"
        case reading
        case cost
        case notes
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }

    /// The year as text, e.g. "2026", used to group the history.
    var year: String {
        String(serviceDate.prefix(4))
    }
}

extension MaintenanceRecord {
    /// A sample record for previews and tests.
    static func sample(
        vehicleID: UUID = UUID(),
        title: String = "Oil Change",
        serviceDate: String = "2026-06-12",
        reading: Double? = 82_500,
        cost: Decimal? = 65,
        notes: String? = "Mobil 1 5W-30 full synthetic, PF63 filter"
    ) -> MaintenanceRecord {
        MaintenanceRecord(
            id: UUID(),
            vehicleID: vehicleID,
            title: title,
            serviceDate: serviceDate,
            reading: reading,
            cost: cost,
            notes: notes,
            createdAt: .now,
            updatedAt: .now
        )
    }
}
