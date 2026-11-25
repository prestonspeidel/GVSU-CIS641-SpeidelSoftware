//
//  ReminderRepository.swift
//  MaintenanceTracker
//
//  Reads and writes the maintenance_reminders table, and calls the database functions
//  that complete a reminder and schedule the next one.
//

import Foundation
import Supabase

struct ReminderRepository {
    private var table: PostgrestQueryBuilder {
        SupabaseService.client.from("maintenance_reminders")
    }

    func fetchAll() async throws -> [MaintenanceReminder] {
        try await table
            .select()
            .order("due_date")
            .execute()
            .value
    }

    func fetch(id: UUID) async throws -> MaintenanceReminder {
        try await table
            .select()
            .eq("id", value: id)
            .single()
            .execute()
            .value
    }

    func insert(_ fields: ReminderFields) async throws -> MaintenanceReminder {
        try await table
            .insert(fields)
            .select()
            .single()
            .execute()
            .value
    }

    func update(id: UUID, with fields: ReminderFields) async throws -> MaintenanceReminder {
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

    /// Creates the service record and marks the reminder complete in one step.
    /// Returns the new record's id.
    func complete(reminderID: UUID, with record: RecordFields) async throws -> UUID {
        // Property names match the SQL function's parameter names.
        struct Parameters: Encodable {
            let p_reminder_id: UUID
            let p_title: String
            let p_service_date: String
            let p_reading: Double?
            let p_cost: Decimal?
            let p_notes: String?
        }
        let parameters = Parameters(
            p_reminder_id: reminderID,
            p_title: record.title,
            p_service_date: record.serviceDate,
            p_reading: record.reading,
            p_cost: record.cost,
            p_notes: record.notes
        )
        return try await SupabaseService.client
            .rpc("complete_reminder", params: parameters)
            .execute()
            .value
    }

    /// Creates the next reminder after a repeating one is completed. Returns its id.
    func scheduleNext(afterReminderID id: UUID, dueDate: String?, dueReading: Double?) async throws -> UUID {
        // Property names match the SQL function's parameter names.
        struct Parameters: Encodable {
            let p_completed_reminder_id: UUID
            let p_due_date: String?
            let p_due_reading: Double?
        }
        let parameters = Parameters(p_completed_reminder_id: id, p_due_date: dueDate, p_due_reading: dueReading)
        return try await SupabaseService.client
            .rpc("schedule_next_reminder", params: parameters)
            .execute()
            .value
    }
}
