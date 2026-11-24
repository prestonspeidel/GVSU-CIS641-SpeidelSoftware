//
//  GarageFilter.swift
//  MaintenanceTracker
//
//  The filter chips across the top of the Garage.
//

import Foundation

enum GarageFilter: String, CaseIterable, Identifiable {
    case all
    case carsAndTrucks
    case boats
    case motorcycles
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "All"
        case .carsAndTrucks: "Cars & Trucks"
        case .boats: "Boats"
        case .motorcycles: "Motorcycles"
        case .other: "Other"
        }
    }

    /// Used in the empty message, e.g. "No boats yet."
    var pluralName: String {
        switch self {
        case .all: "vehicles"
        case .carsAndTrucks: "cars or trucks"
        case .boats: "boats"
        case .motorcycles: "motorcycles"
        case .other: "other vehicles"
        }
    }

    func includes(_ type: VehicleType) -> Bool {
        switch self {
        case .all: true
        case .carsAndTrucks: type == .car || type == .truck || type == .suv
        case .boats: type == .boat
        case .motorcycles: type == .motorcycle
        case .other: type == .other
        }
    }
}
