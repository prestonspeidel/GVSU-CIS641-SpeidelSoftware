//
//  ShareSheet.swift
//  MaintenanceTracker
//
//  The iOS share sheet for exported files (Save to Files, AirDrop, Mail...).
//
//  Usage: .sheet(item: $sharedFiles) { ShareSheet(files: $0) }
//

import SwiftUI
import UIKit

/// Files waiting to be shared. Each export is new, so the sheet opens every time.
struct SharedFiles: Identifiable {
    let id = UUID()
    let urls: [URL]
}

struct ShareSheet: UIViewControllerRepresentable {
    let files: SharedFiles

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: files.urls, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
