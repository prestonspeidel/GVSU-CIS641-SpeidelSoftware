//
//  VehicleDetailView.swift
//  MaintenanceTracker
//
//  One vehicle's details. For now this shows its info with Edit and Archive;
//  the Upcoming and History sections are added with maintenance records and reminders.
//

import SwiftUI

struct VehicleDetailView: View {
    let vehicleID: UUID

    @Environment(GarageStore.self) private var garage
    @Environment(\.dismiss) private var dismiss

    @State private var isEditing = false
    @State private var isConfirmingArchive = false
    @State private var toast: Toast?
    @State private var errorMessage: String?

    var body: some View {
        if let vehicle = garage.vehicle(withID: vehicleID) {
            details(for: vehicle)
        } else {
            ContentUnavailableView("Vehicle Not Found", systemImage: "car.side")
        }
    }

    private func details(for vehicle: Vehicle) -> some View {
        List {
            Section {
                header(for: vehicle)
            }
            .listRowBackground(Color.clear)

            Section("Info") {
                InfoRow(label: "Type", value: vehicle.type.displayName)
                if vehicle.usageUnit != .none {
                    InfoRow(label: vehicle.usageUnit.readingLabel, value: ReadingFormatter.text(for: vehicle.currentReading, unit: vehicle.usageUnit))
                }
                InfoRow(label: "Year", value: vehicle.year.map(String.init))
                InfoRow(label: "Make", value: vehicle.make)
                InfoRow(label: "Model", value: vehicle.model)
                InfoRow(label: vehicle.type == .boat ? "Hull ID" : "VIN", value: vehicle.identifier)
                if let trailer = garage.trailer(for: vehicle) {
                    InfoRow(label: "Trailer", value: trailer.name)
                }
            }

            if let notes = vehicle.notes {
                Section("Notes") {
                    Text(notes)
                }
            }

            if let errorMessage {
                ErrorMessage(text: errorMessage)
                    .listRowBackground(Color.clear)
            }
        }
        .navigationTitle(vehicle.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                actionsMenu(for: vehicle)
            }
        }
        .sheet(isPresented: $isEditing) {
            NavigationStack {
                VehicleFormView(mode: .edit(vehicle)) { savedToast in
                    isEditing = false
                    toast = savedToast
                }
            }
        }
        .confirmationDialog("Archive \(vehicle.name)?", isPresented: $isConfirmingArchive, titleVisibility: .visible) {
            Button("Archive \(vehicle.name)", role: .destructive) {
                Task { await setArchived(true, vehicle) }
            }
        } message: {
            Text("It will be hidden but its history is kept. You can restore it from Archived in your Garage.")
        }
        .toast($toast)
    }

    private func header(for vehicle: Vehicle) -> some View {
        VStack(spacing: 8) {
            VehicleThumbnail(vehicle: vehicle, size: 110, cornerRadius: 28)
            Text(vehicle.name)
                .font(.title2.bold())
            if !vehicle.yearMakeModel.isEmpty {
                Text(vehicle.yearMakeModel)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func actionsMenu(for vehicle: Vehicle) -> some View {
        Menu {
            Button("Edit", systemImage: "pencil") {
                isEditing = true
            }
            if vehicle.isArchived {
                Button("Restore to Garage", systemImage: "arrow.uturn.backward") {
                    Task { await setArchived(false, vehicle) }
                }
            } else {
                Button("Archive", systemImage: "archivebox") {
                    isConfirmingArchive = true
                }
            }
        } label: {
            Label("More actions", systemImage: "ellipsis")
        }
    }

    private func setArchived(_ archived: Bool, _ vehicle: Vehicle) async {
        do {
            try await garage.setArchived(archived, for: vehicle)
            if archived {
                dismiss()
            } else {
                toast = Toast(title: "Restored", subtitle: vehicle.name)
            }
        } catch {
            errorMessage = ErrorMessages.message(for: error)
        }
    }
}

/// A label and value in the Info list. Rows with no value are left out.
private struct InfoRow: View {
    let label: String
    let value: String?

    var body: some View {
        if let value, !value.isEmpty {
            LabeledContent(label, value: value)
                .textSelection(.enabled)
        }
    }
}

#Preview {
    let garage = GarageStore.preview
    return NavigationStack {
        VehicleDetailView(vehicleID: garage.vehicles[2].id)
    }
    .environment(garage)
}
