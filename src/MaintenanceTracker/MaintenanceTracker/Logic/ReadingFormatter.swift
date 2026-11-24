//
//  ReadingFormatter.swift
//  MaintenanceTracker
//
//  Turns a mileage or engine-hours number into display text like "85,214 mi" or "420 hrs".
//

import Foundation

enum ReadingFormatter {
    /// "85,214 mi", "420.5 hrs". Returns an empty string for trailers (no reading).
    static func text(for reading: Double?, unit: UsageUnit, locale: Locale = .current) -> String {
        guard let reading, unit != .none else {
            return ""
        }
        return "\(number(reading, locale: locale)) \(unit.abbreviation)"
    }

    /// The number alone with thousands separators and at most one decimal place: "85,214".
    static func number(_ value: Double, locale: Locale = .current) -> String {
        value.formatted(.number.precision(.fractionLength(0...1)).locale(locale))
    }
}
