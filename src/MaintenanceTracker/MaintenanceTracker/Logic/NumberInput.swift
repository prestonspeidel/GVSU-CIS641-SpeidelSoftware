//
//  NumberInput.swift
//  MaintenanceTracker
//
//  Reads a number typed into a text field, allowing the formats people actually type:
//  "85214", "85,214", "420.5", "$65.00".
//

import Foundation

enum NumberInput {
    static func parse(_ text: String, locale: Locale = .current) -> Double? {
        let groupingSeparator = locale.groupingSeparator ?? ","
        let decimalSeparator = locale.decimalSeparator ?? "."
        let currencySymbol = locale.currencySymbol ?? "$"

        let cleaned = text
            .replacingOccurrences(of: currencySymbol, with: "")
            .replacingOccurrences(of: groupingSeparator, with: "")
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: decimalSeparator, with: ".")

        guard let number = Double(cleaned), number.isFinite else {
            return nil
        }
        return number
    }
}
