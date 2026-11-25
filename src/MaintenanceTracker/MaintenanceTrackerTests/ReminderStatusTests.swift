//
//  ReminderStatusTests.swift
//  MaintenanceTrackerTests
//
//  The reminder status rules (the state machine): Later → Upcoming → Due Soon → Overdue,
//  plus Completed. Each condition is checked on its own and the more urgent one wins.
//

import Foundation
import Testing
@testable import MaintenanceTracker

@MainActor
struct ReminderStatusTests {
    let calendar = Calendar(identifier: .gregorian)
    /// Nov 24, 2026 at noon.
    var today: Date {
        calendar.date(from: DateComponents(year: 2026, month: 11, day: 24, hour: 12))!
    }

    private func day(_ offset: Int) -> String {
        ServiceDate.string(from: calendar.date(byAdding: .day, value: offset, to: today)!, calendar: calendar)
    }

    private func dateOnly(dueIn days: Int) -> MaintenanceReminder {
        .sample(dueDate: day(days), dueReading: nil)
    }

    private func readingOnly(dueAt reading: Double) -> MaintenanceReminder {
        .sample(dueDate: nil, dueReading: reading)
    }

    private func status(_ reminder: MaintenanceReminder, reading: Double? = 85_000, unit: UsageUnit = .miles) -> ReminderStatus {
        ReminderStatusCalculator.status(of: reminder, currentReading: reading, unit: unit, today: today, calendar: calendar)
    }

    // MARK: - Date only

    @Test func dateStatuses() {
        #expect(status(dateOnly(dueIn: -1)) == .overdue)
        #expect(status(dateOnly(dueIn: 0)) == .dueSoon)   // due today
        #expect(status(dateOnly(dueIn: 14)) == .dueSoon)
        #expect(status(dateOnly(dueIn: 15)) == .upcoming)
        #expect(status(dateOnly(dueIn: 60)) == .upcoming)
        #expect(status(dateOnly(dueIn: 61)) == .later)
    }

    // MARK: - Reading only

    @Test func mileageStatuses() {
        #expect(status(readingOnly(dueAt: 84_999)) == .overdue)
        #expect(status(readingOnly(dueAt: 85_000)) == .dueSoon)  // exactly at the due reading
        #expect(status(readingOnly(dueAt: 85_500)) == .dueSoon)
        #expect(status(readingOnly(dueAt: 85_501)) == .upcoming)
        #expect(status(readingOnly(dueAt: 87_000)) == .upcoming)
        #expect(status(readingOnly(dueAt: 87_001)) == .later)
    }

    @Test func kilometerThresholdsAreLarger() {
        #expect(status(readingOnly(dueAt: 85_800), unit: .kilometers) == .dueSoon)
        #expect(status(readingOnly(dueAt: 85_800), unit: .miles) == .upcoming)
    }

    @Test func engineHourStatuses() {
        #expect(status(readingOnly(dueAt: 419), reading: 420, unit: .hours) == .overdue)
        #expect(status(readingOnly(dueAt: 430), reading: 420, unit: .hours) == .dueSoon)
        #expect(status(readingOnly(dueAt: 470), reading: 420, unit: .hours) == .upcoming)
        #expect(status(readingOnly(dueAt: 471), reading: 420, unit: .hours) == .later)
    }

    // MARK: - Both conditions

    @Test func theMoreUrgentConditionWins() {
        // Date is far away, but the mileage is almost there.
        let mileageFirst = MaintenanceReminder.sample(dueDate: day(200), dueReading: 85_200)
        #expect(status(mileageFirst) == .dueSoon)

        // Mileage is far away, but the date has passed.
        let dateFirst = MaintenanceReminder.sample(dueDate: day(-3), dueReading: 95_000)
        #expect(status(dateFirst) == .overdue)
    }

    // MARK: - Special cases

    @Test func completedOverridesEverything() {
        let done = MaintenanceReminder.sample(dueDate: day(-30), dueReading: 1, completed: true)
        #expect(status(done) == .completed)
    }

    @Test func trailersOnlyUseTheDate() {
        let reminder = MaintenanceReminder.sample(dueDate: day(100), dueReading: 1)
        #expect(status(reminder, reading: nil, unit: .none) == .later)
    }

    @Test func readingOnlyReminderWithoutAKnownReadingIsLater() {
        #expect(status(readingOnly(dueAt: 90_000), reading: nil) == .later)
    }

    // MARK: - Text

    @Test func dueTextUsesTheMoreUrgentCondition() {
        let mileageFirst = MaintenanceReminder.sample(dueDate: day(200), dueReading: 85_286)
        #expect(ReminderText.dueText(for: mileageFirst, currentReading: 85_000, unit: .miles, today: today, calendar: calendar) == "286 mi left")

        let overMileage = MaintenanceReminder.sample(dueDate: nil, dueReading: 84_180)
        #expect(ReminderText.dueText(for: overMileage, currentReading: 85_000, unit: .miles, today: today, calendar: calendar) == "820 mi over")
    }

    @Test func dueTextForDates() {
        func text(_ days: Int) -> String {
            ReminderText.dueText(for: dateOnly(dueIn: days), currentReading: nil, unit: .miles, today: today, calendar: calendar)
        }
        #expect(text(-22) == "22 days over")
        #expect(text(-1) == "1 day over")
        #expect(text(0) == "Due today")
        #expect(text(1) == "Tomorrow")
        #expect(text(9) == "In 9 days")
        #expect(text(213) == "In 7 mo")
    }

    @Test func descriptionAndRepeatText() {
        let reminder = MaintenanceReminder.sample(dueDate: "2026-12-12", dueReading: 85_500, repeatMonths: 6, repeatReading: 5_000)
        let description = ReminderText.description(for: reminder, unit: .miles)
        #expect(description.contains("or 85,500 mi, whichever first"))
        #expect(description.hasSuffix("repeats every 6 mo or 5,000 mi"))
        #expect(ReminderText.shortDescription(for: reminder, unit: .miles).hasSuffix("or 85,500 mi"))

        let yearly = MaintenanceReminder.sample(dueDate: "2027-05-31", dueReading: nil, repeatMonths: 12, repeatReading: nil)
        #expect(ReminderText.repeatText(for: yearly, unit: .miles) == "repeats yearly")
        #expect(ReminderText.repeatText(for: .sample(repeatMonths: nil, repeatReading: nil), unit: .miles) == nil)
    }
}
