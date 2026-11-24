//
//  VehicleFields.swift
//  MaintenanceTracker
//
//  The values sent to Supabase when adding or editing a vehicle.
//  Empty optional fields are sent as null so clearing a field in the form clears it in the database.
//

import Foundation

struct VehicleFields: Encodable, Equatable {
    var name: String
    var type: VehicleType
    var usageUnit: UsageUnit
    var currentReading: Double?
    var year: Int?
    var make: String?
    var model: String?
    var identifier: String?
    var notes: String?
    var iconSymbol: String
    var iconColor: String

    /// Only set when adding a trailer. Never sent on edits, so a trailer stays attached to its boat.
    var parentVehicleID: UUID?

    enum CodingKeys: String, CodingKey {
        case name
        case type
        case usageUnit = "usage_unit"
        case currentReading = "current_reading"
        case year
        case make
        case model
        case identifier
        case notes
        case iconSymbol = "icon_symbol"
        case iconColor = "icon_color"
        case parentVehicleID = "parent_vehicle_id"
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(type, forKey: .type)
        try container.encode(usageUnit, forKey: .usageUnit)
        // encode (not encodeIfPresent) writes null for nil, which clears the column
        try container.encode(currentReading, forKey: .currentReading)
        try container.encode(year, forKey: .year)
        try container.encode(make, forKey: .make)
        try container.encode(model, forKey: .model)
        try container.encode(identifier, forKey: .identifier)
        try container.encode(notes, forKey: .notes)
        try container.encode(iconSymbol, forKey: .iconSymbol)
        try container.encode(iconColor, forKey: .iconColor)
        try container.encodeIfPresent(parentVehicleID, forKey: .parentVehicleID)
    }

    /// A trailer for the given boat, named after it ("Pontoon Trailer").
    static func trailer(for boat: Vehicle) -> VehicleFields {
        VehicleFields(
            name: "\(boat.name) Trailer",
            type: .trailer,
            usageUnit: .none,
            currentReading: nil,
            iconSymbol: VehicleSymbol.trailer.rawValue,
            iconColor: boat.iconColor ?? VehicleColor.defaultColor.hex,
            parentVehicleID: boat.id
        )
    }
}
