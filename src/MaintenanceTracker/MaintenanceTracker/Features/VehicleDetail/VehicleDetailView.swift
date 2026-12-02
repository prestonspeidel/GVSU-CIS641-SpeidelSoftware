//
//  VehicleDetailView.swift
//  MaintenanceTracker
//
//  One vehicle's detail screen (mockups 5a–5d, 6a–6c, 12a, 12b).
//  Covers the View Vehicle Details, Edit Vehicle and Delete Vehicle use cases.
//  Trailers use this same screen, without a reading.
//

import SwiftUI

struct VehicleDetailView: View {
    enum Tab: String, CaseIterable {
        case upcoming = "Upcoming"
        case history = "History"
        case info = "Info"
    }

    let vehicleID: UUID

    @Environment(GarageStore.self) private var garage
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTab: Tab = .upcoming
    @State private var isEditing = false
    @State private var isUpdatingReading = false
    @State private var isLoggingService = false
    @State private var isAddingReminder = false
    @State private var completingReminder: MaintenanceReminder?
    @State private var editingReminder: MaintenanceReminder?
    @State private var isConfirmingArchive = false
    @State private var pendingDelete: DeleteCounts?
    @State private var toast: Toast?
    @State private var errorMessage: String?
    @State private var sharedFiles: SharedFiles?

    var body: some View {
        if let vehicle = garage.vehicle(withID: vehicleID) {
            details(for: vehicle)
        } else {
            ContentUnavailableView("Vehicle Not Found", systemImage: "car.side")
        }
    }

    private func details(for vehicle: Vehicle) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if vehicle.isTrailer, let boatID = vehicle.parentVehicleID, let boat = garage.vehicle(withID: boatID) {
                    Text("Garage › \(boat.name) › Trailer")
                        .font(.footnote)
                        .foregroundStyle(Theme.secondaryText)
                }

                DetailHeader(vehicle: vehicle)

                ReadingCard(vehicle: vehicle, spentThisYear: garage.spentThisYear(on: vehicle)) {
                    whenOnline { isUpdatingReading = true }
                }

                if vehicle.type == .boat {
                    TrailerCard(trailer: garage.trailer(for: vehicle), reminderSummary: trailerReminderSummary(for: vehicle)) {
                        whenOnline { Task { await addTrailer(to: vehicle) } }
                    }
                }

                if let errorMessage {
                    ErrorMessage(text: errorMessage)
                }

                Picker("Section", selection: $selectedTab) {
                    ForEach(Tab.allCases, id: \.self) { tab in
                        Text(tab.rawValue)
                    }
                }
                .pickerStyle(.segmented)

