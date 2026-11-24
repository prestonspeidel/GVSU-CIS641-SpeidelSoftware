//
//  UsageUnit.swift
//  MaintenanceTracker
//
//  How a vehicle's usage is measured. Matches the usage_unit enum in the database.
//

import Foundation

enum UsageUnit: String, Codable, CaseIterable {
    case miles
    case kilometers
    case hours
    case none  // trailers don't track a reading

    /// Short label shown after a number, e.g. "85,214 mi".
    var abbreviation: String {
        switch self {
        case .miles: "mi"
        case .kilometers: "km"
        case .hours: "hrs"
        case .none: ""
        }
    }

    /// Shown in the unit picker on the Add Vehicle form.
    var name: String {
        switch self {
        case .miles: "Miles"
        case .kilometers: "Kilometers"
        case .hours: "Hours"
        case .none: "None"
        }
    }

    /// Label for the reading field and the vehicle header.
    var readingLabel: String {
        switch self {
        case .miles, .kilometers: "Current Mileage"
        case .hours: "Engine Hours"
        case .none: ""
        }
    }

    /// Miles or kilometers, based on the region set on the device.
    static var regionDistanceUnit: UsageUnit {
        Locale.current.measurementSystem == .us || Locale.current.measurementSystem == .uk ? .miles : .kilometers
    }
}
