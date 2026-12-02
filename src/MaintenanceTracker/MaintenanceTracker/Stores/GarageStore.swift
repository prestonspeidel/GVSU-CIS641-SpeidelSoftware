//
//  GarageStore.swift
//  MaintenanceTracker
//
//  Holds the signed-in user's vehicles, service records and reminders in memory. Screens read from here and call its
//  methods to make changes; it's the only place that saves data.
//
//  Changes go to Supabase first. Only after Supabase accepts them is the local list updated,
//  so the screen never shows something that wasn't saved.
//
//  A copy is saved on the device (LocalCache) so the Garage shows up right away at launch
//  and can still be viewed offline. Changes can only be made while online.
//

import Foundation
import Observation
import UIKit

@Observable
final class GarageStore {
    enum LoadState: Equatable {
        case notLoaded
        case loading
        case loaded
        case failed(String)
    }

    /// The result of adding or editing a vehicle. The vehicle is saved even if its photo isn't.
    struct SaveResult {
        let vehicle: Vehicle
        let photoUploadFailed: Bool
    }

    /// A signed photo link and when to stop reusing it.
    private struct CachedPhotoURL {
        let url: URL
        let expires: Date
    }

    private(set) var vehicles: [Vehicle]
    private(set) var records: [MaintenanceRecord]
    private(set) var reminders: [MaintenanceReminder]
    private(set) var loadState: LoadState

    /// True when the last load couldn't reach Supabase and the screens show the saved copy.
    private(set) var isOffline = false

    private let cache: LocalCache?
    /// The data came from Supabase at least once, so it's safe to save over the cache.
    private var hasLoadedFromServer = false
    private var photoURLs: [String: CachedPhotoURL] = [:]
    private let vehicleRepository = VehicleRepository()
    private let recordRepository = RecordRepository()
    private let reminderRepository = ReminderRepository()
    private let photoStorage = PhotoStorage()
    private let notifications = NotificationScheduler()

    /// Pass the user's id to save a copy of their garage on the device. Previews and tests leave it out.
    init(
        userID: UUID? = nil,
        vehicles: [Vehicle] = [],
        records: [MaintenanceRecord] = [],
        reminders: [MaintenanceReminder] = [],
        loadState: LoadState = .notLoaded
    ) {
        self.vehicles = vehicles
        self.records = records
        self.reminders = reminders
        self.loadState = loadState
        cache = userID.map { LocalCache(userID: $0) }
    }

    // MARK: - Reading

    /// Vehicles and boats shown in the Garage (no trailers, nothing archived).
    var activeVehicles: [Vehicle] {
        vehicles.filter { !$0.isArchived && !$0.isTrailer }
    }

    var archivedVehicles: [Vehicle] {
        vehicles.filter { $0.isArchived && !$0.isTrailer }
    }

    func vehicle(withID id: UUID) -> Vehicle? {
        vehicles.first { $0.id == id }
    }

    func trailer(for boat: Vehicle) -> Vehicle? {
        vehicles.first { $0.parentVehicleID == boat.id }
    }

    func load() async {
        // At launch, show the copy saved on the device while the fresh data loads.
        if loadState == .notLoaded, let saved = cache?.load() {
            vehicles = saved.vehicles
            records = saved.records
            reminders = saved.reminders
            loadState = .loaded
        }

        // Only show the loading skeleton when there's nothing to show yet.
        let hasDataOnScreen = loadState == .loaded
        if !hasDataOnScreen {
            loadState = .loading
        }

        do {
            // Load everything at the same time to keep startup fast (NFR2).
            async let loadedVehicles = vehicleRepository.fetchAll()
            async let loadedRecords = recordRepository.fetchAll()
            async let loadedReminders = reminderRepository.fetchAll()
            vehicles = try await loadedVehicles
            records = try await loadedRecords
            reminders = try await loadedReminders
            loadState = .loaded
            isOffline = false
            hasLoadedFromServer = true
            saveToCache()
        } catch {
            let message = ErrorMessages.message(for: error)
            if hasDataOnScreen {
                // Keep showing what we have, with the offline banner.
                isOffline = true
            } else {
                loadState = .failed(message)
            }
        }
    }