                tabContent(for: vehicle)
            }
            .padding(Theme.Spacing.screenEdge)
        }
        .background(Theme.background)
        .safeAreaInset(edge: .bottom) {
            if !vehicle.isArchived {
                HStack(spacing: 10) {
                    Button("Log Service", systemImage: "wrench.and.screwdriver") {
                        whenOnline { isLoggingService = true }
                    }
                    .buttonStyle(CapsuleButtonStyle())

                    Button("Add Reminder", systemImage: "bell.badge") {
                        whenOnline { isAddingReminder = true }
                    }
                    .buttonStyle(CapsuleButtonStyle(isPrimary: false))
                }
                .labelStyle(.titleOnly)
                .padding(.horizontal, Theme.Spacing.screenEdge)
                .padding(.bottom, 8)
            }
        }
        .navigationTitle(vehicle.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                VehicleActionsMenu(
                    vehicle: vehicle,
                    onEdit: { whenOnline { isEditing = true } },
                    onArchive: { whenOnline { isConfirmingArchive = true } },
                    onRestore: { whenOnline { Task { await setArchived(false, vehicle) } } },
                    onExportHistory: { exportHistory(of: vehicle) },
                    onDelete: { whenOnline { Task { await askToDelete(vehicle) } } }
                )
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
        .sheet(isPresented: $isLoggingService) {
            LogServiceView(vehicle: vehicle) { savedToast in
                isLoggingService = false
                selectedTab = .history
                toast = savedToast
            }
        }
        .sheet(isPresented: $isAddingReminder) {
            ReminderFormView(vehicle: vehicle) { savedToast in
                isAddingReminder = false
                selectedTab = .upcoming
                toast = savedToast
            }
        }
        .sheet(item: $editingReminder) { reminder in
            ReminderFormView(vehicle: vehicle, reminder: reminder) { savedToast in
                editingReminder = nil
                toast = savedToast
            }
        }
        .sheet(item: $completingReminder) { reminder in
            LogServiceView(vehicle: vehicle, mode: .complete(reminder)) { savedToast in
                completingReminder = nil
                toast = savedToast
            }
        }
        .sheet(isPresented: $isUpdatingReading) {
            UpdateReadingSheet(vehicle: vehicle) { savedToast in
                toast = savedToast
            }
        }
        .confirmationDialog("Archive \(vehicle.name)?", isPresented: $isConfirmingArchive, titleVisibility: .visible) {
            Button("Archive \(vehicle.name)", role: .destructive) {
                Task { await setArchived(true, vehicle) }
            }
        } message: {
            Text("It will be hidden but its history is kept. You can restore it from Archived in your Garage.")
        }
        .alert(deleteTitle(for: vehicle), isPresented: isShowingDeleteAlert, presenting: pendingDelete) { _ in
            Button(vehicle.isTrailer ? "Remove Trailer" : "Delete \(vehicle.name)", role: .destructive) {
                Task { await delete(vehicle) }
            }
            if !vehicle.isTrailer && !vehicle.isArchived {
                Button("Archive Instead") {
                    Task { await setArchived(true, vehicle) }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: { counts in
            Text("\(counts.summary) This can't be undone." + (vehicle.isTrailer ? "" : " To keep the history, archive it instead."))
        }
        .sheet(item: $sharedFiles) { files in
            ShareSheet(files: files)
        }
        .toast($toast)
    }

    @ViewBuilder
    private func tabContent(for vehicle: Vehicle) -> some View {
        switch selectedTab {
        case .upcoming:
            UpcomingSection(
                vehicle: vehicle,
                onComplete: { reminder in whenOnline { completingReminder = reminder } },
                onEdit: { reminder in whenOnline { editingReminder = reminder } },
                onToast: { toast = $0 }
            )
        case .history:
            HistorySection(vehicle: vehicle) { newToast in
                toast = newToast
            }
        case .info:
            VehicleInfoSection(vehicle: vehicle, trailer: garage.trailer(for: vehicle), records: garage.records(for: vehicle))
        }
    }

    /// "2 reminders · Next: Bearing Grease, Apr 1" for the boat's trailer card.
    private func trailerReminderSummary(for boat: Vehicle) -> String? {
        guard let trailer = garage.trailer(for: boat) else {
            return nil
        }
        let open = garage.openReminders(for: trailer)
        guard let next = open.first else {
            return nil
        }
        let count = open.count == 1 ? "1 reminder" : "\(open.count) reminders"
        return "\(count) · Next: \(next.title), \(garage.dueText(for: next))"
    }

    // MARK: - Actions

    /// Changes can't be saved offline, so say so instead of opening a form.
    private func whenOnline(_ action: () -> Void) {
        if garage.isOffline {
            toast = .offline
        } else {
            action()
        }
    }

    /// Shares this vehicle's service history as a CSV file. A boat's includes its trailer.
    private func exportHistory(of vehicle: Vehicle) {
        var included = [vehicle]
        if let trailer = garage.trailer(for: vehicle) {
            included.append(trailer)
        }
        do {
            let file = try DataExporter.exportHistory(of: included, records: garage.records)
            sharedFiles = SharedFiles(urls: [file])
        } catch {
            errorMessage = "Couldn't create the export file."
        }
    }

    /// True while the delete alert is showing; closing it clears the counts.
    private var isShowingDeleteAlert: Binding<Bool> {
        Binding(
            get: { pendingDelete != nil },
            set: { isShowing in
                if !isShowing {
                    pendingDelete = nil
                }
            }
        )
    }

    private func deleteTitle(for vehicle: Vehicle) -> String {
        vehicle.isTrailer ? "Remove \(vehicle.name)?" : "Delete \(vehicle.name)?"
    }

    /// Looks up how much will be deleted, then shows the confirmation.
    private func askToDelete(_ vehicle: Vehicle) async {
        do {
            pendingDelete = try await garage.deleteCounts(for: vehicle)
            errorMessage = nil
        } catch {
            errorMessage = ErrorMessages.message(for: error)
        }
    }

    private func delete(_ vehicle: Vehicle) async {
        do {
            try await garage.deleteVehicle(vehicle)
            dismiss()
        } catch {
            errorMessage = ErrorMessages.message(for: error)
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

    private func addTrailer(to boat: Vehicle) async {
        do {
            let trailer = try await garage.addTrailer(to: boat)
            toast = Toast(title: "Trailer added", subtitle: trailer.name)
            errorMessage = nil
        } catch {
            errorMessage = ErrorMessages.message(for: error)
        }
    }
}

#Preview("Boat with trailer") {
    let garage = GarageStore.preview
    return NavigationStack {
        VehicleDetailView(vehicleID: garage.vehicles[2].id)
    }
    .environment(garage)
}

#Preview("Trailer") {
    let garage = GarageStore.preview
    return NavigationStack {
        VehicleDetailView(vehicleID: garage.vehicles[3].id)
    }
    .environment(garage)
}
