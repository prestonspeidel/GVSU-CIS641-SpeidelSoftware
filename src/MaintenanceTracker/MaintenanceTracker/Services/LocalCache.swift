//
//  LocalCache.swift
//  MaintenanceTracker
//
//  Saves the user's garage on this device, so it shows up right away at launch
//  and can still be viewed without a connection. There's one file per user.
//

import Foundation

struct LocalCache {
    struct Contents: Codable, Equatable {
        var vehicles: [Vehicle]
        var records: [MaintenanceRecord]
        var reminders: [MaintenanceReminder]
        var savedAt: Date
    }

    let fileURL: URL

    init(userID: UUID, folder: URL = URL.applicationSupportDirectory) {
        fileURL = folder.appending(path: "cache-\(userID.uuidString.lowercased()).json")
    }

    /// The saved garage, or nil if there isn't one (or it can't be read).
    func load() -> Contents? {
        guard let data = try? Data(contentsOf: fileURL) else {
            return nil
        }
        return try? JSONDecoder().decode(Contents.self, from: data)
    }

    func save(_ contents: Contents) throws {
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(contents)
        // Readable once the phone has been unlocked after starting up, but encrypted before that.
        try data.write(to: fileURL, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }

    func delete() {
        try? FileManager.default.removeItem(at: fileURL)
    }
}
