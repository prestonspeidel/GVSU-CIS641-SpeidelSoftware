//
//  VehicleActionsMenu.swift
//  MaintenanceTracker
//
//  The ••• menu on the vehicle detail screen (mockup 5d).
//  Trailers get Edit, Export History and Remove Trailer; other vehicles get Edit,
//  Archive or Restore, Export History, and Delete.
//

import SwiftUI

struct VehicleActionsMenu: View {
    let vehicle: Vehicle
    let onEdit: () -> Void
    let onArchive: () -> Void
    let onRestore: () -> Void
    let onExportHistory: () -> Void
    let onDelete: () -> Void

    var body: some View {
        Menu {
            Button("Edit", systemImage: "pencil", action: onEdit)
            Button("Export History", systemImage: "square.and.arrow.up", action: onExportHistory)

            if vehicle.isTrailer {
                Button("Remove Trailer", systemImage: "trash", role: .destructive, action: onDelete)
            } else {
                if vehicle.isArchived {
                    Button("Restore to Garage", systemImage: "arrow.uturn.backward", action: onRestore)
                } else {
                    Button("Archive", systemImage: "archivebox", action: onArchive)
                }
                Button("Delete", systemImage: "trash", role: .destructive, action: onDelete)
            }
        } label: {
            Label("More actions", systemImage: "ellipsis")
        }
    }
}

#Preview {
    VehicleActionsMenu(vehicle: .sample(), onEdit: {}, onArchive: {}, onRestore: {}, onExportHistory: {}, onDelete: {})
}
