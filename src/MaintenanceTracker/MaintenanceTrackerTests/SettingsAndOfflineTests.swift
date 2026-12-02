//
//  SettingsAndOfflineTests.swift
//  MaintenanceTrackerTests
//
//  Notification planning, the offline copy saved on the device, and CSV export.
//

import Foundation
import Testing
@testable import MaintenanceTracker

@MainActor
struct SettingsAndOfflineTests {
    let calendar = Calendar(identifier: .gregorian)

    /// Dec 1, 2026 at noon.
    var now: Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: 1, hour: 12))!
    }

    func day(_ year: Int, _ month: Int, _ day: Int, hour: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    // MARK: - Date alerts

    @Test func dateRemindersGetAlertsBeforeAndOnTheDueDay() {
        let car = Vehicle.sample()
        let reminder = MaintenanceReminder.sample(vehicleID: car.id, dueDate: "2026-12-20", dueReading: nil)

        let planned = NotificationPlanner.plan(vehicles: [car], records: [], reminders: [reminder], daysBefore: 7, now: now, calendar: calendar)

        #expect(planned.map(\.id) == ["reminder-\(reminder.id.uuidString)-before", "reminder-\(reminder.id.uuidString)-due"])
        #expect(planned[0].fireDate == day(2026, 12, 13, hour: 9))
        #expect(planned[0].title == "Oil Change due in 7 days")
        #expect(planned[0].body == "Daily Driver")
        #expect(planned[1].fireDate == day(2026, 12, 20, hour: 9))
        #expect(planned[1].title == "Oil Change is due today")
    }

    @Test func alertsThatAlreadyPassedAreSkipped() {
        let car = Vehicle.sample()
        // 7 days before Dec 5 was Nov 28, already past; the due-day alert is still ahead.
        let reminder = MaintenanceReminder.sample(vehicleID: car.id, dueDate: "2026-12-05", dueReading: nil)

        let planned = NotificationPlanner.plan(vehicles: [car], records: [], reminders: [reminder], daysBefore: 7, now: now, calendar: calendar)

        #expect(planned.map(\.id) == ["reminder-\(reminder.id.uuidString)-due"])
    }

    @Test func completedArchivedAndReadingOnlyRemindersGetNoDateAlerts() {
        let car = Vehicle.sample()
        let archived = Vehicle.sample(name: "Old Truck", archived: true)
        let completed = MaintenanceReminder.sample(vehicleID: car.id, dueDate: "2026-12-20", completed: true)
        let onArchived = MaintenanceReminder.sample(vehicleID: archived.id, dueDate: "2026-12-20")
        let readingOnly = MaintenanceReminder.sample(vehicleID: car.id, dueDate: nil, dueReading: 90_000)

        let planned = NotificationPlanner.plan(
            vehicles: [car, archived], records: [], reminders: [completed, onArchived, readingOnly],
            daysBefore: 7, now: now, calendar: calendar
        )

        #expect(!planned.contains { $0.id.hasPrefix("reminder-") })
    }

    @Test func onlyTheNearestSixtyAreScheduled() {
        let car = Vehicle.sample()
        // 40 reminders = 80 alerts; only the 60 soonest fit.
        let reminders = (1...40).map { offset in
            let due = calendar.date(byAdding: .day, value: 20 + offset, to: now)!
            return MaintenanceReminder.sample(vehicleID: car.id, dueDate: ServiceDate.string(from: due, calendar: calendar), dueReading: nil)
        }

        let planned = NotificationPlanner.plan(vehicles: [car], records: [], reminders: reminders, daysBefore: 7, now: now, calendar: calendar)

        #expect(planned.count == 60)
        let dates = planned.compactMap(\.fireDate)
        #expect(dates == dates.sorted())
    }

    // MARK: - Reading alerts

    @Test func newReadingWithin500MilesSendsAnAlert() {
        var car = Vehicle.sample(reading: 85_214)
        let reminder = MaintenanceReminder.sample(vehicleID: car.id, dueDate: nil, dueReading: 85_500)
        car.currentReading = 85_214

        let alerts = NotificationPlanner.readingAlerts(for: car, previousReading: 84_000, reminders: [reminder])

        #expect(alerts.count == 1)
        #expect(alerts[0].title == "Oil Change due in 286 mi")
        #expect(alerts[0].fireDate == nil)
    }

    @Test func noAlertWhenStatusDidNotGetWorse() {
        let car = Vehicle.sample(reading: 85_300)
        let reminder = MaintenanceReminder.sample(vehicleID: car.id, dueDate: nil, dueReading: 85_500)

        // Already Due Soon before the update, so no second alert.
        let alerts = NotificationPlanner.readingAlerts(for: car, previousReading: 85_214, reminders: [reminder])

        #expect(alerts.isEmpty)
    }

    @Test func passingTheDueReadingSaysOverdue() {
        let car = Vehicle.sample(reading: 85_700)
        let reminder = MaintenanceReminder.sample(vehicleID: car.id, dueDate: nil, dueReading: 85_500)

        let alerts = NotificationPlanner.readingAlerts(for: car, previousReading: 85_300, reminders: [reminder])

        #expect(alerts.first?.title == "Oil Change is overdue")
        #expect(alerts.first?.body == "Daily Driver · 200 mi over")
    }

    // MARK: - Reading nudge

    func staleCar(readingUpdated: Date) -> Vehicle {
        var car = Vehicle.sample()
        car.readingUpdatedAt = readingUpdated
        return car
    }

    @Test func staleReadingGetsOneNudgeThirtyDaysLater() {
        let car = staleCar(readingUpdated: day(2026, 11, 20))
        let reminder = MaintenanceReminder.sample(vehicleID: car.id, dueDate: nil, dueReading: 90_000)

        let nudge = NotificationPlanner.readingNudge(for: car, records: [], reminders: [reminder], now: now, calendar: calendar)

        #expect(nudge?.id == "nudge-\(car.id.uuidString)")
        #expect(nudge?.title == "How many miles on Daily Driver?")
        #expect(nudge?.fireDate == day(2026, 12, 20, hour: 9))
    }

    @Test func nudgeNeverRepeatsSoonerThanThirtyDays() {
        // 45 days old: the 30-day nudge already passed, so the next one is at 60 days.
        let car = staleCar(readingUpdated: day(2026, 10, 17))
        let reminder = MaintenanceReminder.sample(vehicleID: car.id, dueDate: nil, dueReading: 90_000)

        let nudge = NotificationPlanner.readingNudge(for: car, records: [], reminders: [reminder], now: now, calendar: calendar)

        #expect(nudge?.fireDate == day(2026, 12, 16, hour: 9))
    }

    @Test func noNudgeWithoutAReadingReminder() {
        let car = staleCar(readingUpdated: day(2026, 9, 1))
        let dateOnly = MaintenanceReminder.sample(vehicleID: car.id, dueDate: "2027-01-10", dueReading: nil)

        #expect(NotificationPlanner.readingNudge(for: car, records: [], reminders: [dateOnly], now: now, calendar: calendar) == nil)
    }

    @Test func boatPutAwayForTheSeasonIsNotNudged() {
        var boat = Vehicle.sample(name: "Pontoon", type: .boat, unit: .hours, reading: 420)
        boat.readingUpdatedAt = day(2026, 9, 15)
        let reminder = MaintenanceReminder.sample(vehicleID: boat.id, dueDate: nil, dueReading: 450)

        #expect(NotificationPlanner.readingNudge(for: boat, records: [], reminders: [reminder], now: now, calendar: calendar) == nil)
    }

    // MARK: - Saved copy

    @Test func savedGarageReadsBackTheSame() throws {
        let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)
        let cache = LocalCache(userID: UUID(), folder: folder)
        defer { try? FileManager.default.removeItem(at: folder) }

        let car = Vehicle.sample()
        let contents = LocalCache.Contents(
            vehicles: [car],
            records: [.sample(vehicleID: car.id, cost: Decimal(string: "65.49"))],
            reminders: [.sample(vehicleID: car.id)],
            savedAt: now
        )
        try cache.save(contents)

        #expect(cache.load() == contents)

        cache.delete()
        #expect(cache.load() == nil)
    }

    // MARK: - CSV export

    @Test func csvFieldsWithCommasQuotesAndLineBreaksAreQuoted() {
        #expect(DataExporter.field("Oil Change") == "Oil Change")
        #expect(DataExporter.field("Filter, oil") == "\"Filter, oil\"")
        #expect(DataExporter.field("The \"good\" oil") == "\"The \"\"good\"\" oil\"")
        #expect(DataExporter.field("Line one\nLine two") == "\"Line one\nLine two\"")
    }

    @Test func historyCSVHasAHeaderAndPlainNumbers() {
        let car = Vehicle.sample()
        let record = MaintenanceRecord.sample(vehicleID: car.id, reading: 82_500, cost: Decimal(string: "1234.5"), notes: "Synthetic, 5W-30")

        let csv = DataExporter.serviceHistoryCSV([record], vehicles: [car])

        #expect(csv == "Vehicle,Date,Service,Reading,Unit,Cost,Notes\r\nDaily Driver,2026-06-12,Oil Change,82500,Miles,1234.5,\"Synthetic, 5W-30\"\r\n")
    }

    @Test func vehiclesCSVNamesATrailersBoat() {
        let boat = Vehicle.sample(name: "Pontoon", type: .boat, unit: .hours, reading: 420)
        let trailer = Vehicle.sample(name: "Pontoon Trailer", type: .trailer, unit: .none, reading: nil, parentVehicleID: boat.id)

        let lines = DataExporter.vehiclesCSV([boat, trailer]).components(separatedBy: "\r\n")

        #expect(lines[2].hasPrefix("Pontoon Trailer,Trailer,"))
        #expect(lines[2].contains(",Pontoon,"))
    }
}
