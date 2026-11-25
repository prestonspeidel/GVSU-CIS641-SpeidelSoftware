//
//  RecordRepository.swift
//  MaintenanceTracker
//
//  Reads and writes the maintenance_records table. Row level security makes sure
//  these queries only ever see the signed-in user's records.
//

import Foundation
import Supabase

struct RecordRepository {
    private var table: PostgrestQueryBuilder {
        SupabaseService.client.from("maintenance_records")
    }

    func fetchAll() async throws -> [MaintenanceRecord] {
        try await table
            .select()
            .order("service_date", ascending: false)
            .execute()
            .value
    }

    func fetch(id: UUID) async throws -> MaintenanceRecord {
        try await table
            .select()
            .eq("id", value: id)
            .single()
            .execute()
            .value
    }

    func insert(_ fields: RecordFields) async throws -> MaintenanceRecord {
        try await table
            .insert(fields)
            .select()
            .single()
            .execute()
            .value
    }

    func update(id: UUID, with fields: RecordFields) async throws -> MaintenanceRecord {
        try await table
            .update(fields)
            .eq("id", value: id)
            .select()
            .single()
            .execute()
            .value
    }

    func delete(id: UUID) async throws {
        try await table
            .delete()
            .eq("id", value: id)
            .execute()
    }
}