    // MARK: - Saved copy and notifications

    /// Everything that's saved on the device. MainTabView watches this to know when data changed.
    var snapshot: LocalCache.Contents {
        LocalCache.Contents(vehicles: vehicles, records: records, reminders: reminders, savedAt: .distantPast)
    }

    /// Saves the current data on the device. Skipped while offline or before the first
    /// successful load, so the saved copy is never replaced with older data.
    func saveToCache() {
        guard let cache, hasLoadedFromServer, !isOffline else {
            return
        }
        var contents = snapshot
        contents.savedAt = .now
        try? cache.save(contents)
    }

    /// Reschedules this device's reminder notifications from the current data.
    func syncNotifications() async {
        await notifications.sync(vehicles: vehicles, records: records, reminders: reminders)
    }

    // MARK: - Service records

    /// A vehicle's own service history (not its trailer's).
    func records(for vehicle: Vehicle) -> [MaintenanceRecord] {
        records.filter { $0.vehicleID == vehicle.id }
    }

    /// What was spent on a vehicle this calendar year, including its trailer.
    func spentThisYear(on vehicle: Vehicle) -> Decimal {
        let thisYear = String(ServiceDate.string(from: .now).prefix(4))
        var relevant = records(for: vehicle)
        if let trailer = trailer(for: vehicle) {
            relevant += records(for: trailer)
        }
        return HistoryGrouping.total(of: relevant, inYear: thisYear)
    }

    /// The most recent service date for each vehicle, used by the Recently Serviced sort.
    var lastServiceDates: [UUID: Date] {
        var dates: [UUID: Date] = [:]
        for record in records {
            guard let date = ServiceDate.date(from: record.serviceDate) else {
                continue
            }
            if date > dates[record.vehicleID] ?? .distantPast {
                dates[record.vehicleID] = date
            }
        }
        return dates
    }

    func logService(_ fields: RecordFields) async throws -> MaintenanceRecord {
        let record = try await recordRepository.insert(fields)
        records.append(record)
        // The database raises the vehicle's reading when the service reading is higher.
        try await refreshVehicle(id: record.vehicleID)
        return record
    }

    func updateRecord(_ record: MaintenanceRecord, with fields: RecordFields) async throws {
        let updated = try await recordRepository.update(id: record.id, with: fields)
        if let index = records.firstIndex(where: { $0.id == record.id }) {
            records[index] = updated
        }
        try await refreshVehicle(id: record.vehicleID)
    }

    func deleteRecord(_ record: MaintenanceRecord) async throws {
        try await recordRepository.delete(id: record.id)
        records.removeAll { $0.id == record.id }
    }

    /// Undo for a service that was just logged: deletes it, and puts the vehicle's
    /// reading back if logging the service had raised it.
    func undoLogService(_ record: MaintenanceRecord, previousReading: Double?) async throws {
        try await deleteRecord(record)

        guard let previousReading,
              let vehicle = vehicle(withID: record.vehicleID),
              let recordReading = record.reading,
              vehicle.currentReading == recordReading,
              previousReading < recordReading
        else {
            return
        }
        try await updateReading(of: vehicle, to: previousReading)
    }

    // MARK: - Reminders

    func status(of reminder: MaintenanceReminder) -> ReminderStatus {
        let vehicle = vehicle(withID: reminder.vehicleID)
        return ReminderStatusCalculator.status(
            of: reminder,
            currentReading: vehicle?.currentReading,
            unit: vehicle?.usageUnit ?? .none
        )
    }

    func dueText(for reminder: MaintenanceReminder) -> String {
        let vehicle = vehicle(withID: reminder.vehicleID)
        return ReminderText.dueText(for: reminder, currentReading: vehicle?.currentReading, unit: vehicle?.usageUnit ?? .none)
    }

    /// A vehicle's open reminders, most urgent first.
    func openReminders(for vehicle: Vehicle) -> [MaintenanceReminder] {
        sortedByUrgency(reminders.filter { $0.vehicleID == vehicle.id && !$0.isCompleted })
    }

