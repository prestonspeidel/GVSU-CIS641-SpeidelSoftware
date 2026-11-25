//
//  ArchivedListView.swift
//  MaintenanceTracker
//
//  Vehicles the user archived (sold, stored...). Their history is kept,
//  and swiping lets the user restore them to the Garage.
//

import SwiftUI

struct ArchivedListView: View {
    @Environment(GarageStore.self) private var garage
    @State private var errorMessage: String?

    var body: some View {
        List {
            Section {
                ForEach(garage.archivedVehicles) { vehicle in
                    NavigationLink(value: vehicle.id) {
                        VehicleCard(vehicle: vehicle)
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                    .swipeActions {
                        Button("Restore", systemImage: "arrow.uturn.backward") {
                            Task { await restore(vehicle) }
                        }
                        .tint(Theme.green)
                    }
                }
            } footer: {
                Text("Archived vehicles keep their service history. Swipe left to restore one.")
                    .foregroundStyle(Theme.secondaryText)
            }

            if let errorMessage {
                ErrorMessage(text: errorMessage)
                    .listRowBackground(Color.clear)
            }
        }
        .listStyle(.plain)
        .background(Theme.background)
        .navigationTitle("Archived")
        .overlay {
            if garage.archivedVehicles.isEmpty {
                ContentUnavailableView("No Archived Vehicles", systemImage: "archivebox")
            }
        }
    }

    private func restore(_ vehicle: Vehicle) async {
        do {
            try await garage.setArchived(false, for: vehicle)
            errorMessage = nil
        } catch {
            errorMessage = ErrorMessages.message(for: error)
        }
    }
}

#Preview {
    NavigationStack {
        ArchivedListView()
    }
    .environment(GarageStore.preview)
}
