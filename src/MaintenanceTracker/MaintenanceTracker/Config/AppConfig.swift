//
//  AppConfig.swift
//  MaintenanceTracker
//
//  Reads the Supabase settings that Config.xcconfig puts into Info.plist.
//

import Foundation

enum AppConfig {
    static var supabaseURL: URL {
        let host = requiredValue(for: "SUPABASE_HOST")
        guard let url = url(fromHost: host) else {
            fatalError("SUPABASE_HOST should look like your-project-ref.supabase.co, but it was \"\(host)\".")
        }
        return url
    }

    static var supabaseAnonKey: String {
        requiredValue(for: "SUPABASE_ANON_KEY")
    }

    /// Builds the full URL from a host. The host is stored without "https://"
    /// because "//" starts a comment in .xcconfig files.
    static func url(fromHost host: String) -> URL? {
        let trimmedHost = host.trimmingCharacters(in: .whitespaces)
        guard !trimmedHost.isEmpty, !trimmedHost.contains("/") else {
            return nil
        }
        return URL(string: "https://\(trimmedHost)")
    }

    private static func requiredValue(for key: String) -> String {
        // When Secrets.xcconfig is missing, the build setting is empty and so is this value.
        let value = Bundle.main.object(forInfoDictionaryKey: key) as? String ?? ""
        guard !value.isEmpty else {
            fatalError("Missing \(key). Copy Config/Secrets.example.xcconfig to Config/Secrets.xcconfig and fill it in.")
        }
        return value
    }
}
