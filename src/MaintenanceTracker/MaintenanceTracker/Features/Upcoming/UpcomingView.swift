//
//  UpcomingView.swift
//  MaintenanceTracker
//
//  The Upcoming tab (mockups 10a, 10b): open reminders on every vehicle, grouped into
//  Overdue, Due Soon, Upcoming and Later. Covers the View Upcoming Maintenance use case.
//  Swipe to complete or edit; tap to open the vehicle.
//

import SwiftUI

struct UpcomingView: View {
    @Environment(GarageStore.self) private var garage

    /// nil shows every vehicle.
    @State private var vehicleFilter: UUID?
    @State private var completingReminder: MaintenanceReminder?
    @State private var editingReminder: MaintenanceReminder?
    @State private var toast: Toast?

    /// The sections in order, skipping empty ones.
    private var sections: [(status: ReminderStatus, reminders: [MaintenanceReminder])] {
        let shown = garage.allOpenReminders.filter { vehicleFilter == nil || $0.vehicleID == vehicleFilter }
        let order: [ReminderStatus] = [.overdue, .dueSoon, .upcoming, .later]
        return order.compactMap { status in
            let matching = shown.filter { garage.status(of: $0) == status }
            return matching.isEmpty ? nil : (status, matching)
        }
    }

    /// Vehicles and trailers that have open reminders, for the filter menu.
    private var vehiclesWithReminders: [Vehicle] {
        let ids = Set(garage.allOpenReminders.map(\.vehicleID))
        return garage.vehicles.filter { ids.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(sections, id: \.status) { section in
                    Section {
                        ForEach(section.reminders) { reminder in
                            row(for: reminder)
                        }
                    } header: {
                        SectionTitle("\(section.status.title) · \(section.reminders.count)")
                    }
                }
            }
            .overlay {
                if sections.isEmpty {
                    emptyState
                }
            }
            .navigationTitle("Upcoming")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    filterMenu
                }
            }
            .refreshable {
                await garage.load()
            }
            .navigationDestination(for: Vehicle.ID.self) { vehicleID in
                VehicleDetailView(vehicleID: vehicleID)
            }
        }
        .sheet(item: $completingReminder) { reminder in
            if let vehicle = garage.vehicle(withID: reminder.vehicleID) {
                LogServiceView(vehicle: vehicle, mode: .complete(reminder)) { savedToast in
                    completingReminder = nil
                    toast = savedToast
                }
            }
        }
        .sheet(item: $editingReminder) { reminder in
            if let vehicle = garage.vehicle(withID: reminder.vehicleID) {
                ReminderFormView(vehicle: vehicle, reminder: reminder) { savedToast in
                    editingReminder = nil
                    toast = savedToast
                }
            }
        }
        .toast($toast)
    }

    private func row(for reminder: MaintenanceReminder) -> some View {
        NavigationLink(value: reminder.vehicleID) {
            ReminderRow(reminder: reminder, vehicle: garage.vehicle(withID: reminder.vehicleID))
        }
        .swipeActions(edge: .trailing) {
            Button("Complete", systemImage: "checkmark.circle") {
                whenOnline { completingReminder = reminder }
            }
            .tint(Theme.green)
            Button("Edit", systemImage: "pencil") {
                whenOnline { editingReminder = reminder }
            }
        }
        .accessibilityAction(named: "Complete") {
            whenOnline { completingReminder = reminder }
        }
    }

    /// Changes can't be saved offline, so say so instead of opening a form.
    private func whenOnline(_ action: () -> Void) {
        if garage.isOffline {
            toast = .offline
        } else {
            action()
        }
    }

    private var filterMenu: some View {
        Menu {
            Picker("Vehicle", selection: $vehicleFilter) {
                Text("All Vehicles").tag(UUID?.none)
                ForEach(vehiclesWithReminders) { vehicle in
                    Text(vehicle.name).tag(UUID?.some(vehicle.id))
                }
            }
        } label: {
            Label(vehicleFilter.flatMap { garage.vehicle(withID: $0)?.name } ?? "All Vehicles", systemImage: "line.3.horizontal.decrease.circle")
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("Nothing scheduled", systemImage: "checkmark.seal")
        } description: {
            Text("You're all caught up. Add reminders from any vehicle and they'll show up here.")
        }
    }
}

#Preview {
    UpcomingView()
        .environment(GarageStore.preview)
}
