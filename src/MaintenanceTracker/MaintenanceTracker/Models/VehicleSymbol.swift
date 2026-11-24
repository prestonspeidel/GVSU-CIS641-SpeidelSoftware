//
//  VehicleSymbol.swift
//  MaintenanceTracker
//
//  The symbols a user can pick for a vehicle (mockup 4).
//  The raw value is what gets saved in vehicles.icon_symbol.
//

import SwiftUI

enum VehicleSymbol: String, CaseIterable, Identifiable {
    case car
    case suv
    case pickup
    case van
    case rv
    case motorcycle
    case scooter
    case tractor
    case boat
    case sailboat
    case jetski
    case trailer

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .car: "Car"
        case .suv: "SUV"
        case .pickup: "Pickup"
        case .van: "Van"
        case .rv: "RV"
        case .motorcycle: "Motorcycle"
        case .scooter: "Scooter"
        case .tractor: "Tractor"
        case .boat: "Boat"
        case .sailboat: "Sailboat"
        case .jetski: "Jet Ski"
        case .trailer: "Trailer"
        }
    }

    /// The drawing in Assets.xcassets/VehicleIcons.
    var image: Image {
        Image("vehicle-\(rawValue)")
    }
}
