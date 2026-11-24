//
//  GarageSortOrder.swift
//  MaintenanceTracker
//
//  The options in the Garage sort menu (mockup 2b).
//

import Foundation

enum GarageSortOrder: String, CaseIterable, Identifiable {
    case needsAttention
    case name
    case recentlyServiced
    case year

    var id: String { rawValue }

    var title: String {
        switch self {
        case .needsAttention: "Needs Attention"
        case .name: "Name"
        case .recentlyServiced: "Recently Serviced"
        case .year: "Year"
        }
    }
}
