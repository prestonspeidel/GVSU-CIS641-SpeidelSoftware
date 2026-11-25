//
//  ReminderPlanningTests.swift
//  MaintenanceTrackerTests
//
//  Scheduling the next reminder, the reminder form rules, and the Garage card pill.
//

import Foundation
import Testing
@testable import MaintenanceTracker

@MainActor
struct ReminderPlanningTests {
    let calendar = Calendar(identifier: .gregorian)
    let car = Vehicle.sample(reading: 85_214)

    // MARK: - NextReminderPlanner

    @Test func nextReminderComesFromTheServiceDateAndReading() {
        let reminder = MaintenanceReminder.sample(repeatMonths: 6, repeatReading: 5_000)
        let plan = NextReminderPlanner.plan(for: reminder, serviceDate: "2026-10-23", serviceReading: 85_214, unit: .miles, calendar: calendar)
        #expect(plan.dueDate == "2027-04-23")
        #expect(plan.dueReading == 90_200)  // 90,214 rounded to the nearest 100
    }

    @Test func monthMathHandlesShortMonths() {
        let reminder = MaintenanceReminder.sample(repeatMonths: 1, repeatReading: nil)
        let plan = NextReminderPlanner.plan(for: reminder, serviceDate: "2027-01-31", serviceReading: nil, unit: .miles, calendar: calendar)
        #expect(plan.dueDate == "2027-02-28")
        #expect(plan.dueReading == nil)
    }

    @Test func engineHoursRoundToTheHour() {
        let reminder = MaintenanceReminder.sample(repeatMonths: nil, repeatReading: 100)
        let plan = NextReminderPlanner.plan(for: reminder, serviceDate: "2026-05-20", serviceReading: 390.4, unit: .hours, calendar: calendar)
        #expect(plan.dueDate == nil)
        #expect(plan.dueReading == 490)
    }

    // MARK: - ReminderDraft

    @Test func newReminderNeedsATitle() {
        var draft = ReminderDraft(vehicle: car)
        #expect(!draft.isValid)
        draft.title = "Tire Rotation"
        #expect(draft.isValid)  // due by date is on by default
    }

    @Test func atLeastOneDueConditionIsRequired() {
        var draft = ReminderDraft(vehicle: car, title: "Tire Rotation")
        draft.hasDueDate = false
        #expect(draft.dueError != nil)
        draft.hasDueReading = true
        draft.dueReadingText = "87,000"
        #expect(draft.isValid)
        #expect(draft.fields(vehicleID: car.id).dueDate == nil)
        #expect(draft.fields(vehicleID: car.id).dueReading == 87_000)
    }

    @Test func repeatNeedsAnInterval() {
        var draft = ReminderDraft(vehicle: car, title: "Oil Change")
        draft.repeats = true
        #expect(draft.repeatError != nil)
        draft.repeatMonthsText = "6"
        #expect(draft.isValid)
        draft.repeatMonthsText = "0"
        #expect(draft.repeatError != nil)
    }

    @Test func turningOffRepeatClearsTheInterval() {
        var draft = ReminderDraft(vehicle: car, title: "Oil Change")
        draft.repeatMonthsText = "6"
        draft.repeats = false
        #expect(draft.fields(vehicleID: car.id).repeatMonths == nil)
    }

    @Test func trailerRemindersAreDateOnly() {
        let trailer = Vehicle.sample(type: .trailer, unit: .none, reading: nil)
        var draft = ReminderDraft(vehicle: trailer, title: "Bearing Grease")
        draft.hasDueReading = true
        draft.dueReadingText = "100"
        #expect(draft.fields(vehicleID: trailer.id).dueReading == nil)
    }

    @Test func editingStartsFromTheSavedReminder() {
        let reminder = MaintenanceReminder.sample(dueDate: "2026-12-12", dueReading: 85_500, repeatMonths: 6, repeatReading: 5_000)
        let draft = ReminderDraft(reminder: reminder, vehicle: car)
        #expect(draft.hasDueDate && draft.hasDueReading && draft.repeats)
        #expect(draft.dueReadingText == "85,500")
        #expect(draft.repeatMonthsText == "6")
    }

    // MARK: - VehicleStatusSummary

    @Test func cardPillSummaries() {
        typealias Item = VehicleStatusSummary.Item

        #expect(VehicleStatusSummary.summary(for: []) == nil)

        let twoOverdue = [Item(title: "Oil Change", status: .overdue, dueText: ""), Item(title: "Air Filter", status: .overdue, dueText: "")]
        #expect(VehicleStatusSummary.summary(for: twoOverdue) == VehicleStatusSummary(text: "2 overdue", status: .overdue))

        let oneOverdue = [Item(title: "Oil Change", status: .overdue, dueText: "820 mi over")]
        #expect(VehicleStatusSummary.summary(for: oneOverdue)?.text == "Oil Change overdue")

        let dueSoon = [Item(title: "Oil Change", status: .dueSoon, dueText: "286 mi left"), Item(title: "Wipers", status: .later, dueText: "")]
        #expect(VehicleStatusSummary.summary(for: dueSoon) == VehicleStatusSummary(text: "Oil Change: 286 mi left", status: .dueSoon))

        let allLater = [Item(title: "Registration", status: .later, dueText: "")]
        #expect(VehicleStatusSummary.summary(for: allLater) == VehicleStatusSummary(text: "All caught up", status: .later))
    }

    // MARK: - Coding

    @Test func decodesAReminderRow() throws {
        let json = """
        {"id": "a2000000-0000-0000-0000-000000000001", "vehicle_id": "a0000000-0000-0000-0000-000000000001",
         "title": "Oil Change", "due_date": "2026-12-12", "due_reading": 85500.0, "repeat_months": 6,
         "repeat_reading": 5000.0, "notes": null, "completed_at": null, "completed_record_id": null,
         "created_at": "2026-11-24T18:00:00Z", "updated_at": "2026-11-24T18:00:00Z"}
        """
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let reminder = try decoder.decode(MaintenanceReminder.self, from: Data(json.utf8))
        #expect(reminder.dueDate == "2026-12-12")
        #expect(reminder.repeats)
        #expect(!reminder.isCompleted)
    }

    @Test func lastRecordWithTheSameTitle() {
        let records: [MaintenanceRecord] = [
            .sample(title: "Oil Change", serviceDate: "2026-06-12", cost: 65),
            .sample(title: "oil change", serviceDate: "2025-12-14", cost: 62),
            .sample(title: "Brakes", serviceDate: "2026-08-01", cost: 575),
        ]
        #expect(RecordDraft.lastRecord(titled: "OIL CHANGE", in: records)?.cost == 65)
        #expect(RecordDraft.lastRecord(titled: "Wipers", in: records) == nil)
    }
}
