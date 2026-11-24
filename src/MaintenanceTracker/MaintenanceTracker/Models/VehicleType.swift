//
//  VehicleType.swift
//  MaintenanceTracker
//
//  The kinds of vehicles a user can add. Matches the vehicle_type enum in the database.
//

import Foundation

enum VehicleType: String, Codable, CaseIterable {
    case car
    case truck
    case suv
    case motorcycle
    case boat
    case trailer
    case other

    /// The types shown on the first step of Add Vehicle. Trailers are added from a boat instead.
    static let addable: [VehicleType] = [.car, .truck, .suv, .motorcycle, .boat, .other]

    /// Types that drive on roads. They can switch between each other when editing,
    /// because they all measure distance.
    static let roadTypes: [VehicleType] = [.car, .truck, .suv, .motorcycle]

    var displayName: String {
        switch self {
        case .car: "Car"
        case .truck: "Truck"
        case .suv: "SUV"
        case .motorcycle: "Motorcycle"
        case .boat: "Boat"
        case .trailer: "Trailer"
        case .other: "Other"
        }
    }

    var isRoadVehicle: Bool {
        Self.roadTypes.contains(self)
    }

    /// The unit a new vehicle of this type starts with. The user can still change
    /// miles/kilometers for road vehicles, and any unit for "Other".
    var defaultUnit: UsageUnit {
        switch self {
        case .car, .truck, .suv, .motorcycle, .other: UsageUnit.regionDistanceUnit
        case .boat: .hours
        case .trailer: .none
        }
    }

    /// The units the user can pick from on the Add Vehicle form.
    var unitChoices: [UsageUnit] {
        switch self {
        case .car, .truck, .suv, .motorcycle: [.miles, .kilometers]
        case .other: [.miles, .kilometers, .hours]
        case .boat: [.hours]
        case .trailer: [.none]
        }
    }

    var defaultSymbol: VehicleSymbol {
        switch self {
        case .car: .car
        case .truck: .pickup
        case .suv: .suv
        case .motorcycle: .motorcycle
        case .boat: .boat
        case .trailer: .trailer
        case .other: .tractor
        }
    }
}
