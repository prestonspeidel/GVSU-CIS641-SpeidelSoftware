//
//  GarageSorter.swift
//  MaintenanceTracker
//
//  Decides which vehicles show in the Garage and in what order,
//  based on the filter chip, the search text, and the sort menu.
//

import Foundation

struct GarageSorter {
    var filter: GarageFilter = .all
    var searchText = ""
    var sortOrder: GarageSortOrder = .needsAttention

    /// How urgent each vehicle's maintenance is (higher = more urgent).
    /// Filled in once reminders exist; vehicles without an entry count as 0.
    var urgency: [UUID: Int] = [:]

    /// The most recent service date for each vehicle, once service records exist.
    var lastServiceDates: [UUID: Date] = [:]

    func apply(to vehicles: [Vehicle]) -> [Vehicle] {
        vehicles
            .filter { !$0.isTrailer && filter.includes($0.type) && matchesSearch($0) }
            .sorted(by: comesBefore)
    }

    private func matchesSearch(_ vehicle: Vehicle) -> Bool {
        let search = searchText.trimmingCharacters(in: .whitespaces)
        guard !search.isEmpty else {
            return true
        }
        let searchableText = "\(vehicle.name) \(vehicle.yearMakeModel)"
        return searchableText.localizedStandardContains(search)
    }

    private func comesBefore(_ first: Vehicle, _ second: Vehicle) -> Bool {
        switch sortOrder {
        case .needsAttention:
            let firstUrgency = urgency[first.id] ?? 0
            let secondUrgency = urgency[second.id] ?? 0
            if firstUrgency != secondUrgency {
                return firstUrgency > secondUrgency
            }

        case .name:
            break

        case .recentlyServiced:
            // Vehicles that have never been serviced go last.
            let firstDate = lastServiceDates[first.id] ?? .distantPast
            let secondDate = lastServiceDates[second.id] ?? .distantPast
            if firstDate != secondDate {
                return firstDate > secondDate
            }

        case .year:
            // Newest first; vehicles without a year go last.
            let firstYear = first.year ?? 0
            let secondYear = second.year ?? 0
            if firstYear != secondYear {
                return firstYear > secondYear
            }
        }

        // Ties (and the Name sort) fall back to alphabetical order.
        return first.name.localizedStandardCompare(second.name) == .orderedAscending
    }
}
