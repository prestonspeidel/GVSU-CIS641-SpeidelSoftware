//
//  VehicleDraftTests.swift
//  MaintenanceTrackerTests
//
//  Validation for the Add/Edit Vehicle form.
//

import Foundation
import Testing
@testable import MaintenanceTracker

@MainActor
struct VehicleDraftTests {

    private func validCar() -> VehicleDraft {
        var draft = VehicleDraft(type: .car)
        draft.unit = .miles
        draft.name = "Daily Driver"
        draft.readingText = "85,214"
        return draft
    }

    @Test func newBoatTracksEngineHours() {
        let draft = VehicleDraft(type: .boat)
        #expect(draft.unit == .hours)
        #expect(draft.symbol == .boat)
    }

    @Test func nameAndReadingAreRequired() {
        var draft = VehicleDraft(type: .car)
        #expect(!draft.isValid)

        draft.name = "   "
        draft.readingText = "100"
        #expect(draft.nameError != nil)

        draft.name = "Daily Driver"
        draft.readingText = ""
        #expect(draft.readingError != nil)

        #expect(validCar().isValid)
    }

    @Test func nameCannotBeTooLong() {
        var draft = validCar()
        draft.name = String(repeating: "a", count: 61)
        #expect(draft.nameError != nil)
    }

    @Test func readingMustBeAReasonableNumber() {
        var draft = validCar()
        draft.readingText = "abc"
        #expect(draft.readingError == "Enter a number.")
        draft.readingText = "-5"
        #expect(draft.readingError != nil)
        draft.readingText = "10000000"
        #expect(draft.readingError != nil)
        draft.readingText = "0"
        #expect(draft.readingError == nil)
    }

    @Test func yearIsOptionalButMustBeRealistic() {
        var draft = validCar()
        draft.yearText = ""
        #expect(draft.yearError == nil)
        draft.yearText = "1850"
        #expect(draft.yearError != nil)
        draft.yearText = "20x6"
        #expect(draft.yearError != nil)
        draft.yearText = "2016"
        #expect(draft.yearError == nil)
    }

    @Test func fieldsAreTrimmedAndEmptyOptionalsBecomeNil() {
        var draft = validCar()
        draft.name = "  Daily Driver  "
        draft.make = "  GMC "
        draft.model = ""
        draft.yearText = "2016"

        let fields = draft.fields
        #expect(fields.name == "Daily Driver")
        #expect(fields.make == "GMC")
        #expect(fields.model == nil)
        #expect(fields.year == 2016)
        #expect(fields.currentReading == 85214)
    }

    @Test func trailersHaveNoReading() {
        var draft = VehicleDraft(type: .trailer)
        draft.name = "Pontoon Trailer"
        #expect(!draft.tracksReading)
        #expect(draft.isValid)
        #expect(draft.fields.currentReading == nil)
    }

    @Test func editingStartsFromTheSavedVehicle() {
        let vehicle = Vehicle.sample(name: "Truck", type: .truck, reading: 41020, year: 2021, make: "Ford", model: "F-150", symbol: .pickup, colorHex: "#2F5DA8")
        let draft = VehicleDraft(vehicle: vehicle)
        #expect(draft.name == "Truck")
        #expect(draft.readingText == "41,020")
        #expect(draft.yearText == "2021")
        #expect(draft.symbol == .pickup)
        #expect(draft.color.name == "Blue")
    }
}
