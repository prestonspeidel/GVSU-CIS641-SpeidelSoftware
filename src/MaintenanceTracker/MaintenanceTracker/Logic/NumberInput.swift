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
        guard let number = Double(cleaned(text, locale: locale)), number.isFinite else {
            return nil
        }
        return number
    }

    /// Reads a money amount, rounded to cents. Uses Decimal so $65.10 stays exactly 65.10.
    static func parseMoney(_ text: String, locale: Locale = .current) -> Decimal? {
        let cleanedText = cleaned(text, locale: locale)
        guard Double(cleanedText)?.isFinite == true,
              let amount = Decimal(string: cleanedText, locale: Locale(identifier: "en_US_POSIX"))
        else {
            return nil
        }

        var rounded = Decimal()
        var unrounded = amount
        NSDecimalRound(&rounded, &unrounded, 2, .plain)
        return rounded
    }

    /// Removes currency symbols, thousands separators and spaces, and uses "." for decimals.
    private static func cleaned(_ text: String, locale: Locale) -> String {
        let groupingSeparator = locale.groupingSeparator ?? ","
        let decimalSeparator = locale.decimalSeparator ?? "."
        let currencySymbol = locale.currencySymbol ?? "$"

        return text
            .replacingOccurrences(of: currencySymbol, with: "")
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: groupingSeparator, with: "")
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: decimalSeparator, with: ".")
    }
}
