//
//  RecordLogicTests.swift
//  MaintenanceTrackerTests
//
//  Service records: dates, money, the Log Service form, recent titles, and history grouping.
//

import Foundation
import Testing
@testable import MaintenanceTracker

@MainActor
struct RecordLogicTests {
    let us = Locale(identifier: "en_US")
    let car = Vehicle.sample(reading: 85_214)

    // MARK: - ServiceDate

    @Test func serviceDateRoundTrip() {
        let calendar = Calendar(identifier: .gregorian)
        let date = ServiceDate.date(from: "2026-06-12", calendar: calendar)!
        #expect(ServiceDate.string(from: date, calendar: calendar) == "2026-06-12")
    }

    @Test func serviceDateRejectsBadText() {
        #expect(ServiceDate.date(from: "June 12") == nil)
    }

    // MARK: - Money

    @Test func parsesMoneyExactly() {
        #expect(NumberInput.parseMoney("65", locale: us) == Decimal(65))
        #expect(NumberInput.parseMoney("$1,250.10", locale: us) == Decimal(string: "1250.10"))
        #expect(NumberInput.parseMoney("19.999", locale: us) == Decimal(string: "20.00"))
        #expect(NumberInput.parseMoney("abc", locale: us) == nil)
    }

    @Test func formatsMoney() {
        #expect(MoneyFormatter.text(for: 65, locale: us) == "$65.00")
        #expect(MoneyFormatter.shortText(for: 640, locale: us) == "$640")
        #expect(MoneyFormatter.shortText(for: Decimal(string: "62.50")!, locale: us) == "$62.50")
    }

    // MARK: - RecordDraft

    @Test func newServiceStartsWithTheCurrentReading() {
        let draft = RecordDraft(vehicle: car)
        #expect(draft.readingText == "85,214")
        #expect(draft.tracksReading)
        #expect(!draft.isValid)  // title is still empty
    }

    @Test func onlyTheTitleIsRequired() {
        var draft = RecordDraft(vehicle: car)
        draft.title = "Oil Change"
        draft.readingText = ""
        #expect(draft.isValid)
    }

    @Test func costAndReadingMustBeNumbers() {
        var draft = RecordDraft(vehicle: car)
        draft.title = "Oil Change"
        draft.costText = "sixty"
        #expect(draft.costError != nil)
        draft.costText = "65"
        draft.readingText = "lots"
        #expect(draft.readingError != nil)
    }

    @Test func fieldsAreCleanedUp() {
        var draft = RecordDraft(vehicle: car)
        draft.title = "  Oil Change "
        draft.costText = "65.00"
        draft.notes = "   "
        let fields = draft.fields(vehicleID: car.id)
        #expect(fields.title == "Oil Change")
        #expect(fields.cost == 65)
        #expect(fields.reading == 85_214)
        #expect(fields.notes == nil)
    }

    @Test func trailerServicesHaveNoReading() {
        let trailer = Vehicle.sample(type: .trailer, unit: .none, reading: nil)
        var draft = RecordDraft(vehicle: trailer)
        draft.title = "Bearing Grease"
        #expect(!draft.tracksReading)
        #expect(draft.fields(vehicleID: trailer.id).reading == nil)
    }

    // MARK: - RecentTitles

    @Test func recentTitlesPutMostUsedFirstAndMergeSpellings() {
        let records: [MaintenanceRecord] = [
            .sample(title: "Oil Change", serviceDate: "2026-06-12"),
            .sample(title: "oil change", serviceDate: "2025-12-14"),
            .sample(title: "Tire Rotation", serviceDate: "2026-07-01"),
            .sample(title: "Oil Change", serviceDate: "2025-06-01"),
        ]
        #expect(RecentTitles.titles(from: records) == ["Oil Change", "Tire Rotation"])
    }

    @Test func recentTitlesAreLimited() {
        let records = (1...12).map { MaintenanceRecord.sample(title: "Job \($0)") }
        #expect(RecentTitles.titles(from: records).count == RecentTitles.maximumCount)
    }

    // MARK: - HistoryGrouping

    let history: [MaintenanceRecord] = [
        .sample(title: "Oil Change", serviceDate: "2026-06-12", cost: 65),
        .sample(title: "Front Brakes", serviceDate: "2026-03-03", cost: 575, notes: "Pads and rotors"),
        .sample(title: "Oil Change", serviceDate: "2025-12-14", cost: 62, notes: nil),
        .sample(title: "Wiper Blades", serviceDate: "2025-10-01", cost: nil, notes: nil),
    ]

    @Test func groupsByYearNewestFirstWithTotals() {
        let years = HistoryGrouping.years(from: history)
        #expect(years.map(\.year) == ["2026", "2025"])
        #expect(years[0].total == 640)
        #expect(years[1].total == 62)
        #expect(years[0].records.map(\.title) == ["Oil Change", "Front Brakes"])
    }

    @Test func searchMatchesTitlesAndNotes() {
        #expect(HistoryGrouping.years(from: history, searchText: "rotors").first?.records.map(\.title) == ["Front Brakes"])
        #expect(HistoryGrouping.years(from: history, searchText: "oil").flatMap(\.records).count == 2)
        #expect(HistoryGrouping.years(from: history, searchText: "zzz").isEmpty)
    }

    @Test func totalForOneYear() {
        #expect(HistoryGrouping.total(of: history, inYear: "2026") == 640)
        #expect(HistoryGrouping.total(of: history, inYear: "2024") == 0)
    }

    // MARK: - Reading typo check

    @Test func findsAnEarlierServiceWithAHigherReading() {
        let records: [MaintenanceRecord] = [
            .sample(serviceDate: "2026-06-12", reading: 82_500),
            .sample(serviceDate: "2026-03-03", reading: 79_980),
        ]
        let conflict = ReadingCheck.earlierRecordWithHigherReading(than: 80_000, on: "2026-07-01", in: records)
        #expect(conflict?.serviceDate == "2026-06-12")
        #expect(ReadingCheck.earlierRecordWithHigherReading(than: 83_000, on: "2026-07-01", in: records) == nil)
    }

    // MARK: - Coding

    @Test func decodesARecordRow() throws {
        let json = """
        {"id": "a1000000-0000-0000-0000-000000000001", "vehicle_id": "a0000000-0000-0000-0000-000000000001",
         "title": "Oil Change", "service_date": "2026-06-12", "reading": 82500.0, "cost": 65.10, "notes": null,
         "created_at": "2026-06-12T18:00:00Z", "updated_at": "2026-06-12T18:00:00Z"}
        """
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let record = try decoder.decode(MaintenanceRecord.self, from: Data(json.utf8))
        #expect(record.serviceDate == "2026-06-12")
        #expect(record.year == "2026")
        #expect(record.reading == 82_500)
        #expect(record.cost == Decimal(string: "65.1"))
    }

    @Test func sendsNullForClearedRecordFields() throws {
        let fields = RecordFields(vehicleID: car.id, title: "Oil Change", serviceDate: "2026-06-12", reading: nil, cost: nil, notes: nil)
        let object = try JSONSerialization.jsonObject(with: JSONEncoder().encode(fields)) as? [String: Any]
        #expect(object?["service_date"] as? String == "2026-06-12")
        #expect(object?["cost"] is NSNull)
        #expect(object?["reading"] is NSNull)
    }
}