    /// Open reminders on every vehicle that isn't archived, most urgent first.
    var allOpenReminders: [MaintenanceReminder] {
        let activeIDs = Set(vehicles.filter { !$0.isArchived }.map(\.id))
        return sortedByUrgency(reminders.filter { !$0.isCompleted && activeIDs.contains($0.vehicleID) })
    }

    /// An open reminder on this vehicle with the same title, e.g. logging "Oil Change"
    /// while an "Oil Change" reminder is waiting.
    func openReminder(titled title: String, for vehicle: Vehicle) -> MaintenanceReminder? {
        let wanted = title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !wanted.isEmpty else {
            return nil
        }
        return openReminders(for: vehicle).first { $0.title.lowercased() == wanted }
    }

    /// The pill on a Garage card. A boat's summary includes its trailer's reminders.
    func statusSummary(for vehicle: Vehicle) -> VehicleStatusSummary? {
        var open = openReminders(for: vehicle)
        if let trailer = trailer(for: vehicle) {
            open = sortedByUrgency(open + openReminders(for: trailer))
        }
        let items = open.map { VehicleStatusSummary.Item(title: $0.title, status: status(of: $0), dueText: dueText(for: $0)) }
        return VehicleStatusSummary.summary(for: items)
    }

    /// How urgent each vehicle's most urgent reminder is, for the Needs Attention sort.
    var urgencyByVehicle: [UUID: Int] {
        var urgency: [UUID: Int] = [:]
        for vehicle in vehicles where !vehicle.isTrailer {
            urgency[vehicle.id] = statusSummary(for: vehicle)?.status.rawValue ?? 0
        }
        return urgency
    }

    /// Number of reminders that are overdue or due soon, shown as the Upcoming tab badge.
    var attentionCount: Int {
        allOpenReminders.filter { status(of: $0) >= .dueSoon }.count
    }

    func addReminder(_ fields: ReminderFields) async throws {
        let reminder = try await reminderRepository.insert(fields)
        reminders.append(reminder)
    }

    func updateReminder(_ reminder: MaintenanceReminder, with fields: ReminderFields) async throws {
        let updated = try await reminderRepository.update(id: reminder.id, with: fields)
        replaceReminder(updated)
    }

    func deleteReminder(_ reminder: MaintenanceReminder) async throws {
        try await reminderRepository.delete(id: reminder.id)
        reminders.removeAll { $0.id == reminder.id }
    }

    /// Marks the reminder complete and creates its service record in one step
    /// (the Mark Maintenance Complete use case). Returns the new record.
    func completeReminder(_ reminder: MaintenanceReminder, with fields: RecordFields) async throws -> MaintenanceRecord {
        let recordID = try await reminderRepository.complete(reminderID: reminder.id, with: fields)

        async let record = recordRepository.fetch(id: recordID)
        async let completedReminder = reminderRepository.fetch(id: reminder.id)
        records.append(try await record)
        replaceReminder(try await completedReminder)

        try await refreshVehicle(id: reminder.vehicleID)
        return try await record
    }

    /// Creates the next reminder after a repeating one is completed.
    func scheduleNext(after reminder: MaintenanceReminder, plan: NextReminderPlanner.Plan) async throws {
        let newID = try await reminderRepository.scheduleNext(afterReminderID: reminder.id, dueDate: plan.dueDate, dueReading: plan.dueReading)
        reminders.append(try await reminderRepository.fetch(id: newID))
    }

    private func sortedByUrgency(_ list: [MaintenanceReminder]) -> [MaintenanceReminder] {
        list.sorted { first, second in
            let firstStatus = status(of: first)
            let secondStatus = status(of: second)
            if firstStatus != secondStatus {
                return firstStatus > secondStatus
            }
            // Same status: the one due sooner by date goes first, then alphabetical.
            let firstDate = first.dueDate ?? "9999"
            let secondDate = second.dueDate ?? "9999"
            if firstDate != secondDate {
                return firstDate < secondDate
            }
            return first.title < second.title
        }
    }

