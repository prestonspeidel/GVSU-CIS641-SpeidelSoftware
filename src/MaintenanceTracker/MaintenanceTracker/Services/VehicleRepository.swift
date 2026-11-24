//
//  VehicleRepository.swift
//  MaintenanceTracker
//
//  Reads and writes the vehicles table. Row level security in Supabase makes sure
//  these queries only ever see the signed-in user's vehicles.
//

import Foundation
import Supabase

struct VehicleRepository {
    private var table: PostgrestQueryBuilder {
        SupabaseService.client.from("vehicles")
    }

    func fetchAll() async throws -> [Vehicle] {
        try await table
            .select()
            .order("created_at")
            .execute()
            .value
    }

    func fetch(id: UUID) async throws -> Vehicle {
        try await table
            .select()
            .eq("id", value: id)
            .single()
            .execute()
            .value
    }

    func insert(_ fields: VehicleFields) async throws -> Vehicle {
        try await table
            .insert(fields)
            .select()
            .single()
            .execute()
            .value
    }

    func update(id: UUID, with fields: VehicleFields) async throws -> Vehicle {
        try await table
            .update(fields)
            .eq("id", value: id)
            .select()
            .single()
            .execute()
            .value
    }

    func setPhotoPath(_ path: String?, forVehicleID id: UUID) async throws -> Vehicle {
        let change: [String: String?] = ["photo_path": path]
        return try await table
            .update(change)
            .eq("id", value: id)
            .select()
            .single()
            .execute()
            .value
    }

    func setReading(_ reading: Double, forVehicleID id: UUID) async throws -> Vehicle {
        let change: [String: Double] = ["current_reading": reading]
        return try await table
            .update(change)
            .eq("id", value: id)
            .select()
            .single()
            .execute()
            .value
    }

    /// Deletes the vehicle. The database also removes its trailer, records and reminders.
    func delete(id: UUID) async throws {
        try await table
            .delete()
            .eq("id", value: id)
            .execute()
    }

    /// How many records and reminders deleting this vehicle would remove.
    func deleteCounts(forVehicleID id: UUID) async throws -> DeleteCounts {
        let rows: [DeleteCounts] = try await SupabaseService.client
            .rpc("vehicle_delete_counts", params: ["p_vehicle_id": id])
            .execute()
            .value
        return rows.first ?? DeleteCounts(recordCount: 0, reminderCount: 0, hasTrailer: false)
    }

    /// Archives (or restores) the given vehicles, e.g. a boat together with its trailer.
    func setArchived(_ archived: Bool, vehicleIDs: [UUID]) async throws -> [Vehicle] {
        let change: [String: Date?] = ["archived_at": archived ? Date.now : nil]
        return try await table
            .update(change)
            .in("id", values: vehicleIDs)
            .select()
            .execute()
            .value
    }
}
