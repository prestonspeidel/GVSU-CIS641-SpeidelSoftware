//
//  GarageStore.swift
//  MaintenanceTracker
//
//  Holds the signed-in user's vehicles in memory. Screens read from here and call its
//  methods to make changes; it's the only place that saves vehicle data.
//
//  Changes go to Supabase first. Only after Supabase accepts them is the local list updated,
//  so the screen never shows something that wasn't saved.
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
    private(set) var loadState: LoadState

    private var photoURLs: [String: CachedPhotoURL] = [:]
    private let vehicleRepository = VehicleRepository()
    private let photoStorage = PhotoStorage()

    init(vehicles: [Vehicle] = [], loadState: LoadState = .notLoaded) {
        self.vehicles = vehicles
        self.loadState = loadState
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
        // Only show the loading skeleton the first time; later reloads keep the list on screen.
        if vehicles.isEmpty {
            loadState = .loading
        }

        do {
            vehicles = try await vehicleRepository.fetchAll()
            loadState = .loaded
        } catch {
            loadState = .failed(ErrorMessages.message(for: error))
        }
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
        let updated = try await vehicleRepository.setReading(reading, forVehicleID: vehicle.id)
        replaceInList(updated)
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
        let boat = Vehicle.sample(name: "Pontoon", type: .boat, unit: .hours, reading: 420, year: 2020, make: "Bennington", model: "Pontoon", colorHex: "#0A5C73")
        return GarageStore(
            vehicles: [
                .sample(name: "Truck", type: .truck, reading: 41020, year: 2021, make: "Ford", model: "F-150", colorHex: "#2F5DA8"),
                .sample(),
                boat,
                .sample(name: "Pontoon Trailer", type: .trailer, unit: .none, reading: nil, year: 2020, make: "Bunk Trailer", model: nil, parentVehicleID: boat.id),
                .sample(name: "Bike", type: .motorcycle, reading: 6300, year: 2019, make: "Honda", model: "Rebel", colorHex: "#C4561A"),
                .sample(name: "Old Camry", type: .car, reading: 190_000, year: 2008, make: "Toyota", model: "Camry", archived: true),
            ],
            loadState: .loaded
        )
    }
}