    private func replaceReminder(_ reminder: MaintenanceReminder) {
        if let index = reminders.firstIndex(where: { $0.id == reminder.id }) {
            reminders[index] = reminder
        }
    }

    /// Re-reads a vehicle after a service, because the database may have raised its reading.
    private func refreshVehicle(id: UUID) async throws {
        let previousReading = vehicle(withID: id)?.currentReading
        let fresh = try await vehicleRepository.fetch(id: id)
        replaceInList(fresh)
        await notifyAboutNewReading(of: fresh, previousReading: previousReading)
    }

    /// "Oil Change due in 286 mi" when a new reading makes a reminder Due Soon or Overdue.
    private func notifyAboutNewReading(of vehicle: Vehicle, previousReading: Double?) async {
        let alerts = NotificationPlanner.readingAlerts(for: vehicle, previousReading: previousReading, reminders: reminders)
        await notifications.show(alerts)
    }

    // MARK: - Adding and editing

    func addVehicle(_ fields: VehicleFields, photo: UIImage?, addTrailer: Bool) async throws -> SaveResult {
        var vehicle = try await vehicleRepository.insert(fields)
        vehicles.append(vehicle)

        if addTrailer && vehicle.type == .boat {
            let trailer = try await vehicleRepository.insert(.trailer(for: vehicle))
            vehicles.append(trailer)
        }

        var photoUploadFailed = false
        if let photo {
            do {
                vehicle = try await savePhoto(photo, for: vehicle)
            } catch {
                photoUploadFailed = true
            }
        }

        return SaveResult(vehicle: vehicle, photoUploadFailed: photoUploadFailed)
    }

    func updateVehicle(_ vehicle: Vehicle, with fields: VehicleFields, photo: PhotoChange) async throws -> SaveResult {
        var updated = try await vehicleRepository.update(id: vehicle.id, with: fields)
        replaceInList(updated)

        var photoUploadFailed = false
        do {
            switch photo {
            case .keep:
                break
            case .replace(let image):
                updated = try await savePhoto(image, for: updated)
            case .remove:
                updated = try await removePhoto(from: updated)
            }
        } catch {
            photoUploadFailed = true
        }

        return SaveResult(vehicle: updated, photoUploadFailed: photoUploadFailed)
    }

    func updateReading(of vehicle: Vehicle, to reading: Double) async throws {
        let previousReading = self.vehicle(withID: vehicle.id)?.currentReading
        let updated = try await vehicleRepository.setReading(reading, forVehicleID: vehicle.id)
        replaceInList(updated)
        await notifyAboutNewReading(of: updated, previousReading: previousReading)
    }

    /// Adds a trailer to a boat, named after the boat. The user can rename it with Edit.
    func addTrailer(to boat: Vehicle) async throws -> Vehicle {
        let trailer = try await vehicleRepository.insert(.trailer(for: boat))
        vehicles.append(trailer)
        return trailer
    }

    func deleteCounts(for vehicle: Vehicle) async throws -> DeleteCounts {
        try await vehicleRepository.deleteCounts(forVehicleID: vehicle.id)
    }

    /// Permanently deletes a vehicle with its trailer, records, reminders and photos.
    func deleteVehicle(_ vehicle: Vehicle) async throws {
        var deleted = [vehicle]
        if let trailer = trailer(for: vehicle) {
            deleted.append(trailer)
        }

        // Photos aren't removed by the database, so delete them first.
        // A photo that fails to delete shouldn't stop the vehicle from being deleted.
        for photoPath in deleted.compactMap(\.photoPath) {
            try? await photoStorage.delete(path: photoPath)
        }

        try await vehicleRepository.delete(id: vehicle.id)
        let deletedIDs = Set(deleted.map(\.id))
        vehicles.removeAll { deletedIDs.contains($0.id) }
        records.removeAll { deletedIDs.contains($0.vehicleID) }
        reminders.removeAll { deletedIDs.contains($0.vehicleID) }
    }

