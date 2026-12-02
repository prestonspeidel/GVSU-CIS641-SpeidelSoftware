//
//  PhotoStorage.swift
//  MaintenanceTracker
//
//  Uploads vehicle photos to the private "vehicle-photos" bucket in Supabase Storage.
//  Each photo is saved at <user id>/<vehicle id>.jpg, which the storage policies require.
//

import Foundation
import Supabase
import UIKit

struct PhotoStorage {
    /// Photos are shrunk so the long side is at most this many pixels.
    static let maximumPixelSize: CGFloat = 1024

    private var bucket: StorageFileApi {
        SupabaseService.client.storage.from("vehicle-photos")
    }

    /// Uploads the photo, replacing any earlier photo for this vehicle, and returns its storage path.
    func upload(_ image: UIImage, for vehicle: Vehicle) async throws -> String {
        // Postgres writes user ids in lowercase, and the storage policy compares the folder name to it.
        let path = "\(vehicle.userID.uuidString.lowercased())/\(vehicle.id.uuidString.lowercased()).jpg"
        let data = Self.jpegData(for: image)
        try await bucket.upload(path, data: data, options: FileOptions(contentType: "image/jpeg", upsert: true))
        return path
    }

    func delete(path: String) async throws {
        _ = try await bucket.remove(paths: [path])
    }

    /// Deletes every photo in the user's folder, used when deleting the account.
    func deleteAll(forUserID userID: UUID) async throws {
        let folder = userID.uuidString.lowercased()
        let files = try await bucket.list(path: folder, options: SearchOptions(limit: 1000))
        let paths = files.map { "\(folder)/\($0.name)" }
        if !paths.isEmpty {
            _ = try await bucket.remove(paths: paths)
        }
    }

    /// A temporary link to a private photo. It stops working after an hour.
    func signedURL(for path: String) async throws -> URL {
        try await bucket.createSignedURL(path: path, expiresIn: 3600)
    }

    /// Shrinks the photo and saves it as a JPEG. Redrawing the image also drops its
    /// metadata, including the location where it was taken.
    static func jpegData(for image: UIImage) -> Data {
        let longestSide = max(image.size.width, image.size.height)
        let scale = min(1, maximumPixelSize / longestSide)
        let newSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let resized = UIGraphicsImageRenderer(size: newSize, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
        return resized.jpegData(compressionQuality: 0.75) ?? Data()
    }
}
