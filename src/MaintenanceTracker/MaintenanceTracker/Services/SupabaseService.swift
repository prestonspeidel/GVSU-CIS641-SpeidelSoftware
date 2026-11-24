//
//  SupabaseService.swift
//  MaintenanceTracker
//
//  The one Supabase client the whole app shares.
//

import Foundation
import Supabase

enum SupabaseService {
    static let client = SupabaseClient(
        supabaseURL: AppConfig.supabaseURL,
        supabaseKey: AppConfig.supabaseAnonKey,
        options: SupabaseClientOptions(
            // Use the session saved on this device right away at launch,
            // so a signed-in user goes straight to their Garage.
            auth: .init(emitLocalSessionAsInitialSession: true)
        )
    )
}
