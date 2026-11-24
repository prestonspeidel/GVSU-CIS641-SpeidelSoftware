//
//  Vehicle.swift
//  MaintenanceTracker
//
//  A row from the vehicles table. A trailer is also a Vehicle, attached to a boat
//  through parentVehicleID.
//

import Foundation

struct Vehicle: Identifiable, Codable, Hashable {
    let id: UUID
    let userID: UUID
    var parentVehicleID: UUID?
    var name: String
    var type: VehicleType
    var usageUnit: UsageUnit
    var currentReading: Double?
    var readingUpdatedAt: Date?
    var year: Int?
    var make: String?
    var model: String?
    var identifier: String?
    var notes: String?
    var iconSymbol: String?
    var iconColor: String?
    var photoPath: String?
    var archivedAt: Date?
    let createdAt: Date
    var updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case parentVehicleID = "parent_vehicle_id"
        case name
        case type
        case usageUnit = "usage_unit"
        case currentReading = "current_reading"
        case readingUpdatedAt = "reading_updated_at"
        case year
        case make
        case model
        case identifier
        case notes
        case iconSymbol = "icon_symbol"
        case iconColor = "icon_color"
        case photoPath = "photo_path"
        case archivedAt = "archived_at"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }

    var isArchived: Bool {
        archivedAt != nil
    }

    var isTrailer: Bool {
        type == .trailer
    }

    /// "2016 GMC Terrain", or whatever parts are filled in.
    var yearMakeModel: String {
        let parts = [year.map(String.init), make, model].compactMap { $0 }.filter { !$0.isEmpty }
        return parts.joined(separator: " ")
    }

    var symbol: VehicleSymbol {
        iconSymbol.flatMap(VehicleSymbol.init(rawValue:)) ?? type.defaultSymbol
    }

    var symbolColor: VehicleColor {
        VehicleColor.all.first { $0.hex == iconColor } ?? .defaultColor
    }
}

extension Vehicle {
    /// Sample vehicles for previews and tests, matching the mockups.
    static func sample(
        name: String = "Daily Driver",
        type: VehicleType = .suv,
        unit: UsageUnit = .miles,
        reading: Double? = 85214,
        year: Int? = 2016,
        make: String? = "GMC",
        model: String? = "Terrain",
        symbol: VehicleSymbol? = nil,
        colorHex: String? = "#138A7E",
        parentVehicleID: UUID? = nil,
        archived: Bool = false,
        createdAt: Date = .now
    ) -> Vehicle {
        Vehicle(
            id: UUID(),
            userID: UUID(),
            parentVehicleID: parentVehicleID,
            name: name,
            type: type,
            usageUnit: unit,
            currentReading: reading,
            readingUpdatedAt: reading == nil ? nil : .now,
            year: year,
            make: make,
            model: model,
            identifier: nil,
            notes: nil,
            iconSymbol: symbol?.rawValue,
            iconColor: colorHex,
            photoPath: nil,
            archivedAt: archived ? .now : nil,
            createdAt: createdAt,
            updatedAt: createdAt
        )
    }
}
