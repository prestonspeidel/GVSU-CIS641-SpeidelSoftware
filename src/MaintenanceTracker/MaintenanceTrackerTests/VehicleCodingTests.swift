//
//  VehicleCodingTests.swift
//  MaintenanceTrackerTests
//
//  Makes sure vehicles are read from and sent to Supabase with the right column names.
//

import Foundation
import Testing
@testable import MaintenanceTracker

@MainActor
struct VehicleCodingTests {

    @Test func decodesARowFromSupabase() throws {
        let json = """
        {
          "id": "a0000000-0000-0000-0000-000000000001",
          "user_id": "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa",
          "parent_vehicle_id": null,
          "name": "Pontoon",
          "type": "boat",
          "usage_unit": "hours",
          "current_reading": 420.5,
          "reading_updated_at": null,
          "year": 2020,
          "make": "Bennington",
          "model": null,
          "identifier": null,
          "notes": null,
          "icon_symbol": "boat",
          "icon_color": "#0A5C73",
          "photo_path": null,
          "archived_at": null,
          "created_at": "2026-11-24T18:00:00Z",
          "updated_at": "2026-11-24T18:00:00Z"
        }
        """
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let vehicle = try decoder.decode(Vehicle.self, from: Data(json.utf8))

        #expect(vehicle.name == "Pontoon")
        #expect(vehicle.type == .boat)
        #expect(vehicle.usageUnit == .hours)
        #expect(vehicle.currentReading == 420.5)
        #expect(vehicle.symbol == .boat)
        #expect(vehicle.yearMakeModel == "2020 Bennington")
    }

    @Test func sendsNullForClearedFields() throws {
        let fields = VehicleFields(
            name: "Truck", type: .truck, usageUnit: .miles, currentReading: 41020,
            year: nil, make: nil, model: "F-150", identifier: nil, notes: nil,
            iconSymbol: "pickup", iconColor: "#2F5DA8"
        )
        let object = try JSONSerialization.jsonObject(with: JSONEncoder().encode(fields)) as? [String: Any]

        #expect(object?["usage_unit"] as? String == "miles")
        #expect(object?["make"] is NSNull)
        #expect(object?["year"] is NSNull)
        // parent_vehicle_id is left out entirely so edits never detach a trailer
        #expect(object?.keys.contains("parent_vehicle_id") == false)
    }

    @Test func trailerFieldsPointAtTheBoat() {
        let boat = Vehicle.sample(name: "Pontoon", type: .boat, unit: .hours, colorHex: "#138A7E")
        let fields = VehicleFields.trailer(for: boat)

        #expect(fields.name == "Pontoon Trailer")
        #expect(fields.type == .trailer)
        #expect(fields.usageUnit == UsageUnit.none)
        #expect(fields.currentReading == nil)
        #expect(fields.parentVehicleID == boat.id)
        #expect(fields.iconColor == "#138A7E")
    }
}
