//
//  GarageSorterTests.swift
//  MaintenanceTrackerTests
//

import Foundation
import Testing
@testable import MaintenanceTracker

@MainActor
struct GarageSorterTests {
    let truck = Vehicle.sample(name: "Truck", type: .truck, year: 2021, make: "Ford", model: "F-150")
    let suv = Vehicle.sample(name: "Daily Driver", type: .suv, year: 2016, make: "GMC", model: "Terrain")
    let boat = Vehicle.sample(name: "Pontoon", type: .boat, unit: .hours, year: 2020, make: "Bennington", model: nil)
    let bike = Vehicle.sample(name: "Bike", type: .motorcycle, year: nil, make: "Honda", model: "Rebel")
    let tractor = Vehicle.sample(name: "Tractor", type: .other, year: 1998, make: "John Deere", model: nil)

    var trailer: Vehicle {
        Vehicle.sample(name: "Pontoon Trailer", type: .trailer, unit: .none, reading: nil, parentVehicleID: boat.id)
    }

    var all: [Vehicle] {
        [truck, suv, boat, bike, tractor, trailer]
    }

    private func names(_ vehicles: [Vehicle]) -> [String] {
        vehicles.map(\.name)
    }

    @Test func trailersNeverShowAsTheirOwnCard() {
        let result = GarageSorter(sortOrder: .name).apply(to: all)
        #expect(!result.contains { $0.isTrailer })
        #expect(result.count == 5)
    }

    @Test func carsAndTrucksFilterIncludesSUVs() {
        let result = GarageSorter(filter: .carsAndTrucks, sortOrder: .name).apply(to: all)
        #expect(names(result) == ["Daily Driver", "Truck"])
    }

    @Test func boatsFilter() {
        #expect(names(GarageSorter(filter: .boats).apply(to: all)) == ["Pontoon"])
    }

    @Test func motorcyclesAndOtherFilters() {
        #expect(names(GarageSorter(filter: .motorcycles).apply(to: all)) == ["Bike"])
        #expect(names(GarageSorter(filter: .other).apply(to: all)) == ["Tractor"])
    }

    @Test func searchMatchesNameMakeModelAndYear() {
        #expect(names(GarageSorter(searchText: "ford").apply(to: all)) == ["Truck"])
        #expect(names(GarageSorter(searchText: "daily").apply(to: all)) == ["Daily Driver"])
        #expect(names(GarageSorter(searchText: "2016").apply(to: all)) == ["Daily Driver"])
        #expect(GarageSorter(searchText: "zzz").apply(to: all).isEmpty)
    }

    @Test func searchAndFilterWorkTogether() {
        let result = GarageSorter(filter: .boats, searchText: "ford").apply(to: all)
        #expect(result.isEmpty)
    }

    @Test func nameSortIsAlphabetical() {
        let result = GarageSorter(sortOrder: .name).apply(to: all)
        #expect(names(result) == ["Bike", "Daily Driver", "Pontoon", "Tractor", "Truck"])
    }

    @Test func yearSortPutsNewestFirstAndMissingYearsLast() {
        let result = GarageSorter(sortOrder: .year).apply(to: all)
        #expect(names(result) == ["Truck", "Pontoon", "Daily Driver", "Tractor", "Bike"])
    }

    @Test func needsAttentionPutsMostUrgentFirst() {
        var sorter = GarageSorter(sortOrder: .needsAttention)
        sorter.urgency = [boat.id: 2, bike.id: 3]
        #expect(names(sorter.apply(to: all)) == ["Bike", "Pontoon", "Daily Driver", "Tractor", "Truck"])
    }

    @Test func recentlyServicedPutsNeverServicedLast() {
        var sorter = GarageSorter(sortOrder: .recentlyServiced)
        sorter.lastServiceDates = [
            suv.id: Date(timeIntervalSince1970: 2_000),
            tractor.id: Date(timeIntervalSince1970: 1_000),
        ]
        #expect(names(sorter.apply(to: all)) == ["Daily Driver", "Tractor", "Bike", "Pontoon", "Truck"])
    }
}
