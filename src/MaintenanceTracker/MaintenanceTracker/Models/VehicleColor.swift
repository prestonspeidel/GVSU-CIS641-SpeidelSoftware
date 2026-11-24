//
//  VehicleColor.swift
//  MaintenanceTracker
//
//  The background colors a user can pick for a vehicle symbol (mockup 4).
//

import SwiftUI

/// `hex` is what gets saved in vehicles.icon_color.
struct VehicleColor: Identifiable, Equatable {
    let name: String
    let hex: String

    var id: String { hex }
    var color: Color { Color(hex: hex) }

    static let all: [VehicleColor] = [
        VehicleColor(name: "Marine", hex: "#0A5C73"),
        VehicleColor(name: "Blue", hex: "#2F5DA8"),
        VehicleColor(name: "Teal", hex: "#138A7E"),
        VehicleColor(name: "Green", hex: "#2E7D32"),
        VehicleColor(name: "Orange", hex: "#C4561A"),
        VehicleColor(name: "Red", hex: "#B3261E"),
        VehicleColor(name: "Purple", hex: "#6B4FBB"),
        VehicleColor(name: "Graphite", hex: "#5E5E63"),
    ]

    static let defaultColor = all[0]
}