    /// Archives or restores a vehicle. A boat's trailer goes with it.
    func setArchived(_ archived: Bool, for vehicle: Vehicle) async throws {
        var ids = [vehicle.id]
        if let trailer = trailer(for: vehicle) {
            ids.append(trailer.id)
        }

        let changed = try await vehicleRepository.setArchived(archived, vehicleIDs: ids)
        changed.forEach(replaceInList)
    }

    // MARK: - Photos

    /// A link for showing the vehicle's photo, reused for 50 minutes before asking for a new one.
    func photoURL(for vehicle: Vehicle) async -> URL? {
        guard let path = vehicle.photoPath else {
            return nil
        }
        if let cached = photoURLs[path], cached.expires > .now {
            return cached.url
        }
        guard let url = try? await photoStorage.signedURL(for: path) else {
            return nil
        }
        photoURLs[path] = CachedPhotoURL(url: url, expires: .now.addingTimeInterval(50 * 60))
        return url
    }

    private func savePhoto(_ image: UIImage, for vehicle: Vehicle) async throws -> Vehicle {
        let path = try await photoStorage.upload(image, for: vehicle)
        photoURLs[path] = nil  // the old link would still show the previous photo
        let updated = try await vehicleRepository.setPhotoPath(path, forVehicleID: vehicle.id)
        replaceInList(updated)
        return updated
    }

    private func removePhoto(from vehicle: Vehicle) async throws -> Vehicle {
        guard let path = vehicle.photoPath else {
            return vehicle
        }
        try await photoStorage.delete(path: path)
        photoURLs[path] = nil
        let updated = try await vehicleRepository.setPhotoPath(nil, forVehicleID: vehicle.id)
        replaceInList(updated)
        return updated
    }

    private func replaceInList(_ vehicle: Vehicle) {
        if let index = vehicles.firstIndex(where: { $0.id == vehicle.id }) {
            vehicles[index] = vehicle
        }
    }
}

extension GarageStore {
    /// A store filled with the mockup vehicles, for previews.
    static var preview: GarageStore {
        let dailyDriver = Vehicle.sample()
        let boat = Vehicle.sample(name: "Pontoon", type: .boat, unit: .hours, reading: 420, year: 2020, make: "Bennington", model: "Pontoon", colorHex: "#0A5C73")
        return GarageStore(
            vehicles: [
                .sample(name: "Truck", type: .truck, reading: 41020, year: 2021, make: "Ford", model: "F-150", colorHex: "#2F5DA8"),
                dailyDriver,
                boat,
                .sample(name: "Pontoon Trailer", type: .trailer, unit: .none, reading: nil, year: 2020, make: "Bunk Trailer", model: nil, parentVehicleID: boat.id),
                .sample(name: "Bike", type: .motorcycle, reading: 6300, year: 2019, make: "Honda", model: "Rebel", colorHex: "#C4561A"),
                .sample(name: "Old Camry", type: .car, reading: 190_000, year: 2008, make: "Toyota", model: "Camry", archived: true),
            ],
            records: [
                .sample(vehicleID: dailyDriver.id),
                .sample(vehicleID: dailyDriver.id, title: "Front Brakes", serviceDate: "2026-03-03", reading: 79_980, cost: 575, notes: "Pads and rotors, done at the dealer. Squeal gone."),
                .sample(vehicleID: dailyDriver.id, serviceDate: "2025-12-14", reading: 79_600, cost: 62, notes: nil),
                .sample(vehicleID: boat.id, title: "Engine Oil Change", serviceDate: "2026-05-20", reading: 390, cost: 120, notes: nil),
            ],
            reminders: [
                .sample(vehicleID: dailyDriver.id, dueReading: 85_500),
                .sample(vehicleID: dailyDriver.id, title: "Tire Rotation", dueDate: "2027-01-15", dueReading: 87_000, repeatMonths: nil, repeatReading: 5_000),
                .sample(vehicleID: boat.id, title: "Winterization", dueDate: ServiceDate.string(from: .now.addingTimeInterval(9 * 86_400)), dueReading: nil, repeatMonths: 12, repeatReading: nil),
            ],
            loadState: .loaded
        )
    }
}
