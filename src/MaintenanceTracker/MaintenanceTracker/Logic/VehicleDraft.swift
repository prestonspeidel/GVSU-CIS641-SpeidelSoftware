//
//  VehicleDraft.swift
//  MaintenanceTracker
//
//  What the user has typed into the Add/Edit Vehicle form, plus the validation rules
//  from Activity Diagram 1 ("Is required info complete?").
//

import Foundation

struct VehicleDraft: Equatable {
    static let maximumNameLength = 60
    static let maximumReading: Double = 10_000_000

    var type: VehicleType
    var unit: UsageUnit
    var name = ""
    var readingText = ""
    var yearText = ""
    var make = ""
    var model = ""
    var identifier = ""
    var notes = ""
    var symbol: VehicleSymbol
    var color: VehicleColor
    var hasTrailer = false

    /// A blank form for a new vehicle of the chosen type.
    init(type: VehicleType) {
        self.type = type
        self.unit = type.defaultUnit
        self.symbol = type.defaultSymbol
        self.color = .defaultColor
    }

    /// A form filled in from an existing vehicle, for editing.
    init(vehicle: Vehicle) {
        type = vehicle.type
        unit = vehicle.usageUnit
        name = vehicle.name
        readingText = vehicle.currentReading.map { ReadingFormatter.number($0) } ?? ""
        yearText = vehicle.year.map(String.init) ?? ""
        make = vehicle.make ?? ""
        model = vehicle.model ?? ""
        identifier = vehicle.identifier ?? ""
        notes = vehicle.notes ?? ""
        symbol = vehicle.symbol
        color = vehicle.symbolColor
    }

    var tracksReading: Bool {
        unit != .none
    }

    // MARK: - Validation

    var nameError: String? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return "Enter a name, like \"Daily Driver\"."
        }
        if trimmed.count > Self.maximumNameLength {
            return "Keep the name under \(Self.maximumNameLength) characters."
        }
        return nil
    }

    var readingError: String? {
        guard tracksReading else {
            return nil
        }
        guard let reading = NumberInput.parse(readingText) else {
            return readingText.isEmpty ? "Enter the current \(unit == .hours ? "engine hours" : "mileage")." : "Enter a number."
        }
        if reading < 0 || reading >= Self.maximumReading {
            return "Enter a number between 0 and 9,999,999."
        }
        return nil
    }

    var yearError: String? {
        guard !yearText.isEmpty else {
            return nil
        }
        let nextYear = Calendar.current.component(.year, from: .now) + 1
        guard let year = Int(yearText), (1900...nextYear).contains(year) else {
            return "Enter a year between 1900 and \(nextYear)."
        }
        return nil
    }

    var isValid: Bool {
        nameError == nil && readingError == nil && yearError == nil
    }

    // MARK: - Saving

    /// The values to save. Only call this when `isValid` is true.
    var fields: VehicleFields {
        VehicleFields(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            type: type,
            usageUnit: unit,
            currentReading: tracksReading ? NumberInput.parse(readingText) : nil,
            year: Int(yearText),
            make: cleanedOptional(make),
            model: cleanedOptional(model),
            identifier: cleanedOptional(identifier),
            notes: cleanedOptional(notes),
            iconSymbol: symbol.rawValue,
            iconColor: color.hex
        )
    }

    /// Trims the text and turns an empty field into nil, so it's saved as empty in the database.
    private func cleanedOptional(_ text: String) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
