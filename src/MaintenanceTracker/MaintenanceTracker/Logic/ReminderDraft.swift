//
//  ReminderDraft.swift
//  MaintenanceTracker
//
//  What the user has typed into the Add/Edit Reminder form (mockup 9), plus its rules.
//  A reminder needs a title and at least one "due by" condition: a date, a reading, or both.
//

import Foundation

struct ReminderDraft: Equatable {
    var title = ""
    var hasDueDate = true
    var dueDate: Date
    var hasDueReading = false
    var dueReadingText = ""
    var repeats = false
    var repeatMonthsText = ""
    var repeatReadingText = ""
    var notes = ""

    /// Trailers don't track a reading, so their reminders are date-only.
    let tracksReading: Bool

    /// A new reminder, due three months from today by default.
    init(vehicle: Vehicle, title: String = "", today: Date = .now) {
        tracksReading = vehicle.usageUnit != .none
        self.title = title
        dueDate = Calendar.current.date(byAdding: .month, value: 3, to: today) ?? today
    }

    /// The form filled in from an existing reminder, for editing.
    init(reminder: MaintenanceReminder, vehicle: Vehicle) {
        tracksReading = vehicle.usageUnit != .none
        title = reminder.title
        hasDueDate = reminder.dueDate != nil
        dueDate = reminder.dueDate.flatMap { ServiceDate.date(from: $0) } ?? .now
        hasDueReading = reminder.dueReading != nil
        dueReadingText = reminder.dueReading.map { ReadingFormatter.number($0) } ?? ""
        repeats = reminder.repeats
        repeatMonthsText = reminder.repeatMonths.map(String.init) ?? ""
        repeatReadingText = reminder.repeatReading.map { ReadingFormatter.number($0) } ?? ""
        notes = reminder.notes ?? ""
    }

    // MARK: - Validation

    var titleError: String? {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return "Enter what needs doing, like \"Oil Change\"."
        }
        if trimmed.count > RecordDraft.maximumTitleLength {
            return "Keep the title under \(RecordDraft.maximumTitleLength) characters."
        }
        return nil
    }

    var dueError: String? {
        let usesReading = tracksReading && hasDueReading
        if !hasDueDate && !usesReading {
            return "Turn on a date or a reading so the reminder knows when it's due."
        }
        if usesReading {
            guard let reading = dueReading, reading > 0, reading < VehicleDraft.maximumReading else {
                return "Enter the reading it's due at."
            }
        }
        return nil
    }

    var repeatError: String? {
        guard repeats else {
            return nil
        }
        if repeatMonthsText.isEmpty && repeatReadingText.isEmpty {
            return "Enter how often it repeats."
        }
        if !repeatMonthsText.isEmpty {
            guard let months = Int(repeatMonthsText), (1...120).contains(months) else {
                return "Enter a number of months from 1 to 120."
            }
        }
        if !repeatReadingText.isEmpty {
            guard let reading = NumberInput.parse(repeatReadingText), reading > 0 else {
                return "Enter a positive number."
            }
        }
        return nil
    }

    var isValid: Bool {
        titleError == nil && dueError == nil && repeatError == nil
    }

    // MARK: - Saving

    var dueReading: Double? {
        guard tracksReading && hasDueReading else {
            return nil
        }
        return NumberInput.parse(dueReadingText)
    }

    /// The values to save. Only call this when `isValid` is true.
    func fields(vehicleID: UUID) -> ReminderFields {
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        return ReminderFields(
            vehicleID: vehicleID,
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            dueDate: hasDueDate ? ServiceDate.string(from: dueDate) : nil,
            dueReading: dueReading,
            repeatMonths: repeats ? Int(repeatMonthsText) : nil,
            repeatReading: repeats && tracksReading ? NumberInput.parse(repeatReadingText) : nil,
            notes: trimmedNotes.isEmpty ? nil : trimmedNotes
        )
    }

    /// A reminder built from the form, so the form can preview its status before saving.
    func previewReminder(vehicleID: UUID) -> MaintenanceReminder {
        let fields = fields(vehicleID: vehicleID)
        return MaintenanceReminder(
            id: UUID(),
            vehicleID: vehicleID,
            title: fields.title,
            dueDate: fields.dueDate,
            dueReading: fields.dueReading,
            repeatMonths: fields.repeatMonths,
            repeatReading: fields.repeatReading,
            notes: nil,
            completedAt: nil,
            completedRecordID: nil,
            createdAt: .now,
            updatedAt: .now
        )
    }
}
