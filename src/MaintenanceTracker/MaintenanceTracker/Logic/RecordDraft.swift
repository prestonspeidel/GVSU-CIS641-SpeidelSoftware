//
//  RecordDraft.swift
//  MaintenanceTracker
//
//  What the user has typed into the Log Service form, plus its validation rules
//  (Activity Diagram 2: enter date, type, reading, cost and notes, then save).
//

import Foundation

struct RecordDraft: Equatable {
    static let maximumTitleLength = 80

    var title = ""
    var date = Date.now
    var readingText = ""
    var costText = ""
    var notes = ""

    /// Trailers don't have a reading, so the form hides that field.
    let tracksReading: Bool

    /// A new service for this vehicle: today's date and its current reading.
    init(vehicle: Vehicle) {
        tracksReading = vehicle.usageUnit != .none
        readingText = vehicle.currentReading.map { ReadingFormatter.number($0) } ?? ""
    }

    /// The form filled in from an existing record, for editing.
    init(record: MaintenanceRecord, vehicle: Vehicle) {
        tracksReading = vehicle.usageUnit != .none
        title = record.title
        date = ServiceDate.date(from: record.serviceDate) ?? .now
        readingText = record.reading.map { ReadingFormatter.number($0) } ?? ""
        costText = record.cost.map { "\($0)" } ?? ""
        notes = record.notes ?? ""
    }

    /// Copies the cost and notes from the last time this service was done,
    /// since things like oil type and price rarely change.
    mutating func fillIn(from lastRecord: MaintenanceRecord) {
        costText = lastRecord.cost.map { "\($0)" } ?? ""
        notes = lastRecord.notes ?? ""
    }

    /// The most recent service with this title (ignoring capitals), if there is one.
    static func lastRecord(titled title: String, in records: [MaintenanceRecord]) -> MaintenanceRecord? {
        records
            .filter { $0.title.caseInsensitiveCompare(title) == .orderedSame }
            .max { $0.serviceDate < $1.serviceDate }
    }

    // MARK: - Validation

    var titleError: String? {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return "Enter what you did, like \"Oil Change\"."
        }
        if trimmed.count > Self.maximumTitleLength {
            return "Keep the title under \(Self.maximumTitleLength) characters."
        }
        return nil
    }

    /// The reading is optional, but if it's filled in it has to be a real number.
    var readingError: String? {
        guard tracksReading, !readingText.isEmpty else {
            return nil
        }
        guard let reading = NumberInput.parse(readingText), reading >= 0, reading < VehicleDraft.maximumReading else {
            return "Enter a number between 0 and 9,999,999."
        }
        return nil
    }

    var costError: String? {
        guard !costText.isEmpty else {
            return nil
        }
        guard let cost = NumberInput.parseMoney(costText), cost >= 0, cost < 100_000_000 else {
            return "Enter an amount like 65.00."
        }
        return nil
    }

    var isValid: Bool {
        titleError == nil && readingError == nil && costError == nil
    }

    // MARK: - Saving

    var reading: Double? {
        tracksReading ? NumberInput.parse(readingText) : nil
    }

    /// The values to save. Only call this when `isValid` is true.
    func fields(vehicleID: UUID) -> RecordFields {
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        return RecordFields(
            vehicleID: vehicleID,
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            serviceDate: ServiceDate.string(from: date),
            reading: reading,
            cost: costText.isEmpty ? nil : NumberInput.parseMoney(costText),
            notes: trimmedNotes.isEmpty ? nil : trimmedNotes
        )
    }
}
