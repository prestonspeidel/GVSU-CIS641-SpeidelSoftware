//
//  ReadingCheck.swift
//  MaintenanceTracker
//
//  Catches likely typos when someone updates a mileage or engine-hours reading:
//  a reading that went down, or one that jumped up far more than normal.
//

import Foundation

enum ReadingCheck {
    /// A jump bigger than this asks "Is that right?" before saving.
    static func bigJumpLimit(for unit: UsageUnit) -> Double {
        switch unit {
        case .miles, .kilometers: 10_000
        case .hours: 500
        case .none: .infinity
        }
    }

    static func isLower(_ newReading: Double, than oldReading: Double?) -> Bool {
        guard let oldReading else {
            return false
        }
        return newReading < oldReading
    }

    static func isBigJump(from oldReading: Double?, to newReading: Double, unit: UsageUnit) -> Bool {
        guard let oldReading else {
            return false
        }
        return newReading - oldReading > bigJumpLimit(for: unit)
    }
}
