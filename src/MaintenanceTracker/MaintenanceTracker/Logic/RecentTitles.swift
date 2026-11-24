//
//  RecentTitles.swift
//  MaintenanceTracker
//
//  The quick-pick chips under the Title field on Log Service. They come only from
//  titles the user has already used on this vehicle; the app never suggests its own.
//

import Foundation

enum RecentTitles {
    static let maximumCount = 8

    /// Most-used titles first. "oil change" and "Oil Change" count as the same title,
    /// and the most recent spelling is the one shown.
    static func titles(from records: [MaintenanceRecord]) -> [String] {
        let newestFirst = records.sorted { $0.serviceDate > $1.serviceDate }

        var countByKey: [String: Int] = [:]
        var spellingByKey: [String: String] = [:]
        var firstSeenOrder: [String] = []

        for record in newestFirst {
            let title = record.title.trimmingCharacters(in: .whitespacesAndNewlines)
            let key = title.lowercased()
            guard !key.isEmpty else {
                continue
            }
            if countByKey[key] == nil {
                firstSeenOrder.append(key)
                spellingByKey[key] = title
            }
            countByKey[key, default: 0] += 1
        }

        // Sort by how often each title is used; ties keep the most recently used first.
        let ranked = firstSeenOrder.enumerated().sorted { first, second in
            let firstCount = countByKey[first.element] ?? 0
            let secondCount = countByKey[second.element] ?? 0
            if firstCount != secondCount {
                return firstCount > secondCount
            }
            return first.offset < second.offset
        }

        return ranked.prefix(maximumCount).compactMap { spellingByKey[$0.element] }
    }
}
