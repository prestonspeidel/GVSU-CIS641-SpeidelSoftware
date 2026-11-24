//
//  HistoryGrouping.swift
//  MaintenanceTracker
//
//  Organizes a vehicle's service history by year, newest first, with a total for each year
//  (mockup 5b). Also filters by the search text.
//

import Foundation

struct HistoryYear: Identifiable, Equatable {
    let year: String
    let records: [MaintenanceRecord]
    let total: Decimal

    var id: String { year }
}

enum HistoryGrouping {
    static func years(from records: [MaintenanceRecord], searchText: String = "") -> [HistoryYear] {
        let matching = records.filter { matchesSearch($0, searchText: searchText) }

        let byYear = Dictionary(grouping: matching, by: \.year)

        return byYear.keys.sorted(by: >).map { year in
            let recordsInYear = (byYear[year] ?? []).sorted(by: isNewer)
            let total = recordsInYear.compactMap(\.cost).reduce(0, +)
            return HistoryYear(year: year, records: recordsInYear, total: total)
        }
    }

    /// Total cost of everything done in the given year, e.g. "Spent this year".
    static func total(of records: [MaintenanceRecord], inYear year: String) -> Decimal {
        records.filter { $0.year == year }.compactMap(\.cost).reduce(0, +)
    }

    private static func matchesSearch(_ record: MaintenanceRecord, searchText: String) -> Bool {
        let search = searchText.trimmingCharacters(in: .whitespaces)
        guard !search.isEmpty else {
            return true
        }
        return record.title.localizedStandardContains(search)
            || (record.notes ?? "").localizedStandardContains(search)
    }

    /// Newest service date first; on the same day, the one logged last goes first.
    private static func isNewer(_ first: MaintenanceRecord, _ second: MaintenanceRecord) -> Bool {
        if first.serviceDate != second.serviceDate {
            return first.serviceDate > second.serviceDate
        }
        return first.createdAt > second.createdAt
    }
}
