//
//  VehicleDetailLogicTests.swift
//  MaintenanceTrackerTests
//
//  Reading typo checks, the "Last updated" line, and the delete confirmation text.
//

import Foundation
import Testing
@testable import MaintenanceTracker

@MainActor
struct VehicleDetailLogicTests {

    // MARK: - ReadingCheck

    @Test func lowerReadingIsFlagged() {
        #expect(ReadingCheck.isLower(84_900, than: 85_214))
        #expect(!ReadingCheck.isLower(85_300, than: 85_214))
        #expect(!ReadingCheck.isLower(100, than: nil))
    }

    @Test func bigJumpDependsOnTheUnit() {
        #expect(ReadingCheck.isBigJump(from: 85_000, to: 97_000, unit: .miles))
        #expect(!ReadingCheck.isBigJump(from: 85_000, to: 90_000, unit: .miles))
        #expect(ReadingCheck.isBigJump(from: 400, to: 1_000, unit: .hours))
        #expect(!ReadingCheck.isBigJump(from: 400, to: 450, unit: .hours))
    }

    @Test func noJumpWarningWithoutAnEarlierReading() {
        #expect(!ReadingCheck.isBigJump(from: nil, to: 500_000, unit: .miles))
    }

    // MARK: - LastUpdatedText

    private let calendar = Calendar(identifier: .gregorian)
    private let now = Date(timeIntervalSince1970: 1_795_000_000)

    private func daysAgo(_ days: Int) -> Date {
        calendar.date(byAdding: .day, value: -days, to: now)!
    }

    @Test func lastUpdatedTodayAndYesterday() {
        #expect(LastUpdatedText.text(for: now, now: now, calendar: calendar) == "Last updated today")
        #expect(LastUpdatedText.text(for: daysAgo(1), now: now, calendar: calendar) == "Last updated yesterday")
    }

    @Test func lastUpdatedDaysAgo() {
        #expect(LastUpdatedText.text(for: daysAgo(12), now: now, calendar: calendar) == "Last updated 12 days ago")
    }

    @Test func lastUpdatedLongAgoShowsTheDate() {
        let text = LastUpdatedText.text(for: daysAgo(90), now: now, calendar: calendar)
        #expect(text.hasPrefix("Last updated "))
        #expect(!text.contains("days ago"))
    }

    @Test func neverUpdated() {
        #expect(LastUpdatedText.text(for: nil) == "Not updated yet")
    }

    // MARK: - DeleteCounts

    @Test func deleteSummaryListsEverything() {
        let counts = DeleteCounts(recordCount: 14, reminderCount: 3, hasTrailer: true)
        #expect(counts.summary == "This permanently deletes 14 service records, 3 reminders, and its trailer.")
    }

    @Test func deleteSummaryUsesSingularWords() {
        let counts = DeleteCounts(recordCount: 1, reminderCount: 1, hasTrailer: false)
        #expect(counts.summary == "This permanently deletes 1 service record and 1 reminder.")
    }

    @Test func deleteSummaryForAnEmptyVehicle() {
        let counts = DeleteCounts(recordCount: 0, reminderCount: 0, hasTrailer: false)
        #expect(counts.summary == "This permanently deletes it.")
    }

    @Test func deleteCountsDecodeFromTheDatabaseFunction() throws {
        let json = #"[{"record_count": 14, "reminder_count": 3, "has_trailer": true}]"#
        let rows = try JSONDecoder().decode([DeleteCounts].self, from: Data(json.utf8))
        #expect(rows.first == DeleteCounts(recordCount: 14, reminderCount: 3, hasTrailer: true))
    }
}
