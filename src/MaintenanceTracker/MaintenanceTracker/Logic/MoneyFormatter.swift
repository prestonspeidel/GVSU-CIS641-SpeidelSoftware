//
//  MoneyFormatter.swift
//  MaintenanceTracker
//
//  Shows costs in the user's own currency format: "$65.00", "65,00 €".
//

import Foundation

enum MoneyFormatter {
    static func text(for amount: Decimal, locale: Locale = .current) -> String {
        let currencyCode = locale.currency?.identifier ?? "USD"
        return amount.formatted(.currency(code: currencyCode).locale(locale))
    }

    /// Whole amounts drop the cents to keep totals short: "$640" instead of "$640.00".
    static func shortText(for amount: Decimal, locale: Locale = .current) -> String {
        let currencyCode = locale.currency?.identifier ?? "USD"
        let isWholeAmount = amount == amount.rounded(scale: 0)
        if isWholeAmount {
            return amount.formatted(.currency(code: currencyCode).precision(.fractionLength(0)).locale(locale))
        }
        return text(for: amount, locale: locale)
    }
}

private extension Decimal {
    func rounded(scale: Int) -> Decimal {
        var result = Decimal()
        var value = self
        NSDecimalRound(&result, &value, scale, .plain)
        return result
    }
}
